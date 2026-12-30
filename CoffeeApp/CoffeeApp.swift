import SwiftUI

@main
struct CoffeeApp: App {
    @State private var auth: AuthService
    @State private var reviews: ReviewService
    @State private var catalog = CafeCatalog()

    init() {
        let auth = AuthService()
        _auth = State(initialValue: auth)
        _reviews = State(initialValue: ReviewService(auth: auth))
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(auth)
                .environment(reviews)
                .environment(catalog)
                .onOpenURL { url in
                    auth.handleOpenURL(url)
                }
        }
    }
}
