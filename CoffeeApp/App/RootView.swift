import SwiftUI
import UIKit

enum AppTab: Hashable {
    case feed
    case explore
    case review
    case hoard
    case profile
}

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
    @State private var selectedTab: AppTab = .feed

    init() {
        applyTabBarAppearance()
    }

    var body: some View {
        TabView(selection: $selectedTab) {
            FeedView(selectedTab: $selectedTab)
                .tabItem {
                    Label("Feed", systemImage: selectedTab == .feed ? "house.fill" : "house")
                }
                .tag(AppTab.feed)

            MapScreen()
                .tabItem {
                    Label("Explore", systemImage: "magnifyingglass")
                }
                .tag(AppTab.explore)

            ReviewTabView()
                .tabItem {
                    Label("Review", systemImage: selectedTab == .review ? "plus.circle.fill" : "plus")
                }
                .tag(AppTab.review)

            HoardView()
                .tabItem {
                    Label {
                        Text("Hoard")
                    } icon: {
                        Image(selectedTab == .hoard ? "TreasureChestFill" : "TreasureChest")
                    }
                }
                .tag(AppTab.hoard)

            ProfileView()
                .tabItem {
                    Label("Profile", systemImage: selectedTab == .profile ? "person.fill" : "person")
                }
                .tag(AppTab.profile)
        }
        .tint(Theme.espresso)
        .toolbarBackground(Theme.oatCream, for: .tabBar)
        .toolbarBackground(.visible, for: .tabBar)
        .toolbarColorScheme(.light, for: .tabBar)
        .onAppear(perform: applyTabBarAppearance)
    }

    private func applyTabBarAppearance() {
        let espresso = UIColor(Theme.espresso)
        let cream = UIColor(Theme.oatCream)
        let appearance = UITabBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = cream

        let item = UITabBarItemAppearance()
        item.normal.iconColor = espresso
        item.normal.titleTextAttributes = [
            .foregroundColor: espresso
        ]
        item.selected.iconColor = espresso
        item.selected.titleTextAttributes = [
            .foregroundColor: espresso,
            .font: UIFont.preferredFont(forTextStyle: .caption1).withWeight(.semibold)
        ]
        appearance.stackedLayoutAppearance = item
        appearance.inlineLayoutAppearance = item
        appearance.compactInlineLayoutAppearance = item

        UITabBar.appearance().standardAppearance = appearance
        UITabBar.appearance().scrollEdgeAppearance = appearance
        UITabBar.appearance().tintColor = espresso
        UITabBar.appearance().unselectedItemTintColor = espresso
    }
}

private extension UIFont {
    func withWeight(_ weight: UIFont.Weight) -> UIFont {
        let descriptor = fontDescriptor.addingAttributes([
            .traits: [UIFontDescriptor.TraitKey.weight: weight]
        ])
        return UIFont(descriptor: descriptor, size: pointSize)
    }
}

#Preview {
    RootView()
        .environment(AuthService())
        .environment(ReviewService(auth: AuthService()))
        .environment(CafeCatalog())
}
