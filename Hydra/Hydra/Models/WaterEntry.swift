import Foundation
import SwiftData

enum WaterSource: String, Codable, CaseIterable {
    case manual
    case quickAdd
    case notification
    case widget
}

@Model
final class WaterEntry {
    var amountML: Int
    var timestamp: Date
    var sourceRaw: String

    var source: WaterSource {
        get { WaterSource(rawValue: sourceRaw) ?? .manual }
        set { sourceRaw = newValue.rawValue }
    }

    init(amountML: Int, timestamp: Date = .now, source: WaterSource = .manual) {
        self.amountML = amountML
        self.timestamp = timestamp
        self.sourceRaw = source.rawValue
    }
}
