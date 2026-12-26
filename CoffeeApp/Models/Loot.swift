import Foundation

/// Row in `loot`. Loot screens come in a later step.
struct Loot: Codable, Identifiable, Hashable {
    let id: UUID
    var name: String
    var rule: String
    var target: Int
}
