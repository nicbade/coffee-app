import Foundation

/// Row in `users`. Named UserProfile so it does not clash with Supabase Auth's User.
struct UserProfile: Codable, Identifiable, Hashable {
    let id: UUID
    var username: String
    var avatar: String?
}
