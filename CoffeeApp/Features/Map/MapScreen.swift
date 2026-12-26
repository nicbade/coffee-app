import CoreLocation
import MapKit
import SwiftUI

struct MapScreen: View {
    @State private var locationService = LocationService()
    @State private var searchService = CafeSearchService()
    @State private var cafes: [Cafe] = []
    @State private var selectedFilters: Set<CafeFilter> = []
    @State private var selectedCafeID: String?
    @State private var region = MKCoordinateRegion(
        center: CLLocationCoordinate2D(latitude: 39.7392, longitude: -104.9903),
        span: MKCoordinateSpan(latitudeDelta: 0.08, longitudeDelta: 0.08)
    )
    @State private var isLoading = false
    @State private var errorMessage: String?
    @State private var townName = ""
    @State private var searchedTownName: String?
    @State private var lastSearchCoordinate: CLLocationCoordinate2D?

    private var visibleCafes: [Cafe] {
        cafes.filter { $0.isVisible(filters: selectedFilters) }
    }

    private var showsTownSearch: Bool {
        locationService.isDenied
    }

    private var emptyMessage: String {
        if !selectedFilters.isEmpty {
            return "No cafés match these filters yet. Cafés with no reviews stay hidden while a filter is on."
        }
        if showsTownSearch, searchedTownName == nil {
            return "Search a town to see cafés."
        }
        return "No cafés found here."
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                if showsTownSearch {
                    TownSearchView(
                        townName: $townName,
                        isSearching: isLoading,
                        onSearch: searchTown
                    )
                } else if locationService.authorizationStatus == .notDetermined {
                    locationPrompt
                }

                CafeMapView(
                    cafes: visibleCafes,
                    region: region,
                    selectedCafeID: $selectedCafeID
                )
                .frame(maxHeight: .infinity)
                .accessibilitySortPriority(1)

                FilterBar(selectedFilters: $selectedFilters)

                if let errorMessage {
                    Text(errorMessage)
                        .font(.body)
                        .foregroundStyle(Theme.coffeeBrown)
                        .padding(.horizontal)
                        .padding(.top, 8)
                        .accessibilityLabel(errorMessage)
                }

                CafeListView(
                    cafes: visibleCafes,
                    isLoading: isLoading,
                    emptyMessage: emptyMessage,
                    selectedCafeID: $selectedCafeID
                )
                .frame(maxHeight: .infinity)
            }
            .background(Theme.cream)
            .navigationTitle(navigationTitle)
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(Theme.cream, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbarColorScheme(.light, for: .navigationBar)
        }
        .onAppear {
            locationService.requestWhenInUse()
            locationService.startUpdating()
        }
        .onChange(of: locationService.authorizationStatus) { _, _ in
            handleAuthorizationChange()
        }
        .onChange(of: locationService.location) { _, newLocation in
            guard let newLocation, locationService.isAuthorized else { return }
            searchNearbyIfNeeded(around: newLocation.coordinate)
        }
        .onChange(of: selectedFilters) { _, _ in
            if let selectedCafeID, !visibleCafes.contains(where: { $0.placeIdentifier == selectedCafeID }) {
                self.selectedCafeID = nil
            }
        }
    }

    private var navigationTitle: String {
        if let searchedTownName, showsTownSearch {
            return searchedTownName
        }
        return "Nearby cafés"
    }

    private var locationPrompt: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Find cafés near you")
                .font(.title2.weight(.semibold))
                .foregroundStyle(Theme.coffeeBrown)
            Text("Allow location so the map can show nearby cafés.")
                .font(.body)
                .foregroundStyle(Theme.coffeeBrown)
            Button("Allow location") {
                locationService.requestWhenInUse()
            }
            .font(.body.weight(.semibold))
            .frame(maxWidth: .infinity, minHeight: 44)
            .foregroundStyle(Theme.cream)
            .background(Theme.terracotta)
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .accessibilityHint("Asks for permission to use your location.")
        }
        .padding()
        .background(Theme.cream)
    }

    private func handleAuthorizationChange() {
        if locationService.isAuthorized {
            searchedTownName = nil
            locationService.startUpdating()
            if let coordinate = locationService.location?.coordinate {
                searchNearbyIfNeeded(around: coordinate)
            }
        } else if locationService.isDenied {
            cafes = []
            selectedCafeID = nil
            errorMessage = nil
            isLoading = false
        }
    }

    private func searchNearbyIfNeeded(around coordinate: CLLocationCoordinate2D) {
        if let lastSearchCoordinate,
           abs(lastSearchCoordinate.latitude - coordinate.latitude) < 0.002,
           abs(lastSearchCoordinate.longitude - coordinate.longitude) < 0.002,
           !cafes.isEmpty {
            return
        }
        lastSearchCoordinate = coordinate
        region = MKCoordinateRegion(
            center: coordinate,
            latitudinalMeters: 4_000,
            longitudinalMeters: 4_000
        )
        Task { await loadNearbyCafes(around: coordinate) }
    }

    private func searchTown() {
        Task { await loadTownCafes() }
    }

    @MainActor
    private func loadNearbyCafes(around coordinate: CLLocationCoordinate2D) async {
        isLoading = true
        errorMessage = nil
        do {
            cafes = try await searchService.searchNearbyCafes(around: coordinate)
        } catch {
            cafes = []
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }

    @MainActor
    private func loadTownCafes() async {
        isLoading = true
        errorMessage = nil
        do {
            let result = try await searchService.searchCafes(inTown: townName)
            searchedTownName = result.name
            region = result.region
            cafes = result.cafes
        } catch {
            cafes = []
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }
}

#Preview {
    MapScreen()
}
