import CoreLocation
import Foundation
import MapKit

enum CafeFilter: String, CaseIterable, Identifiable, Hashable {
    case work
    case family
    case parking

    var id: String { rawValue }

    var title: String {
        switch self {
        case .work: "Work"
        case .family: "Family"
        case .parking: "Parking"
        }
    }

    var accessibilityHint: String {
        switch self {
        case .work:
            "Shows cafés with some or lots of seating and quiet or medium noise."
        case .family:
            "Shows cafés marked kid friendly."
        case .parking:
            "Shows cafés with street or lot parking."
        }
    }
}

enum SeatingAmount: String, Hashable {
    case few
    case some
    case lots
}

enum NoiseLevel: String, Hashable {
    case quiet
    case medium
    case loud
}

enum ParkingOption: String, Hashable {
    case street
    case lot
    case none
}

/// Review-based details used by the map filters. Empty until reviews exist.
struct CafeReviewSummary: Hashable {
    var seating: SeatingAmount?
    var noise: NoiseLevel?
    var kidFriendly: Bool?
    var parking: ParkingOption?

    var hasAnyValue: Bool {
        seating != nil || noise != nil || kidFriendly != nil || parking != nil
    }
}

struct Cafe: Identifiable, Hashable {
    /// MapKit place identifier for this café.
    let placeIdentifier: String
    let name: String
    let coordinate: CLLocationCoordinate2D
    let address: String?
    var reviewSummary: CafeReviewSummary?

    var id: String { placeIdentifier }

    var hasReviewData: Bool {
        reviewSummary?.hasAnyValue == true
    }

    func matches(_ filter: CafeFilter) -> Bool {
        guard let summary = reviewSummary else { return false }
        switch filter {
        case .work:
            guard let seating = summary.seating, let noise = summary.noise else { return false }
            let seatingOK = seating == .some || seating == .lots
            let noiseOK = noise == .quiet || noise == .medium
            return seatingOK && noiseOK
        case .family:
            return summary.kidFriendly == true
        case .parking:
            return summary.parking == .street || summary.parking == .lot
        }
    }

    /// Until reviews exist, a café with no review data stays visible when no filter is on,
    /// and is hidden when a filter is on.
    func isVisible(filters: Set<CafeFilter>) -> Bool {
        if filters.isEmpty {
            return true
        }
        guard hasReviewData else { return false }
        return filters.allSatisfy { matches($0) }
    }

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
        self.reviewSummary = nil
    }
}
