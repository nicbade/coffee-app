import Foundation
import Observation
import Supabase
import UIKit

enum ReviewServiceError: LocalizedError {
    case notSignedIn
    case missingCafe
    case missingDrink
    case missingRating
    case schemaNeedsUpdate
    case photoFailed
    case loadFailed
    case saveFailed
    case deleteFailed

    var errorDescription: String? {
        switch self {
        case .notSignedIn:
            "Sign in to save a review."
        case .missingCafe:
            "Pick a café."
        case .missingDrink:
            "Name the drink."
        case .missingRating:
            "Give 1 to 5 beans."
        case .schemaNeedsUpdate:
            "Run supabase/reviews.sql in the Supabase SQL editor, then try again."
        case .photoFailed:
            "Could not save the photo. Run supabase/reviews.sql in the Supabase SQL editor, then try again."
        case .loadFailed:
            "Could not load your reviews. Try again."
        case .saveFailed:
            "Could not save this review. Try again."
        case .deleteFailed:
            "Could not delete this review. Try again."
        }
    }
}

struct ReviewDraft {
    var cafe: Cafe?
    var drink: String = ""
    var isIced = false
    var beanCountry: String = ""
    var rating: Int = 0
    var flavorTags: Set<String> = []
    var note: String = ""
    var photoData: Data?
    var existingPhotoURL: String?
    var removePhoto = false
}

@MainActor
@Observable
final class ReviewService {
    var reviews: [SavedReview] = []
    var isLoading = false
    var isSaving = false
    var errorMessage: String?

    private let auth: AuthService
    private let photoBucket = "review-photos"

    init(auth: AuthService) {
        self.auth = auth
    }

    func loadMyReviews() async {
        errorMessage = nil
        guard let client = auth.supabaseClient, let userID = auth.userID else {
            reviews = []
            return
        }

        isLoading = true
        defer { isLoading = false }

        do {
            let rows: [ReviewRow] = try await client
                .from("reviews")
                .select("*, cafes(*)")
                .eq("user_id", value: userID)
                .order("created_at", ascending: false)
                .execute()
                .value
            reviews = rows.compactMap(\.savedReview)
        } catch {
            reviews = []
            errorMessage = mappedError(error, fallback: .loadFailed).localizedDescription
        }
    }

    func save(draft: ReviewDraft, existing: SavedReview?) async throws -> SavedReview {
        errorMessage = nil
        guard let client = auth.supabaseClient, let userID = auth.userID else {
            throw ReviewServiceError.notSignedIn
        }
        guard let cafe = draft.cafe else { throw ReviewServiceError.missingCafe }

        let drink = draft.drink.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !drink.isEmpty else { throw ReviewServiceError.missingDrink }
        guard (1...5).contains(draft.rating) else { throw ReviewServiceError.missingRating }

        isSaving = true
        defer { isSaving = false }

        do {
            let cafeRecord = try await saveCafe(cafe, client: client)
            let reviewID = existing?.review.id ?? UUID()
            let photoURL = try await savePhoto(
                draft: draft,
                existing: existing,
                userID: userID,
                reviewID: reviewID,
                client: client
            )
            let beanCountry = draft.beanCountry.trimmingCharacters(in: .whitespacesAndNewlines)
            let note = draft.note.trimmingCharacters(in: .whitespacesAndNewlines)
            let tags = FlavorTag.allCases.map(\.rawValue).filter { draft.flavorTags.contains($0) }

            let saved: Review
            if existing == nil {
                let payload = ReviewInsert(
                    id: reviewID,
                    userId: userID,
                    cafeId: cafeRecord.id,
                    drink: drink,
                    isIced: draft.isIced,
                    beanCountry: beanCountry.isEmpty ? nil : beanCountry,
                    rating: draft.rating,
                    flavorTags: tags,
                    photo: photoURL,
                    note: note.isEmpty ? nil : note
                )
                let rows: [Review] = try await client
                    .from("reviews")
                    .insert(payload)
                    .select()
                    .execute()
                    .value
                guard let row = rows.first else { throw ReviewServiceError.saveFailed }
                saved = row
            } else {
                let payload = ReviewUpdate(
                    cafeId: cafeRecord.id,
                    drink: drink,
                    isIced: draft.isIced,
                    beanCountry: beanCountry.isEmpty ? nil : beanCountry,
                    rating: draft.rating,
                    flavorTags: tags,
                    photo: photoURL,
                    note: note.isEmpty ? nil : note
                )
                let rows: [Review] = try await client
                    .from("reviews")
                    .update(payload)
                    .eq("id", value: reviewID)
                    .eq("user_id", value: userID)
                    .select()
                    .execute()
                    .value
                guard let row = rows.first else { throw ReviewServiceError.saveFailed }
                saved = row
            }

            let result = SavedReview(review: saved, cafe: cafeRecord)
            if let index = reviews.firstIndex(where: { $0.id == result.id }) {
                reviews[index] = result
            } else {
                reviews.insert(result, at: 0)
            }
            return result
        } catch let error as ReviewServiceError {
            errorMessage = error.localizedDescription
            throw error
        } catch {
            let mapped = mappedError(error, fallback: .saveFailed)
            errorMessage = mapped.localizedDescription
            throw mapped
        }
    }

