#if os(iOS)
import ARKit
import RealityKit
import SwiftUI

/// RealityKitのARViewをSwiftUIのView階層へ組み込みます。
struct ARViewContainer: UIViewRepresentable {
    let sessionController: ARSessionController

    static var isWorldTrackingSupported: Bool {
        ARWorldTrackingConfiguration.isSupported
    }

    func makeUIView(context: Context) -> ARView {
        let arView = ARView(
            frame: .zero,
            cameraMode: .ar,
            automaticallyConfigureSession: false
        )

        arView.session.delegate = sessionController
        runWorldTrackingSession(in: arView)
        return arView
    }

    func updateUIView(_ arView: ARView, context: Context) {
        // SwiftUIの状態更新ではセッションを再起動しません。
    }

    static func dismantleUIView(_ arView: ARView, coordinator: Void) {
        arView.session.pause()
        arView.session.delegate = nil
    }

    private func runWorldTrackingSession(in arView: ARView) {
        guard Self.isWorldTrackingSupported else {
            return
        }

        let configuration = ARWorldTrackingConfiguration()
        configuration.worldAlignment = .gravity

        arView.session.run(
            configuration,
            options: [.resetTracking, .removeExistingAnchors]
        )
    }
}
#endif
