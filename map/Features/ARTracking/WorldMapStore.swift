#if os(iOS)
import ARKit
import Foundation

actor WorldMapStore {
    enum LoadError: Error {
        case missing
        case corrupt
    }

    func save(_ map: ARWorldMap) throws {
        let data = try NSKeyedArchiver.archivedData(
            withRootObject: map,
            requiringSecureCoding: true
        )
        try data.write(to: mapURL(), options: .atomic)
    }

    func load() throws -> ARWorldMap {
        let url = try mapURL()
        let data: Data
        do {
            data = try Data(contentsOf: url)
        } catch {
            let failure = error as NSError
            if failure.domain == NSCocoaErrorDomain && failure.code == CocoaError.Code.fileReadNoSuchFile.rawValue {
                throw LoadError.missing
            }
            throw error
        }
        guard let map = try? NSKeyedUnarchiver.unarchivedObject(ofClass: ARWorldMap.self, from: data) else {
            throw LoadError.corrupt
        }
        return map
    }

    private func mapURL() throws -> URL {
        let directory = try FileManager.default.url(
            for: .applicationSupportDirectory,
            in: .userDomainMask,
            appropriateFor: nil,
            create: true
        )
        return directory.appendingPathComponent("current.worldmap")
    }
}
#endif
