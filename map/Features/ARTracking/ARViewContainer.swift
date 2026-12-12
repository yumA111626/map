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
        sessionController.connect(to: arView.session)
        return arView
    }

    func updateUIView(_ arView: ARView, context: Context) {
        // SwiftUIの状態更新ではセッションを再起動しません。
    }

    static func dismantleUIView(_ arView: ARView, coordinator: Void) {
        arView.session.pause()

        if let sessionController = arView.session.delegate as? ARSessionController {
            sessionController.disconnect(from: arView.session)
        }

        arView.session.delegate = nil
    }

}
#endif
