import SwiftUI

struct HoardView: View {
    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 12) {
                Text("Hoard")
                    .font(.title2.weight(.semibold))
                    .foregroundStyle(Theme.espresso)
                    .accessibilityAddTraits(.isHeader)

                Text("Badges and progress will show here later.")
                    .font(.body)
                    .foregroundStyle(Theme.espresso)
            }
            .padding(24)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .background(Theme.oatCream)
            .navigationTitle("Hoard")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(Theme.oatCream, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbarColorScheme(.light, for: .navigationBar)
        }
    }
}

#Preview {
    HoardView()
}
