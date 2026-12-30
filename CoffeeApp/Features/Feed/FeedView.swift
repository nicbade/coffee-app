import SwiftUI

struct FeedView: View {
    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 12) {
                Text("Feed")
                    .font(.title2.weight(.semibold))
                    .foregroundStyle(Theme.espresso)
                    .accessibilityAddTraits(.isHeader)

                Text("Reviews from you and others will show here later.")
                    .font(.body)
                    .foregroundStyle(Theme.espresso)
            }
            .padding(24)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .background(Theme.oatCream)
            .navigationTitle("Feed")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(Theme.oatCream, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbarColorScheme(.light, for: .navigationBar)
        }
    }
}

#Preview {
    FeedView()
}
