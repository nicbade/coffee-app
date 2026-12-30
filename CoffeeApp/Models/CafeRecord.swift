import Foundation

/// Row in `cafes`. The map still uses MapKit's `Cafe`.
struct CafeRecord: Codable, Identifiable, Hashable {
    let id: UUID
    var placeIdentifier: String?
    var name: String
    var address: String?
    var lat: Double
    var lng: Double

    enum CodingKeys: String, CodingKey {
        case id
        case placeIdentifier = "place_identifier"
        case name
        case address
        case lat
        case lng
    }
}

struct CafeInsert: Encodable {
    var placeIdentifier: String
    var name: String
    var address: String?
    var lat: Double
    var lng: Double

    enum CodingKeys: String, CodingKey {
        case placeIdentifier = "place_identifier"
        case name
        case address
        case lat
        case lng
    }
}
