import SwiftUI

struct RootView: View {
    @Environment(AuthService.self) private var auth

    var body: some View {
        Group {
            if auth.isSignedIn {
                SignedInView()
            } else {
                SignInView()
            }
        }
        .tint(Theme.tangerine)
        .preferredColorScheme(.light)
    }
}

private struct SignedInView: View {
    var body: some View {
        TabView {
            MapScreen()
                .tabItem {
                    Label("Map", systemImage: "map")
                }
                .accessibilityLabel("Map")

            MyReviewsView()
                .tabItem {
                    Label("My reviews", systemImage: "cup.and.saucer")
                }
                .accessibilityLabel("My reviews")
        }
        .toolbarBackground(Theme.oatCream, for: .tabBar)
        .toolbarBackground(.visible, for: .tabBar)
    }
}

#Preview {
    RootView()
        .environment(AuthService())
        .environment(ReviewService(auth: AuthService()))
        .environment(CafeCatalog())
}
