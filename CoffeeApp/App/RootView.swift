import SwiftUI

struct RootView: View {
    @Environment(AuthService.self) private var auth

    var body: some View {
        Group {
            if auth.isSignedIn {
                MapScreen()
            } else {
                SignInView()
            }
        }
        .tint(Theme.tangerine)
        .preferredColorScheme(.light)
    }
}

#Preview {
    RootView()
        .environment(AuthService())
}
