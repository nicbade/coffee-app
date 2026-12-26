import Foundation

/// Values the app reads to reach Supabase.
/// The publishable key is the public client key.
enum SupabaseConfig {
    /// Project URL from the Supabase dashboard.
    static let urlString = "https://paojpobmybivvszsobtp.supabase.co"

    /// Publishable client key from the Supabase dashboard.
    static let anonKey = "sb_publishable__i--z7JHtsn88CnAGZa_LA_FdFulike"

    /// App URL that Supabase Auth sends people back to after Google or email links.
    static let redirectURL = URL(string: "brewgoblin://auth-callback")!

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
