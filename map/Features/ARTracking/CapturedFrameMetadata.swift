#if os(iOS)
import ARKit
import Foundation

/// 画像と同じARFrameから取得したVPS用の撮影メタデータです。
nonisolated struct CapturedFrameMetadata: Codable, Sendable {
    let schemaVersion: Int
    let id: UUID
    let capturedAt: Date
    let frameTimestamp: TimeInterval
    let imageFileName: String
    let imageWidth: Int
    let imageHeight: Int
    let position: Position
    let orientationRadians: Orientation
    let cameraTransform: [Float]
    let cameraIntrinsics: [Float]

    struct Position: Codable, Sendable {
        let x: Float
        let y: Float
        let z: Float
    }

    struct Orientation: Codable, Sendable {
        let roll: Float
        let pitch: Float
        let yaw: Float
    }

    nonisolated init(
        id: UUID,
        capturedAt: Date,
        imageFileName: String,
        frame: ARFrame
    ) {
        let camera = frame.camera
        let transform = camera.transform
        let eulerAngles = camera.eulerAngles
        let pixelBuffer = frame.capturedImage

        schemaVersion = 1
        self.id = id
        self.capturedAt = capturedAt
        frameTimestamp = frame.timestamp
        self.imageFileName = imageFileName
        imageWidth = CVPixelBufferGetWidth(pixelBuffer)
        imageHeight = CVPixelBufferGetHeight(pixelBuffer)
        position = Position(
            x: transform.columns.3.x,
            y: transform.columns.3.y,
            z: transform.columns.3.z
        )
        orientationRadians = Orientation(
            roll: eulerAngles.z,
            pitch: eulerAngles.x,
            yaw: eulerAngles.y
        )
        cameraTransform = Self.values(from: transform)
        cameraIntrinsics = Self.values(from: camera.intrinsics)
    }

    private nonisolated static func values(
        from matrix: simd_float4x4
    ) -> [Float] {
        [
            matrix.columns.0.x, matrix.columns.0.y,
            matrix.columns.0.z, matrix.columns.0.w,
            matrix.columns.1.x, matrix.columns.1.y,
            matrix.columns.1.z, matrix.columns.1.w,
            matrix.columns.2.x, matrix.columns.2.y,
            matrix.columns.2.z, matrix.columns.2.w,
            matrix.columns.3.x, matrix.columns.3.y,
            matrix.columns.3.z, matrix.columns.3.w,
        ]
    }

    private nonisolated static func values(
        from matrix: simd_float3x3
    ) -> [Float] {
        [
            matrix.columns.0.x, matrix.columns.0.y, matrix.columns.0.z,
            matrix.columns.1.x, matrix.columns.1.y, matrix.columns.1.z,
            matrix.columns.2.x, matrix.columns.2.y, matrix.columns.2.z,
        ]
    }
}
#endif
