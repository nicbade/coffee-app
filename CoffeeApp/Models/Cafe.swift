import CoreLocation
import Foundation
import MapKit

struct Cafe: Identifiable, Hashable {
    /// MapKit place identifier for this café.
    let placeIdentifier: String
    let name: String
    let coordinate: CLLocationCoordinate2D
    let address: String?

    var id: String { placeIdentifier }

    static func == (lhs: Cafe, rhs: Cafe) -> Bool {
        lhs.placeIdentifier == rhs.placeIdentifier
    }

    func hash(into hasher: inout Hasher) {
        hasher.combine(placeIdentifier)
    }
}

extension Cafe {
    init?(mapItem: MKMapItem) {
        guard let identifier = mapItem.identifier?.rawValue, !identifier.isEmpty else {
            return nil
        }
        let name = mapItem.name?.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let name, !name.isEmpty else { return nil }

        self.placeIdentifier = identifier
        self.name = name
        self.coordinate = mapItem.placemark.coordinate
        self.address = mapItem.placemark.title
    }
}
