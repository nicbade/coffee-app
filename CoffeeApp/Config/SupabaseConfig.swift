import Foundation

/// Values the app reads to reach Supabase.
/// Replace the placeholders. Do not invent a URL or key.
enum SupabaseConfig {
    /// Project URL from the Supabase dashboard, for example `https://YOUR_PROJECT.supabase.co`.
    static let urlString = "YOUR_SUPABASE_URL"

    /// Anon public key from the Supabase dashboard.
    static let anonKey = "YOUR_SUPABASE_ANON_KEY"

    static var url: URL? {
        guard isConfigured else { return nil }
        return URL(string: urlString)
    }

    static var isConfigured: Bool {
        let url = urlString.trimmingCharacters(in: .whitespacesAndNewlines)
        let key = anonKey.trimmingCharacters(in: .whitespacesAndNewlines)
        guard url.hasPrefix("https://"), URL(string: url) != nil else { return false }
        guard !url.contains("YOUR_SUPABASE") else { return false }
        guard !key.isEmpty, !key.contains("YOUR_SUPABASE") else { return false }
        return true
    }
}
