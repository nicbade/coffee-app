import SwiftUI

struct RootView: View {
    var body: some View {
        MapScreen()
            .tint(Theme.tangerine)
            .preferredColorScheme(.light)
    }
}

#Preview {
    RootView()
}
