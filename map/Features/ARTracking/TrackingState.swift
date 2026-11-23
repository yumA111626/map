#if os(iOS)
import ARKit

/// ARKitのトラッキング状態を画面表示用に変換した状態です。
enum TrackingState: Equatable, Sendable {
    case notAvailable
    case limited(LimitationReason)
    case normal

    enum LimitationReason: Equatable, Sendable {
        case initializing
        case excessiveMotion
        case insufficientFeatures
        case relocalizing
        case unknown
    }

    nonisolated init(_ trackingState: ARCamera.TrackingState) {
        switch trackingState {
        case .notAvailable:
            self = .notAvailable

        case let .limited(reason):
            self = .limited(LimitationReason(reason))

        case .normal:
            self = .normal
        }
    }

    var title: String {
        switch self {
        case .notAvailable:
            "利用できません"
        case .limited(.initializing):
            "初期化中"
        case .limited(.excessiveMotion):
            "動きが速すぎます"
        case .limited(.insufficientFeatures):
            "特徴点が不足しています"
        case .limited(.relocalizing):
            "再認識中"
        case .limited(.unknown):
            "制限されています"
        case .normal:
            "正常"
        }
    }

    var guidance: String {
        switch self {
        case .notAvailable:
            "対応端末とカメラの状態を確認してください。"
        case .limited(.initializing):
            "端末をゆっくり動かしてください。"
        case .limited(.excessiveMotion):
            "端末をゆっくり動かしてください。"
        case .limited(.insufficientFeatures):
            "模様や物体がある方向を映してください。"
        case .limited(.relocalizing):
            "以前映した場所へカメラを向けてください。"
        case .limited(.unknown):
            "周囲をゆっくり映してください。"
        case .normal:
            "位置と向きを取得できます。"
        }
    }
}

private extension TrackingState.LimitationReason {
    nonisolated init(_ reason: ARCamera.TrackingState.Reason) {
        switch reason {
        case .initializing:
            self = .initializing
        case .excessiveMotion:
            self = .excessiveMotion
        case .insufficientFeatures:
            self = .insufficientFeatures
        case .relocalizing:
            self = .relocalizing
        @unknown default:
            self = .unknown
        }
    }
}
#endif
