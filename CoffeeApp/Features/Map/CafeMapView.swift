import MapKit
import SwiftUI

struct CafeMapView: View {
    let cafes: [Cafe]
    let region: MKCoordinateRegion
    @Binding var selectedCafeID: String?

    @State private var position: MapCameraPosition

    init(cafes: [Cafe], region: MKCoordinateRegion, selectedCafeID: Binding<String?>) {
        self.cafes = cafes
        self.region = region
        self._selectedCafeID = selectedCafeID
        _position = State(initialValue: .region(region))
    }

    var body: some View {
        Map(position: $position, selection: $selectedCafeID) {
            UserAnnotation()
            ForEach(cafes) { cafe in
                Marker(cafe.name, coordinate: cafe.coordinate)
                    .tint(Theme.terracotta)
                    .tag(cafe.placeIdentifier)
            }
        }
        .mapStyle(.standard)
        .onChange(of: region.center.latitude) { _, _ in
            position = .region(region)
        }
        .onChange(of: region.center.longitude) { _, _ in
            position = .region(region)
        }
        .accessibilityLabel("Map of nearby cafés")
        .accessibilityHint("Shows café locations. The list below names each café.")
    }
}
