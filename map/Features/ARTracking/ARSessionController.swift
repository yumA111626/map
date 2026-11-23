#if os(iOS)
import ARKit
import Observation

/// ARSessionから受け取った状態をSwiftUI向けに公開します。
@MainActor
@Observable
final class ARSessionController: NSObject {
    private(set) var trackingState: TrackingState = .notAvailable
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
}
#endif
