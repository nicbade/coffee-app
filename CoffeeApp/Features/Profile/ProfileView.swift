import SwiftUI

struct ProfileView: View {
    var body: some View {
        MyReviewsView(showsProfileChrome: true)
    }
}

#Preview {
    ProfileView()
        .environment(AuthService())
        .environment(ReviewService(auth: AuthService()))
        .environment(CafeCatalog())
}
