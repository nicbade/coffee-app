import AuthenticationServices
import SwiftUI

struct SignInView: View {
    @Environment(AuthService.self) private var auth

    var body: some View {
        VStack(spacing: 24) {
            Spacer()

            VStack(spacing: 8) {
                Text("Brewgoblin")
                    .font(.largeTitle.weight(.bold))
                    .foregroundStyle(Theme.espresso)
                    .accessibilityAddTraits(.isHeader)

                Text("Hoard great coffee.")
                    .font(.title3)
                    .foregroundStyle(Theme.espresso)
            }

            Text("Sign in to keep your reviews and loot.")
                .font(.body)
                .foregroundStyle(Theme.espresso)
                .multilineTextAlignment(.center)

            if !auth.isConfigured {
                Text("Add the Supabase URL and anon key in SupabaseConfig.swift before signing in.")
                    .font(.body)
                    .foregroundStyle(Theme.espresso)
                    .multilineTextAlignment(.center)
                    .accessibilityLabel("Add the Supabase URL and anon key in Supabase Config before signing in.")
            }

            SignInWithAppleButton(.signIn) { request in
                auth.prepareAppleRequest(request)
            } onCompletion: { result in
                Task { await auth.handleAppleCompletion(result) }
            }
            .signInWithAppleButtonStyle(.black)
            .frame(maxWidth: 375, minHeight: 44)
            .frame(height: 50)
            .disabled(auth.isBusy)
            .accessibilityLabel("Sign in with Apple")
            .accessibilityHint("Signs you in with your Apple ID.")

            if auth.isBusy {
                ProgressView("Signing in")
                    .font(.body)
                    .foregroundStyle(Theme.espresso)
                    .accessibilityLabel("Signing in")
            }

            if let errorMessage = auth.errorMessage {
                Text(errorMessage)
                    .font(.body)
                    .foregroundStyle(Theme.espresso)
                    .multilineTextAlignment(.center)
                    .accessibilityLabel(errorMessage)
            }

            Spacer()
        }
        .padding(24)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Theme.oatCream)
    }
}

#Preview {
    SignInView()
        .environment(AuthService())
}
