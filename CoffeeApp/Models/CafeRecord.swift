import Foundation

/// Row in `cafes`. The map still uses MapKit's `Cafe`.
struct CafeRecord: Codable, Identifiable, Hashable {
    let id: UUID
    var name: String
    var address: String?
    var lat: Double
    var lng: Double
}
