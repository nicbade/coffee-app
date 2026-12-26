import SwiftUI

@main
struct CoffeeApp: App {
    @State private var auth = AuthService()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(auth)
                .onOpenURL { url in
                    auth.handleOpenURL(url)
                }
        }
    }
}
