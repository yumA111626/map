#if os(iOS)
import ARKit
import CoreImage
import Observation
import UIKit

/// ARSessionから受け取った状態をSwiftUI向けに公開します。
@MainActor
@Observable
final class ARSessionController: NSObject {
    private(set) var trackingState: TrackingState = .notAvailable
    private(set) var relocalizationState: RelocalizationState = .inactive
    private(set) var markerAnchor: ARAnchor?
    private let markerName = "map.reference-marker"
    private(set) var worldMappingStatus: ARFrame.WorldMappingStatus = .notAvailable
    private(set) var isSavingWorldMap = false
    private(set) var isLoadingWorldMap = false
    private(set) var worldMapMessage: String?
    private(set) var cameraPose: CameraPose?
    private(set) var isCapturing = false
    private(set) var captureMessage: String?
    private(set) var lastCapturedImage: UIImage?

    private let poseUpdateInterval: TimeInterval = 0.1
    private var lastPoseUpdateTimestamp: TimeInterval?
    private weak var session: ARSession?
    private let captureStore = CaptureStore()
    private let worldMapStore = WorldMapStore()
    private let imageContext = CIContext(options: [
        .cacheIntermediates: false,
    ])

    var worldMappingTitle: String {
        switch worldMappingStatus {
        case .notAvailable: "マップ未取得"
        case .limited: "周囲の情報が不足"
        case .extending: "周囲を記録中"
        case .mapped: "見えている範囲を記録済み"
        @unknown default: "不明"
        }
    }

    var canCapture: Bool {
        trackingState == .normal && session != nil && !isCapturing && !isLoadingWorldMap
    }

    var canSaveWorldMap: Bool {
        session != nil && !isSavingWorldMap && !isLoadingWorldMap
            && (worldMappingStatus == .extending || worldMappingStatus == .mapped)
    }

    var canLoadWorldMap: Bool {
        session != nil && !isSavingWorldMap && !isLoadingWorldMap && !isCapturing
    }

    var canPlaceMarker: Bool {
        session != nil && markerAnchor == nil && trackingState == .normal
            && (relocalizationState == .inactive || relocalizationState == .aligned)
            && !isSavingWorldMap && !isLoadingWorldMap
    }

    var visibleMarker: ARAnchor? {
        switch relocalizationState {
        case .inactive, .aligned: markerAnchor
        case .awaitingTracking, .aligning: nil
        }
    }

    func placeMarker(at result: ARRaycastResult?) {
        guard canPlaceMarker, let session else { return }
        guard let result else {
            worldMapMessage = "平面が見つかりません。机や床をゆっくり映してからタップしてください。"
            return
        }
        let anchor = ARAnchor(name: markerName, transform: result.worldTransform)
        session.add(anchor: anchor)
        markerAnchor = anchor
        worldMapMessage = "目印を置きました。マップを保存してください。"
    }

    func saveCurrentWorldMap() async {
        guard canSaveWorldMap, let session else { return }
        isSavingWorldMap = true
        worldMapMessage = nil
        defer { isSavingWorldMap = false }

        let map: ARWorldMap
        do {
            map = try await session.currentWorldMap()
        } catch {
            worldMapMessage = "マップを取得できませんでした。周囲を映してから、もう一度お試しください。"
            return
        }

        guard self.session === session else { return }
        if let markerAnchor, !map.anchors.contains(where: { $0.identifier == markerAnchor.identifier }) {
            worldMapMessage = "目印をマップに反映中です。少し待ってからもう一度保存してください。"
            return
        }
        do {
            try await worldMapStore.save(map)
            worldMapMessage = "マップをアプリ内に保存しました。"
        } catch {
            worldMapMessage = "マップを保存できませんでした。端末の空き容量を確認して、もう一度お試しください。"
        }
    }

    func loadWorldMap() async {
        guard canLoadWorldMap, let session else { return }
        isLoadingWorldMap = true
        worldMapMessage = nil
        defer { isLoadingWorldMap = false }

        do {
            let map = try await worldMapStore.load()
            guard self.session === session else { return }
            trackingState = .notAvailable
            worldMappingStatus = .notAvailable
            cameraPose = nil
            lastPoseUpdateTimestamp = nil
            runWorldTrackingSession(session, initialWorldMap: map)
        } catch WorldMapStore.LoadError.missing {
            worldMapMessage = "保存されたマップがありません。周囲を映してマップを保存してください。"
        } catch WorldMapStore.LoadError.corrupt {
            worldMapMessage = "保存マップのデータが破損しています。周囲を映して保存し直してください。"
        } catch {
            worldMapMessage = "保存マップを読み込めませんでした。もう一度お試しください。"
        }
    }