    func delete(_ saved: SavedReview) async throws {
        errorMessage = nil
        guard let client = auth.supabaseClient, let userID = auth.userID else {
            throw ReviewServiceError.notSignedIn
        }

        do {
            try await client
                .from("reviews")
                .delete()
                .eq("id", value: saved.review.id)
                .eq("user_id", value: userID)
                .execute()
            try? await deletePhoto(userID: userID, reviewID: saved.review.id, client: client)
            reviews.removeAll { $0.id == saved.id }
        } catch {
            let mapped = mappedError(error, fallback: .deleteFailed)
            errorMessage = mapped.localizedDescription
            throw mapped
        }
    }

    private func saveCafe(_ cafe: Cafe, client: SupabaseClient) async throws -> CafeRecord {
        let existing: [CafeRecord] = try await client
            .from("cafes")
            .select()
            .eq("place_identifier", value: cafe.placeIdentifier)
            .limit(1)
            .execute()
            .value
        if let found = existing.first {
            return found
        }

        let payload = CafeInsert(
            placeIdentifier: cafe.placeIdentifier,
            name: cafe.name,
            address: cafe.address,
            lat: cafe.coordinate.latitude,
            lng: cafe.coordinate.longitude
        )

        do {
            let inserted: [CafeRecord] = try await client
                .from("cafes")
                .insert(payload)
                .select()
                .execute()
                .value
            if let row = inserted.first {
                return row
            }
        } catch {
            let again: [CafeRecord] = try await client
                .from("cafes")
                .select()
                .eq("place_identifier", value: cafe.placeIdentifier)
                .limit(1)
                .execute()
                .value
            if let found = again.first {
                return found
            }
            throw error
        }

        throw ReviewServiceError.saveFailed
    }

    private func savePhoto(
        draft: ReviewDraft,
        existing: SavedReview?,
        userID: UUID,
        reviewID: UUID,
        client: SupabaseClient
    ) async throws -> String? {
        if draft.removePhoto {
            try? await deletePhoto(userID: userID, reviewID: reviewID, client: client)
            return nil
        }

        guard let photoData = draft.photoData else {
            return draft.existingPhotoURL ?? existing?.review.photo
        }

        let jpeg = jpegData(from: photoData) ?? photoData
        let path = photoPath(userID: userID, reviewID: reviewID)
        do {
            try await client.storage
                .from(photoBucket)
                .upload(
                    path,
                    data: jpeg,
                    options: FileOptions(contentType: "image/jpeg", upsert: true)
                )
            return try client.storage.from(photoBucket).getPublicURL(path: path).absoluteString
        } catch {
            throw ReviewServiceError.photoFailed
        }
    }

    private func deletePhoto(userID: UUID, reviewID: UUID, client: SupabaseClient) async throws {
        let path = photoPath(userID: userID, reviewID: reviewID)
        _ = try await client.storage.from(photoBucket).remove(paths: [path])
    }

    private func photoPath(userID: UUID, reviewID: UUID) -> String {
        "\(userID.uuidString.lowercased())/\(reviewID.uuidString.lowercased()).jpg"
    }

    private func jpegData(from data: Data) -> Data? {
        guard let image = UIImage(data: data) else { return nil }
        let maxSide: CGFloat = 1600
        let size = image.size
        let scale = min(1, maxSide / max(size.width, size.height))
        let target = CGSize(width: size.width * scale, height: size.height * scale)
        let renderer = UIGraphicsImageRenderer(size: target)
        let resized = renderer.image { _ in
            image.draw(in: CGRect(origin: .zero, size: target))
        }
        return resized.jpegData(compressionQuality: 0.82)
    }

    private func mappedError(_ error: Error, fallback: ReviewServiceError) -> ReviewServiceError {
        let text = String(describing: error).lowercased()
        if text.contains("place_identifier") || text.contains("review-photos") {
            return .schemaNeedsUpdate
        }
        return fallback
    }
}
