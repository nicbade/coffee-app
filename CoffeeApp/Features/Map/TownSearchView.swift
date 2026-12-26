import SwiftUI

struct TownSearchView: View {
    @Binding var townName: String
    var isSearching: Bool
    var onSearch: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Location is off")
                .font(.title2.weight(.semibold))
                .foregroundStyle(Theme.coffeeBrown)
                .accessibilityAddTraits(.isHeader)

            Text("Search by town to find cafés.")
                .font(.body)
                .foregroundStyle(Theme.coffeeBrown)

            TextField("Town name", text: $townName)
                .font(.body)
                .textInputAutocapitalization(.words)
                .autocorrectionDisabled()
                .padding(12)
                .background(Color.white.opacity(0.7))
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Theme.terracotta, lineWidth: 2)
                )
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .foregroundStyle(Theme.coffeeBrown)
                .submitLabel(.search)
                .onSubmit(onSearch)
                .accessibilityLabel("Town name")
                .accessibilityHint("Enter a town to search for cafés.")

            Button(action: onSearch) {
                HStack {
                    if isSearching {
                        ProgressView()
                            .tint(Theme.cream)
                    }
                    Text(isSearching ? "Searching" : "Search town")
                        .font(.body.weight(.semibold))
                }
                .frame(maxWidth: .infinity, minHeight: 44)
                .foregroundStyle(Theme.cream)
                .background(Theme.terracotta)
                .clipShape(RoundedRectangle(cornerRadius: 12))
            }
            .disabled(isSearching || townName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            .accessibilityLabel("Search town")
            .accessibilityHint("Finds cafés in the town you entered.")
        }
        .padding()
        .background(Theme.cream)
    }
}

#Preview {
    TownSearchView(townName: .constant("Denver"), isSearching: false, onSearch: {})
}
