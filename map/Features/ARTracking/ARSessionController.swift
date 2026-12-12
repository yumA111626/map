#if os(iOS)
import ARKit
import Observation

/// ARSessionから受け取った状態をSwiftUI向けに公開します。
@MainActor
@Observable
final class ARSessionController: NSObject {
    private(set) var trackingState: TrackingState = .notAvailable
    private(set) var cameraPose: CameraPose?

    private let poseUpdateInterval: TimeInterval = 0.1
    private var lastPoseUpdateTimestamp: TimeInterval?

    private func updateCameraPoseIfNeeded(_ cameraPose: CameraPose) {
        if let lastPoseUpdateTimestamp {
            let elapsedTime = cameraPose.timestamp - lastPoseUpdateTimestamp

            guard elapsedTime < 0 || elapsedTime >= poseUpdateInterval else {
                return
            }
        }

        lastPoseUpdateTimestamp = cameraPose.timestamp
        self.cameraPose = cameraPose
    }
}

extension ARSessionController: ARSessionDelegate {
    nonisolated func session(
        _ session: ARSession,
        cameraDidChangeTrackingState camera: ARCamera
    ) {
        let trackingState = TrackingState(camera.trackingState)

        Task { @MainActor [weak self] in
            self?.trackingState = trackingState
        }
    }

    nonisolated func session(_ session: ARSession, didUpdate frame: ARFrame) {
        let cameraPose = CameraPose(frame: frame)

        Task { @MainActor [weak self] in
            self?.updateCameraPoseIfNeeded(cameraPose)
        }
    }
}
#endif