    func connect(to session: ARSession) {
        self.session = session
        runWorldTrackingSession(session)
    }

    private func runWorldTrackingSession(_ session: ARSession, initialWorldMap: ARWorldMap? = nil) {
        guard ARWorldTrackingConfiguration.isSupported else { return }
        let configuration = ARWorldTrackingConfiguration()
        configuration.worldAlignment = .gravity
        configuration.planeDetection = [.horizontal]
        configuration.initialWorldMap = initialWorldMap
        markerAnchor = initialWorldMap?.anchors.first { $0.name == markerName }
        relocalizationState = initialWorldMap == nil ? .inactive : .awaitingTracking
        session.run(configuration, options: [.resetTracking, .removeExistingAnchors])
    }

    func disconnect(from session: ARSession) {
        guard self.session === session else {
            return
        }

        self.session = nil
        markerAnchor = nil
        relocalizationState = .inactive
        worldMappingStatus = .notAvailable
    }

    func captureCurrentFrame() async {
        guard !isCapturing else {
            return
        }

        guard trackingState == .normal else {
            captureMessage = "トラッキングが正常になってから撮影してください。"
            return
        }

        guard let frame = session?.currentFrame else {
            captureMessage = "カメラ画像を取得できませんでした。"
            return
        }

        isCapturing = true
        captureMessage = nil
        defer {
            isCapturing = false
        }

        do {
            let captureID = UUID()
            let imageFileName = "image.jpg"
            let capturedAt = Date()
            let encodedImage = try encodeImage(from: frame.capturedImage)
            let metadata = CapturedFrameMetadata(
                id: captureID,
                capturedAt: capturedAt,
                imageFileName: imageFileName,
                frame: frame
            )

            _ = try await captureStore.save(
                jpegData: encodedImage.jpegData,
                metadata: metadata
            )

            lastCapturedImage = encodedImage.previewImage
            captureMessage = "撮影データをアプリ内へ保存しました。"
        } catch {
            captureMessage = error.localizedDescription
        }
    }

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

    private func encodeImage(
        from pixelBuffer: CVPixelBuffer
    ) throws -> (jpegData: Data, previewImage: UIImage) {
        let ciImage = CIImage(cvPixelBuffer: pixelBuffer)

        guard let cgImage = imageContext.createCGImage(
            ciImage,
            from: ciImage.extent
        ) else {
            throw FrameCaptureError.imageConversionFailed
        }

        let image = UIImage(cgImage: cgImage)

        guard let jpegData = image.jpegData(compressionQuality: 0.9) else {
            throw FrameCaptureError.imageConversionFailed
        }

        return (
            jpegData: jpegData,
            previewImage: previewImage(from: cgImage)
        )
    }

    private func previewImage(from cgImage: CGImage) -> UIImage {
        let orientation: UIImage.Orientation = switch UIDevice.current.orientation {
        case .portrait:
            .right
        case .portraitUpsideDown:
            .left
        case .landscapeLeft:
            .up
        case .landscapeRight:
            .down
        default:
            .right
        }

        return UIImage(
            cgImage: cgImage,
            scale: 1,
            orientation: orientation
        )
    }
}

extension ARSessionController: ARSessionDelegate {
    nonisolated func session(
        _ session: ARSession,
        cameraDidChangeTrackingState camera: ARCamera
    ) {
        MainActor.assumeIsolated {
            guard self.session === session else { return }
            let tracking = TrackingState(camera.trackingState)
            trackingState = tracking
            relocalizationState.update(for: tracking)
        }
    }

    nonisolated func session(_ session: ARSession, didUpdate frame: ARFrame) {
        let cameraPose = CameraPose(frame: frame)
        let mappingStatus = frame.worldMappingStatus
        let sessionID = ObjectIdentifier(session)

        Task { @MainActor [weak self] in
            guard let self, let activeSession = self.session,
                  ObjectIdentifier(activeSession) == sessionID else {
                return
            }

            self.updateCameraPoseIfNeeded(cameraPose)
            if self.worldMappingStatus != mappingStatus {
                self.worldMappingStatus = mappingStatus
            }
        }
    }
}

private enum FrameCaptureError: LocalizedError {
    case imageConversionFailed

    var errorDescription: String? {
        "カメラ画像をJPEGへ変換できませんでした。"
    }
}
#endif
