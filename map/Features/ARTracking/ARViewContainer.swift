#if os(iOS)
import ARKit
import RealityKit
import SwiftUI

/// RealityKitのARViewをSwiftUIのView階層へ組み込みます。
struct ARViewContainer: UIViewRepresentable {
    func makeUIView(context: Context) -> ARView {
        ARView(
            frame: .zero,
            cameraMode: .ar,
            automaticallyConfigureSession: false
        )
    }

    func updateUIView(_ arView: ARView, context: Context) {
        // ARSessionの構成は次の実装段階で反映します。
    }

    static func dismantleUIView(_ arView: ARView, coordinator: Void) {
        arView.session.pause()
    }
}
#endif
