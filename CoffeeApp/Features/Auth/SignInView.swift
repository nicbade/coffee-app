import AuthenticationServices
import SwiftUI

struct SignInView: View {
    @Environment(AuthService.self) private var auth

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    VStack(spacing: 8) {
                        Text("Brewgoblin")
                            .font(.largeTitle.weight(.bold))
                            .foregroundStyle(Theme.espresso)
                            .accessibilityAddTraits(.isHeader)

                        Text("Hoard great coffee.")
                            .font(.title3)
                            .foregroundStyle(Theme.espresso)
                    }
                    .padding(.top, 24)

                    Text("Sign in to keep your reviews and loot.")
                        .font(.body)
                        .foregroundStyle(Theme.espresso)
                        .multilineTextAlignment(.center)

                    SignInWithAppleButton(.signIn) { request in
                        auth.prepareAppleRequest(request)
                    } onCompletion: { result in
                        Task { await auth.handleAppleCompletion(result) }
                    }
                    .signInWithAppleButtonStyle(.black)
                    .frame(maxWidth: 375, minHeight: 44)
                    .disabled(auth.isBusy)
                    .accessibilityLabel("Sign in with Apple")
                    .accessibilityHint("Signs you in with your Apple ID.")

                    Button {
                        Task { await auth.signInWithGoogle() }
                    } label: {
                        Text("Sign in with Google")
                            .font(.body.weight(.semibold))
                            .frame(maxWidth: .infinity, minHeight: 44)
                            .foregroundStyle(Theme.espresso)
                            .background(Color.white)
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(Theme.espresso, lineWidth: 2)
                            )
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                    .disabled(auth.isBusy)
                    .accessibilityLabel("Sign in with Google")
                    .accessibilityHint("Opens Google sign-in.")

                    NavigationLink {
                        EmailAuthView()
                    } label: {
                        Text("Use email")
                            .font(.body.weight(.semibold))
                            .frame(maxWidth: .infinity, minHeight: 44)
                            .foregroundStyle(Theme.espresso)
                            .background(Theme.tangerine)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                    .disabled(auth.isBusy)
                    .accessibilityLabel("Use email")
                    .accessibilityHint("Opens email sign up and sign in.")

                    if auth.isBusy {
                        ProgressView("Signing in")
                            .font(.body)
                            .foregroundStyle(Theme.espresso)
                            .accessibilityLabel("Signing in")
                    }

                    if let statusMessage = auth.statusMessage {
                        Text(statusMessage)
                            .font(.body)
                            .foregroundStyle(Theme.espresso)
                            .multilineTextAlignment(.center)
                            .accessibilityLabel(statusMessage)
                    }

                    if let errorMessage = auth.errorMessage {
                        Text(errorMessage)
                            .font(.body)
                            .foregroundStyle(Theme.espresso)
                            .multilineTextAlignment(.center)
                            .accessibilityLabel(errorMessage)
                    }
                }
                .padding(24)
                .frame(maxWidth: .infinity)
            }
            .background(Theme.oatCream)
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

#Preview {
    SignInView()
        .environment(AuthService())
}
