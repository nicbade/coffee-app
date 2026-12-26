import Foundation

/// Row in `reviews`. Review screens come in a later step.
struct Review: Codable, Identifiable, Hashable {
    let id: UUID
    var userId: UUID
    var cafeId: UUID
    var drink: String
    var isIced: Bool
    var beanCountry: String?
    var rating: Int
    var flavorTags: [String]
    var photo: String?
    var note: String?
    var createdAt: Date

    enum CodingKeys: String, CodingKey {
        case id
        case userId = "user_id"
        case cafeId = "cafe_id"
        case drink
        case isIced = "is_iced"
        case beanCountry = "bean_country"
        case rating
        case flavorTags = "flavor_tags"
        case photo
        case note
        case createdAt = "created_at"
    }
}
