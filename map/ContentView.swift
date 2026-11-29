import Playgrounds
import SwiftUI

struct ContentView: View {
    @State private var permissionController =
        CameraPermissionController()
#if os(iOS)
    @State private var arSessionController = ARSessionController()
#endif

    var body: some View {
#if os(iOS)
        cameraPermissionContent
            .task {
                await permissionController.prepareCameraAccess()
            }
#else
        ContentUnavailableView(
            "AR Tracking非対応",
            systemImage: "camera.fill",
            description: Text("Phase 1のAR TrackingはiPhoneまたはiPadで利用できます。")
        )
#endif
    }

#if os(iOS)
    @ViewBuilder
    private var cameraPermissionContent: some View {
        if permissionController.state.canUseCamera {
            if ARViewContainer.isWorldTrackingSupported {
                ZStack(alignment: .top) {
                    ARViewContainer(sessionController: arSessionController)
                        .ignoresSafeArea()

                    VStack(spacing: 4) {
                        Text("トラッキング: \(arSessionController.trackingState.title)")
                            .font(.headline)

                        Text(arSessionController.trackingState.guidance)
                            .font(.caption)
                            .foregroundStyle(.secondary)

                        if let cameraPose = arSessionController.cameraPose {
                            Divider()

                            VStack(alignment: .leading, spacing: 4) {
                                Text("位置（メートル）")
                                    .fontWeight(.semibold)

                                Text(
                                    "X: \(cameraPose.x, specifier: "%.2f")  Y: \(cameraPose.y, specifier: "%.2f")  Z: \(cameraPose.z, specifier: "%.2f")"
                                )

                                Text("姿勢（度）")
                                    .fontWeight(.semibold)

                                Text(
                                    "Roll: \(cameraPose.rollDegrees, specifier: "%.1f")°  Pitch: \(cameraPose.pitchDegrees, specifier: "%.1f")°  Yaw: \(cameraPose.yawDegrees, specifier: "%.1f")°"
                                )
                            }
                            .font(.caption.monospacedDigit())
                        }
                    }
                    .padding()
                    .background(.regularMaterial, in: .rect(cornerRadius: 12))
                    .padding()
                }
            } else {
                ContentUnavailableView(
                    "AR Tracking非対応",
                    systemImage: "arkit",
                    description: Text("AR Trackingは対応するiPhoneまたはiPad実機で利用できます。")
                )
            }
        } else {
            permissionContent
        }
    }

    private var permissionContent: some View {
        VStack(spacing: 16) {
            Text("カメラ権限")
                .font(.title)

            Text(permissionController.state.title)
                .font(.headline)

            Text(permissionController.state.guidance)
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)

            if permissionController.state == .notDetermined {
                Button("カメラの使用を許可する") {
                    Task {
                        await permissionController.prepareCameraAccess()
                    }
                }
                .buttonStyle(.borderedProminent)
            }

            if permissionController.state == .requesting {
                ProgressView()
            }
        }
        .padding()
    }
#endif
}

#Preview {
    ContentView()
}

#Playground {
    _ = 1 + 2
}
