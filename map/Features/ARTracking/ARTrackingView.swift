#if os(iOS)
import SwiftUI
import UIKit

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
                    ARViewContainer(sessionController: arSessionController, marker: arSessionController.visibleMarker)
                        .ignoresSafeArea()

                    trackingInformation
                        .padding(.top, 88)

                    VStack {
                        Spacer()
                        captureControls
                    }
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

            if let message = arSessionController.relocalizationState.message {
                Text(message)
                    .font(.subheadline)
            }

            Text("マッピング：\(arSessionController.worldMappingTitle)")
                .font(.subheadline)

            if arSessionController.canPlaceMarker {
                Text("机や床をタップして目印を置けます。")
                    .font(.caption)
            }

            Button(arSessionController.isSavingWorldMap ? "マップを保存中…" : "マップを保存") {
                Task { await arSessionController.saveCurrentWorldMap() }
            }
            .buttonStyle(.bordered)
            .disabled(!arSessionController.canSaveWorldMap)

            Button(arSessionController.isLoadingWorldMap ? "読み込み中…" : "保存マップを読み込む") {
                Task { await arSessionController.loadWorldMap() }
            }
            .buttonStyle(.bordered)
            .disabled(!arSessionController.canLoadWorldMap)

            if let message = arSessionController.worldMapMessage {
                Text(message)
                    .font(.footnote)
            }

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

    private var captureControls: some View {
        VStack(spacing: 12) {
            if let captureMessage = arSessionController.captureMessage {
                Text(captureMessage)
                    .font(.footnote)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .glassEffect(
                        .regular,
                        in: .rect(cornerRadius: 10)
                    )
            }

            ZStack {
                if let image = arSessionController.lastCapturedImage {
                    HStack {
                        Image(uiImage: image)
                            .resizable()
                            .scaledToFill()
                            .frame(width: 72, height: 72)
                            .clipShape(.rect(cornerRadius: 12))
                            .accessibilityLabel("最後に撮影した画像")

                        Spacer()
                    }
                }

                Button {
                    Task {
                        await arSessionController.captureCurrentFrame()
                    }
                } label: {
                    ZStack {
                        Circle()
                            .fill(.white.opacity(0.9))
                            .frame(width: 64, height: 64)

                        Circle()
                            .stroke(.white, lineWidth: 4)
                            .frame(width: 76, height: 76)

                        if arSessionController.isCapturing {
                            ProgressView()
                                .tint(.black)
                        }
                    }
                }
                .buttonStyle(.plain)
                .disabled(!arSessionController.canCapture)
                .opacity(arSessionController.canCapture ? 1 : 0.5)
                .accessibilityLabel("撮影")
            }
            .frame(maxWidth: .infinity)
            .frame(height: 76)
        }
        .padding(.horizontal, 24)
        .padding(.bottom, 24)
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
