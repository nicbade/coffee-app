import SwiftUI

struct CafeListView: View {
    let cafes: [Cafe]
    let isLoading: Bool
    let emptyMessage: String
    @Binding var selectedCafeID: String?

    var body: some View {
        Group {
            if isLoading {
                ProgressView("Looking for cafés")
                    .font(.body)
                    .foregroundStyle(Theme.espresso)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .accessibilityLabel("Looking for cafés")
            } else if cafes.isEmpty {
                Text(emptyMessage)
                    .font(.body)
                    .foregroundStyle(Theme.espresso)
                    .multilineTextAlignment(.center)
                    .padding()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .accessibilityLabel(emptyMessage)
            } else {
                List(cafes, selection: $selectedCafeID) { cafe in
                    cafeRow(cafe)
                        .tag(cafe.placeIdentifier)
                        .listRowBackground(Theme.oatCream)
                }
                .listStyle(.plain)
                .scrollContentBackground(.hidden)
            }
        }
        .background(Theme.oatCream)
    }

    private func cafeRow(_ cafe: Cafe) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(cafe.name)
                .font(.headline)
                .foregroundStyle(Theme.espresso)
            if let address = cafe.address, !address.isEmpty {
                Text(address)
                    .font(.subheadline)
                    .foregroundStyle(Theme.espresso)
            }
        }
        .padding(.vertical, 6)
        .accessibilityElement(children: .combine)
        .accessibilityLabel(accessibilityLabel(for: cafe))
        .accessibilityAddTraits(selectedCafeID == cafe.placeIdentifier ? .isSelected : [])
    }

    private func accessibilityLabel(for cafe: Cafe) -> String {
        if let address = cafe.address, !address.isEmpty {
            return "\(cafe.name), \(address)"
        }
        return cafe.name
    }
}
