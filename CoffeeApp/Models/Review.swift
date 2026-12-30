import Foundation

/// Row in `reviews`.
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

struct ReviewInsert: Encodable {
    var id: UUID
    var userId: UUID
    var cafeId: UUID
    var drink: String
    var isIced: Bool
    var beanCountry: String?
    var rating: Int
    var flavorTags: [String]
    var photo: String?
    var note: String?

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
    }
}

struct ReviewUpdate: Encodable {
    var cafeId: UUID
    var drink: String
    var isIced: Bool
    var beanCountry: String?
    var rating: Int
    var flavorTags: [String]
    var photo: String?
    var note: String?

    enum CodingKeys: String, CodingKey {
        case cafeId = "cafe_id"
        case drink
        case isIced = "is_iced"
        case beanCountry = "bean_country"
        case rating
        case flavorTags = "flavor_tags"
        case photo
        case note
    }
}

/// A review plus the café it belongs to.
struct SavedReview: Identifiable, Hashable {
    var review: Review
    var cafe: CafeRecord

    var id: UUID { review.id }
}

struct ReviewRow: Decodable {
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
    var cafes: CafeRecord?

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
        case cafes
    }

    var savedReview: SavedReview? {
        guard let cafes else { return nil }
        return SavedReview(
            review: Review(
                id: id,
                userId: userId,
                cafeId: cafeId,
                drink: drink,
                isIced: isIced,
                beanCountry: beanCountry,
                rating: rating,
                flavorTags: flavorTags,
                photo: photo,
                note: note,
                createdAt: createdAt
            ),
            cafe: cafes
        )
    }
}

enum FlavorTag: String, CaseIterable, Identifiable {
    case chocolate = "Chocolate"
    case nutty = "Nutty"
    case fruity = "Fruity"
    case floral = "Floral"
    case caramel = "Caramel"
    case citrus = "Citrus"
    case spicy = "Spicy"
    case earthy = "Earthy"
    case sweet = "Sweet"
    case bitter = "Bitter"

    var id: String { rawValue }
}
