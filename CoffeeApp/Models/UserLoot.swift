import Foundation

/// Row in `user_loot`. Loot screens come in a later step.
struct UserLoot: Codable, Hashable {
    var userId: UUID
    var lootId: UUID
    var progress: Int
    var earnedAt: Date?

    enum CodingKeys: String, CodingKey {
        case userId = "user_id"
        case lootId = "loot_id"
        case progress
        case earnedAt = "earned_at"
    }
}
