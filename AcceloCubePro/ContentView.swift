//
//  ContentView.swift
//  AcceloCubePro
//
//  Created by Nar Rasaily on 12/13/25.
//
//
//  ContentView.swift
//  AcceloCubePro
//
//  Created by Nar Rasaily on 12/13/25.
//

import SwiftUI
import SceneKit
import CoreMotion
import simd

struct ContentView: View {

    @StateObject private var vm = MotionVM()
    @State private var motionManager = CMMotionManager()

    var body: some View {
        VStack(spacing: 0) {
            // MARK: - Scene + HUD
            SceneViewBridge(vm: vm)
                .frame(height: 320)
                .overlay(statusHUD, alignment: .topLeading)
            Divider()
            // MARK: - Controls
            controls
                .padding()
        }
       
        .onAppear {
            motionManager.startDeviceMotionUpdates(using: .xArbitraryZVertical)
            vm.start()
        }
        .onDisappear {
            motionManager.stopDeviceMotionUpdates()
            vm.stop()
        }
    }

    // MARK: - Status HUD
    private var statusHUD: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(vm.status)
                .font(.system(.caption, design: .rounded))
                .foregroundColor(.white)
                .padding(.horizontal, 8)
                .padding(.vertical, 2)
                .background(Color.black.opacity(0.7))
                .clipShape(RoundedRectangle(cornerRadius: 8))

            Text(String(format: "Latency: %.1f ms", vm.sampleLatencyMs))
                .font(.system(.caption2, design: .rounded))
                .foregroundColor(.white.opacity(0.9))
                .padding(.horizontal, 8)
                .padding(.vertical, 2)
                .background(Color.black.opacity(0.4))
                .clipShape(RoundedRectangle(cornerRadius: 6))
        }
        .padding()
    }

    // MARK: - Controls UI
    private var controls: some View {
        VStack(spacing: 18) {
            // Buttons
            HStack(spacing: 16) {
                Button("Start") { vm.start() }
                    .buttonStyle(.borderedProminent)

                Button("Stop") { vm.stop() }
                    .buttonStyle(.borderedProminent)

                Button("Reset") { vm.recenter() }
                    .buttonStyle(.borderedProminent)

                Button("CaliNeu") {
                    vm.calibrateNeutral(
                        currentAttitude: motionManager.deviceMotion?.attitude.quaternion
                    )
                }
                .buttonStyle(.borderedProminent)
            }

            Divider()

            // Sample Rate
            VStack(alignment: .leading, spacing: 6) {
                Text("Current Hz: \(Int(vm.cfg.sampleHz))")
                    .font(.caption.bold())

                Slider(
                    value: $vm.cfg.sampleHz,
                    in: 30...100,
                    step: 1
                )
                .onChange(of: vm.cfg.sampleHz) { _ in
                    vm.applySampleRate()
                }
            }

            // Smoothing
            VStack(alignment: .leading, spacing: 6) {
                Text("Smoothing (LPF)")
                    .font(.caption.bold())

                Slider(value: $vm.cfg.smoothing, in: 0...0.98)
            }

            // Damping
            VStack(alignment: .leading, spacing: 6) {
                Text("Damping (velocity)")
                    .font(.caption.bold())

                Slider(value: $vm.cfg.damping, in: 0...0.2)
            }

            // Speed & Range
            HStack {
                VStack(alignment: .leading) {
                    Text("Max Speed m/s")
                        .font(.caption)

                    Slider(value: $vm.cfg.maxSpeed, in: 0.5...10)
                }

                VStack(alignment: .leading) {
                    Text("Max Range m")
                        .font(.caption)

                    Slider(value: $vm.cfg.maxRange, in: 0.5...5)
                }
            }

            // CSV Logging
            Toggle(
                "CSV Logging (Documents/accelocube_log.csv)",
                isOn: $vm.cfg.loggingEnabled
            )
        }
    }
}

#Preview {
    ContentView()
}
