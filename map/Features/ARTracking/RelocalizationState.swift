#if os(iOS)
enum RelocalizationState {
    case inactive
    case awaitingTracking
    case aligning
    case aligned

    mutating func update(for tracking: TrackingState) {
        switch (self, tracking) {
        case (.awaitingTracking, .limited(.relocalizing)), (.aligned, .limited(.relocalizing)):
            self = .aligning
        case (.aligning, .normal):
            self = .aligned
        default:
            break
        }
    }

    var message: String? {
        switch self {
        case .inactive:
            nil
        case .awaitingTracking, .aligning:
            "保存マップと位置合わせ中です。保存した場所にカメラを向けてください。"
        case .aligned:
            "保存マップとの位置合わせが完了しました。"
        }
    }
}
#endif
