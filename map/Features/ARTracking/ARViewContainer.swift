#if os(iOS)
import ARKit
import RealityKit
import SwiftUI

/// RealityKitのARViewをSwiftUIのView階層へ組み込みます。
struct ARViewContainer: UIViewRepresentable {
    let sessionController: ARSessionController
    let marker: ARAnchor?

    func makeCoordinator() -> Coordinator {
        Coordinator(sessionController: sessionController)
    }

    static var isWorldTrackingSupported: Bool {
        ARWorldTrackingConfiguration.isSupported
    }

    func makeUIView(context: Context) -> ARView {
        let arView = ARView(
            frame: .zero,
            cameraMode: .ar,
            automaticallyConfigureSession: false
        )

        arView.session.delegateQueue = .main
        arView.session.delegate = sessionController
        arView.addGestureRecognizer(UITapGestureRecognizer(
            target: context.coordinator,
            action: #selector(Coordinator.placeMarker(_:))
        ))
        sessionController.connect(to: arView.session)
        return arView
    }

    func updateUIView(_ arView: ARView, context: Context) {
        context.coordinator.display(marker, in: arView)
    }

    static func dismantleUIView(_ arView: ARView, coordinator: Coordinator) {
        coordinator.display(nil, in: arView)
        arView.session.pause()

        if let sessionController = arView.session.delegate as? ARSessionController {
            sessionController.disconnect(from: arView.session)
        }

        arView.session.delegate = nil
    }

    @MainActor
    final class Coordinator: NSObject {
        private let sessionController: ARSessionController
        private var markerID: UUID?
        private var markerEntity: AnchorEntity?

        init(sessionController: ARSessionController) {
            self.sessionController = sessionController
        }

        @objc func placeMarker(_ gesture: UITapGestureRecognizer) {
            guard sessionController.canPlaceMarker, let view = gesture.view as? ARView else { return }
            let location = gesture.location(in: view)
            let hit = view.raycast(from: location, allowing: .existingPlaneGeometry, alignment: .horizontal).first
            sessionController.placeMarker(at: hit)
        }

        func display(_ anchor: ARAnchor?, in view: ARView) {
            guard markerID != anchor?.identifier else { return }
            if let markerEntity {
                view.scene.removeAnchor(markerEntity)
            }
            markerEntity = nil
            markerID = anchor?.identifier
            guard let anchor else { return }

            let entity = AnchorEntity(anchor: anchor)
            let radius: Float = 0.025
            let sphere = ModelEntity(
                mesh: .generateSphere(radius: radius),
                materials: [SimpleMaterial(color: .systemOrange, isMetallic: false)]
            )
            sphere.position.y = radius
            entity.addChild(sphere)
            view.scene.addAnchor(entity)
            markerEntity = entity
        }
    }
}
#endif
