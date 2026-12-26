import CoreLocation
import Foundation
import MapKit

enum CafeSearchError: LocalizedError {
    case townNotFound
    case searchFailed

    var errorDescription: String? {
        switch self {
        case .townNotFound:
            "No town matched that name. Try a city or town name."
        case .searchFailed:
            "Could not search for cafés. Check your connection and try again."
        }
    }
}

struct TownSearchResult {
    let name: String
    let region: MKCoordinateRegion
    let cafes: [Cafe]
}

struct CafeSearchService {
    func searchNearbyCafes(around coordinate: CLLocationCoordinate2D) async throws -> [Cafe] {
        let region = MKCoordinateRegion(
            center: coordinate,
            latitudinalMeters: 4_000,
            longitudinalMeters: 4_000
        )
        return try await searchCafes(in: region)
    }

    func searchCafes(inTown town: String) async throws -> TownSearchResult {
        let trimmed = town.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { throw CafeSearchError.townNotFound }

        let request = MKLocalSearch.Request()
        request.naturalLanguageQuery = trimmed
        request.resultTypes = [.address, .pointOfInterest]

        let response: MKLocalSearch.Response
        do {
            response = try await MKLocalSearch(request: request).start()
        } catch {
            throw CafeSearchError.searchFailed
        }

        guard let place = response.mapItems.first else {
            throw CafeSearchError.townNotFound
        }

        let center = place.placemark.coordinate
        let region = MKCoordinateRegion(
            center: center,
            latitudinalMeters: 6_000,
            longitudinalMeters: 6_000
        )
        let cafes = try await searchCafes(in: region)
        let name = place.name ?? place.placemark.locality ?? trimmed
        return TownSearchResult(name: name, region: region, cafes: cafes)
    }

    private func searchCafes(in region: MKCoordinateRegion) async throws -> [Cafe] {
        let request = MKLocalSearch.Request()
        request.naturalLanguageQuery = "cafe"
        request.region = region
        request.resultTypes = .pointOfInterest
        request.pointOfInterestFilter = MKPointOfInterestFilter(including: [.cafe])

        let response: MKLocalSearch.Response
        do {
            response = try await MKLocalSearch(request: request).start()
        } catch {
            throw CafeSearchError.searchFailed
        }

        var seen = Set<String>()
        var cafes: [Cafe] = []
        for item in response.mapItems {
            guard let cafe = Cafe(mapItem: item) else { continue }
            if seen.insert(cafe.placeIdentifier).inserted {
                cafes.append(cafe)
            }
        }
        return cafes.sorted { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
    }
}
