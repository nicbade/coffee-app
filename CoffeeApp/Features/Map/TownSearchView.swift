import SwiftUI

struct TownSearchView: View {
    @Binding var townName: String
    var isSearching: Bool
    var onSearch: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Location is off")
                .font(.title2.weight(.semibold))
                .foregroundStyle(Theme.espresso)
                .accessibilityAddTraits(.isHeader)

            Text("Search by town to find cafés.")
                .font(.body)
                .foregroundStyle(Theme.espresso)

            TextField("Town name", text: $townName)
                .font(.body)
                .textInputAutocapitalization(.words)
                .autocorrectionDisabled()
                .padding(12)
                .background(Color.white.opacity(0.7))
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Theme.tangerine, lineWidth: 2)
                )
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .foregroundStyle(Theme.espresso)
                .submitLabel(.search)
                .onSubmit(onSearch)
                .accessibilityLabel("Town name")
                .accessibilityHint("Enter a town to search for cafés.")

            Button(action: onSearch) {
                HStack {
                    if isSearching {
                        ProgressView()
                            .tint(Theme.espresso)
                    }
                    Text(isSearching ? "Searching" : "Search town")
                        .font(.body.weight(.semibold))
                }
                .frame(maxWidth: .infinity, minHeight: 44)
                .foregroundStyle(Theme.espresso)
                .background(Theme.tangerine)
                .clipShape(RoundedRectangle(cornerRadius: 12))
            }
            .disabled(isSearching || townName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            .accessibilityLabel("Search town")
            .accessibilityHint("Finds cafés in the town you entered.")
        }
        .padding()
        .background(Theme.oatCream)
    }
}

#Preview {
    TownSearchView(townName: .constant("Denver"), isSearching: false, onSearch: {})
}
