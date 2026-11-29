#if os(iOS)
import SwiftUI

/// カメラ権限の確認とAR Trackingの表示を担当する画面です。
struct ARTrackingView: View {
    @Environment(\.dismiss) private var dismiss

    @State private var permissionController = CameraPermissionController()
    @State private var arSessionController = ARSessionController()

    var body: some View {
        ZStack(alignment: .topLeading) {
            cameraPermissionContent

            Button {
                dismiss()
            } label: {
                Image(systemName: "xmark")
                    .font(.headline)
                    .foregroundStyle(.primary)
                    .frame(width: 44, height: 44)
            }
            .buttonStyle(.glass)
            .accessibilityLabel("閉じる")
            .padding()
        }
        .task {
            await permissionController.prepareCameraAccess()
        }
    }

    @ViewBuilder
    private var cameraPermissionContent: some View {
        if permissionController.state.canUseCamera {
            if ARViewContainer.isWorldTrackingSupported {
                ZStack(alignment: .top) {
                    ARViewContainer(sessionController: arSessionController)
                        .ignoresSafeArea()

                    trackingInformation
                        .padding(.top, 88)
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

    private var trackingInformation: some View {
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
        .glassEffect(.regular, in: .rect(cornerRadius: 12))
        .padding()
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
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding()
    }
}

#Preview {
    ARTrackingView()
}
#endif
