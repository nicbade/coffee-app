import SwiftUI

struct RootView: View {
    var body: some View {
        MapScreen()
            .tint(Theme.terracotta)
            .preferredColorScheme(.light)
    }
}

#Preview {
    RootView()
}
