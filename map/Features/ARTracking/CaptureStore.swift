#if os(iOS)
import Foundation

/// 撮影画像とメタデータをアプリ内へ保存します。
actor CaptureStore {
    struct Record: Sendable {
        let id: UUID
        let directoryURL: URL
        let imageURL: URL
        let metadataURL: URL
    }

    func save(
        jpegData: Data,
        metadata: CapturedFrameMetadata
    ) throws -> Record {
        let fileManager = FileManager.default
        let applicationSupportURL = try fileManager.url(
            for: .applicationSupportDirectory,
            in: .userDomainMask,
            appropriateFor: nil,
            create: true
        )
        let capturesURL = applicationSupportURL
            .appendingPathComponent("Captures", isDirectory: true)
        let recordURL = capturesURL
            .appendingPathComponent(metadata.id.uuidString, isDirectory: true)
        let imageURL = recordURL
            .appendingPathComponent(metadata.imageFileName)
        let metadataURL = recordURL
            .appendingPathComponent("metadata.json")

        do {
            try fileManager.createDirectory(
                at: recordURL,
                withIntermediateDirectories: true
            )
            try jpegData.write(to: imageURL, options: .atomic)

            let encoder = JSONEncoder()
            encoder.dateEncodingStrategy = .iso8601
            encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
            let metadataData = try encoder.encode(metadata)
            try metadataData.write(to: metadataURL, options: .atomic)
        } catch {
            try? fileManager.removeItem(at: recordURL)
            throw CaptureStoreError.saveFailed
        }

        return Record(
            id: metadata.id,
            directoryURL: recordURL,
            imageURL: imageURL,
            metadataURL: metadataURL
        )
    }
}

enum CaptureStoreError: LocalizedError, Sendable {
    case saveFailed

    var errorDescription: String? {
        "撮影データをアプリ内へ保存できませんでした。"
    }
}
#endif
