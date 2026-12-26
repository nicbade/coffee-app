import SwiftUI

struct EmailAuthView: View {
    @Environment(AuthService.self) private var auth
    @State private var mode: Mode = .signIn
    @State private var email = ""
    @State private var password = ""
    @State private var confirmPassword = ""

    private enum Mode: String, CaseIterable, Identifiable {
        case signIn = "Sign in"
        case signUp = "Sign up"

        var id: String { rawValue }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text("Use email")
                    .font(.largeTitle.weight(.bold))
                    .foregroundStyle(Theme.espresso)
                    .accessibilityAddTraits(.isHeader)

                Picker("Email action", selection: $mode) {
                    ForEach(Mode.allCases) { item in
                        Text(item.rawValue).tag(item)
                    }
                }
                .pickerStyle(.segmented)
                .accessibilityLabel("Email action")
                .accessibilityHint("Choose sign in or sign up.")

                labeledField("Email") {
                    TextField("Email", text: $email)
                        .textContentType(.username)
                        .keyboardType(.emailAddress)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .submitLabel(.next)
                }

                labeledField("Password") {
                    SecureField("Password", text: $password)
                        .textContentType(mode == .signUp ? .newPassword : .password)
                        .submitLabel(mode == .signUp ? .next : .go)
                }

                if mode == .signUp {
                    labeledField("Confirm password") {
                        SecureField("Confirm password", text: $confirmPassword)
                            .textContentType(.newPassword)
                            .submitLabel(.go)
                    }

                    Text("Password must be at least 6 characters.")
                        .font(.body)
                        .foregroundStyle(Theme.espresso)
                }

                Button {
                    Task { await submit() }
                } label: {
                    Text(mode == .signUp ? "Create account" : "Sign in with email")
                        .font(.body.weight(.semibold))
                        .frame(maxWidth: .infinity, minHeight: 44)
                        .foregroundStyle(Theme.espresso)
                        .background(Theme.tangerine)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                }
                .disabled(auth.isBusy || !canSubmit)
                .accessibilityLabel(mode == .signUp ? "Create account" : "Sign in with email")
                .accessibilityHint(mode == .signUp ? "Creates an account with this email and password." : "Signs in with this email and password.")

                if auth.isBusy {
                    ProgressView(mode == .signUp ? "Creating account" : "Signing in")
                        .font(.body)
                        .foregroundStyle(Theme.espresso)
                        .accessibilityLabel(mode == .signUp ? "Creating account" : "Signing in")
                }

                if let statusMessage = auth.statusMessage {
                    Text(statusMessage)
                        .font(.body)
                        .foregroundStyle(Theme.espresso)
                        .accessibilityLabel(statusMessage)
                }

                if let errorMessage = auth.errorMessage {
                    Text(errorMessage)
                        .font(.body)
                        .foregroundStyle(Theme.espresso)
                        .accessibilityLabel(errorMessage)
                }
            }
            .padding(24)
        }
        .background(Theme.oatCream)
        .navigationTitle("Email")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(Theme.oatCream, for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
        .onAppear {
            auth.errorMessage = nil
            auth.statusMessage = nil
        }
    }

    private var canSubmit: Bool {
        let trimmedEmail = email.trimmingCharacters(in: .whitespacesAndNewlines)
        guard trimmedEmail.contains("@"), password.count >= 6 else { return false }
        if mode == .signUp {
            return password == confirmPassword
        }
        return true
    }

    private func labeledField<Content: View>(_ title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.body.weight(.semibold))
                .foregroundStyle(Theme.espresso)
            content()
                .font(.body)
                .padding(12)
                .frame(minHeight: 44)
                .background(Color.white)
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Theme.espresso, lineWidth: 2)
                )
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .foregroundStyle(Theme.espresso)
                .accessibilityLabel(title)
        }
    }

    private func submit() async {
        if mode == .signUp {
            await auth.signUp(email: email, password: password)
        } else {
            await auth.signIn(email: email, password: password)
        }
    }
}

#Preview {
    NavigationStack {
        EmailAuthView()
            .environment(AuthService())
    }
}
