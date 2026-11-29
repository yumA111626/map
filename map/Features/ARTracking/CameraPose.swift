#if os(iOS)
import ARKit

/// ARKitのローカル座標系における端末の位置と向きです。
struct CameraPose: Sendable {
    let x: Float
    let y: Float
    let z: Float

    let rollRadians: Float
    let pitchRadians: Float
    let yawRadians: Float

    let timestamp: TimeInterval

    nonisolated init(frame: ARFrame) {
        let transform = frame.camera.transform
        let eulerAngles = frame.camera.eulerAngles

        x = transform.columns.3.x
        y = transform.columns.3.y
        z = transform.columns.3.z

        pitchRadians = eulerAngles.x
        yawRadians = eulerAngles.y
        rollRadians = eulerAngles.z

        timestamp = frame.timestamp
    }

    var rollDegrees: Float {
        rollRadians * 180 / .pi
    }

    var pitchDegrees: Float {
        pitchRadians * 180 / .pi
    }

    var yawDegrees: Float {
        yawRadians * 180 / .pi
    }
}
#endif
