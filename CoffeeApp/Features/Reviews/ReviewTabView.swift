import SwiftUI

struct ReviewTabView: View {
    @State private var formID = UUID()

    var body: some View {
        NavigationStack {
            AddReviewView(
                existing: nil,
                startingCafe: nil,
                hidesTabBar: false,
                resetsAfterSave: true
            ) { _ in
                formID = UUID()
            }
            .id(formID)
        }
    }
}

#Preview {
    ReviewTabView()
        .environment(ReviewService(auth: AuthService()))
        .environment(CafeCatalog())
}
