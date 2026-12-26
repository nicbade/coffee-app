import AuthenticationServices
import CryptoKit
import Foundation
import Observation
import Supabase

@MainActor
@Observable
final class AuthService {
    var isSignedIn = false
    var isBusy = false
    var errorMessage: String?
    var currentNonce: String?

    private var client: SupabaseClient?
    private var listenTask: Task<Void, Never>?

    var isConfigured: Bool { SupabaseConfig.isConfigured }

    init() {
        guard let url = SupabaseConfig.url else { return }
        client = SupabaseClient(supabaseURL: url, supabaseKey: SupabaseConfig.anonKey)
        listenForAuthChanges()
    }

    func prepareAppleRequest(_ request: ASAuthorizationAppleIDRequest) {
        errorMessage = nil
        let nonce = Self.randomNonce()
        currentNonce = nonce
        request.requestedScopes = [.fullName, .email]
        request.nonce = Self.sha256(nonce)
    }

    func handleAppleCompletion(_ result: Result<ASAuthorization, Error>) async {
        switch result {
        case .failure(let error):
            if let authError = error as? ASAuthorizationError, authError.code == .canceled {
                return
            }
            errorMessage = "Sign in with Apple did not finish. Try again."
        case .success(let authorization):
            await signIn(with: authorization)
        }
    }

    func signOut() async {
        errorMessage = nil
        guard let client else {
            isSignedIn = false
            return
        }
        isBusy = true
        defer { isBusy = false }
        do {
            try await client.auth.signOut()
            isSignedIn = false
        } catch {
            errorMessage = "Could not sign out. Try again."
        }
    }

    private func listenForAuthChanges() {
        guard let client else { return }
        listenTask = Task { [weak self] in
            for await (_, session) in client.auth.authStateChanges {
                guard let self else { return }
                self.isSignedIn = session != nil
            }
        }
    }

    private func signIn(with authorization: ASAuthorization) async {
        guard isConfigured, let client else {
            errorMessage = "Add the Supabase URL and anon key in SupabaseConfig.swift, then try again."
            return
        }

        guard let credential = authorization.credential as? ASAuthorizationAppleIDCredential else {
            errorMessage = "Sign in with Apple did not return a credential. Try again."
            return
        }

        guard
            let tokenData = credential.identityToken,
            let idToken = String(data: tokenData, encoding: .utf8)
        else {
            errorMessage = "Sign in with Apple did not return a token. Try again."
            return
        }

        guard let nonce = currentNonce else {
            errorMessage = "Sign in with Apple needs a new try."
            return
        }

        isBusy = true
        defer { isBusy = false }

        do {
            _ = try await client.auth.signInWithIdToken(
                credentials: OpenIDConnectCredentials(
                    provider: .apple,
                    idToken: idToken,
                    nonce: nonce
                )
            )

            if let fullName = credential.fullName {
                let formatted = PersonNameComponentsFormatter().string(from: fullName)
                    .trimmingCharacters(in: .whitespacesAndNewlines)
                if !formatted.isEmpty {
                    _ = try? await client.auth.update(
                        user: UserAttributes(data: ["full_name": .string(formatted)])
                    )
                    try? await saveUsernameIfNeeded(formatted, client: client)
                }
            }

            try? await ensureProfile(client: client)
            isSignedIn = true
            errorMessage = nil
        } catch {
            errorMessage = "Could not sign in. Check the Supabase URL, anon key, and Apple provider."
        }
    }

    private func ensureProfile(client: SupabaseClient) async throws {
        let session = try await client.auth.session
        let userID = session.user.id
        let existing: [UserProfile] = try await client
            .from("users")
            .select()
            .eq("id", value: userID)
            .limit(1)
            .execute()
            .value
        if existing.isEmpty {
            let username = session.user.email?.split(separator: "@").first.map(String.init) ?? "Goblin"
            try await client
                .from("users")
                .insert(UserProfile(id: userID, username: username, avatar: nil))
                .execute()
        }
    }

    private func saveUsernameIfNeeded(_ name: String, client: SupabaseClient) async throws {
        let session = try await client.auth.session
        try await client
            .from("users")
            .update(["username": name])
            .eq("id", value: session.user.id)
            .execute()
    }

    private static func randomNonce(length: Int = 32) -> String {
        let charset = Array("0123456789ABCDEFGHIJKLMNOPQRSTUVXYZabcdefghijklmnopqrstuvwxyz-._")
        var result = ""
        result.reserveCapacity(length)
        while result.count < length {
            var random: UInt8 = 0
            let status = SecRandomCopyBytes(kSecRandomDefault, 1, &random)
            guard status == errSecSuccess else { continue }
            if random < charset.count {
                result.append(charset[Int(random)])
            }
        }
        return result
    }

    private static func sha256(_ input: String) -> String {
        SHA256.hash(data: Data(input.utf8)).map { String(format: "%02x", $0) }.joined()
    }
}
