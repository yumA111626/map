#if os(iOS)
import ARKit
import Foundation

actor WorldMapStore {
    func save(_ map: ARWorldMap) throws {
        let data = try NSKeyedArchiver.archivedData(
            withRootObject: map,
            requiringSecureCoding: true
        )
        let directory = try FileManager.default.url(
            for: .applicationSupportDirectory,
            in: .userDomainMask,
            appropriateFor: nil,
            create: true
        )
        try data.write(to: directory.appendingPathComponent("current.worldmap"), options: .atomic)
    }
}
#endif
