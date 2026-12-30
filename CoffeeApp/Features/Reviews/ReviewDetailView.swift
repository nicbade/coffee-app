import SwiftUI

struct ReviewDetailView: View {
    let saved: SavedReview
    var onDeleted: () -> Void

    @Environment(ReviewService.self) private var reviews
    @Environment(\.dismiss) private var dismiss
    @State private var showDeleteConfirm = false
    @State private var current: SavedReview
    @State private var showEditor = false

    init(saved: SavedReview, onDeleted: @escaping () -> Void) {
        self.saved = saved
        self.onDeleted = onDeleted
        _current = State(initialValue: saved)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text(current.cafe.name)
                    .font(.largeTitle.weight(.bold))
                    .foregroundStyle(Theme.espresso)
                    .accessibilityAddTraits(.isHeader)

                if let address = current.cafe.address, !address.isEmpty {
                    Text(address)
                        .font(.body)
                        .foregroundStyle(Theme.espresso)
                }

                labeledValue("Drink", current.review.drink)
                labeledValue("Beans", beanText)
                if current.review.isIced {
                    labeledValue("Iced drink", "Yes")
                }
                if let country = current.review.beanCountry, !country.isEmpty {
                    labeledValue("Bean country", country)
                }
                if !current.review.flavorTags.isEmpty {
                    labeledValue("Flavor tags", current.review.flavorTags.joined(separator: ", "))
                }
                if let note = current.review.note, !note.isEmpty {
                    labeledValue("Note", note)
                }

                if let photo = current.review.photo, let url = URL(string: photo) {
                    AsyncImage(url: url) { phase in
                        switch phase {
                        case .success(let image):
                            image
                                .resizable()
                                .scaledToFill()
                        default:
                            Theme.oatCream
                        }
                    }
                    .frame(maxWidth: .infinity, minHeight: 180, maxHeight: 240)
                    .clipped()
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    .accessibilityLabel("Cup photo")
                }

                Button {
                    showEditor = true
                } label: {
                    Text("Edit review")
                        .font(.body.weight(.semibold))
                        .frame(maxWidth: .infinity, minHeight: 44)
                        .foregroundStyle(Theme.espresso)
                        .background(Theme.tangerine)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                }
                .accessibilityLabel("Edit review")
                .accessibilityHint("Opens this review so you can change it.")

                Button {
                    showDeleteConfirm = true
                } label: {
                    Text("Delete review")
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
                .accessibilityLabel("Delete review")
                .accessibilityHint("Deletes this review after you confirm.")

                if let errorMessage = reviews.errorMessage {
                    Text(errorMessage)
                        .font(.body)
                        .foregroundStyle(Theme.espresso)
                        .accessibilityLabel(errorMessage)
                }
            }
            .padding(24)
        }
        .background(Theme.oatCream)
        .navigationTitle("Review")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(Theme.oatCream, for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
        .toolbarColorScheme(.light, for: .navigationBar)
        .toolbar(.hidden, for: .tabBar)
        .navigationDestination(isPresented: $showEditor) {
            AddReviewView(existing: current, startingCafe: nil) { updated in
                current = updated
            }
        }
        .confirmationDialog("Delete this review?", isPresented: $showDeleteConfirm, titleVisibility: .visible) {
            Button("Delete review", role: .destructive) {
                Task { await deleteReview() }
            }
            Button("Keep review", role: .cancel) {}
        } message: {
            Text("This removes the cup review from your list.")
        }
        .onAppear {
            if let latest = reviews.reviews.first(where: { $0.id == saved.id }) {
                current = latest
            }
        }
    }

    private var beanText: String {
        current.review.rating == 1 ? "1 bean" : "\(current.review.rating) beans"
    }

    private func labeledValue(_ title: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.body.weight(.semibold))
                .foregroundStyle(Theme.espresso)
            Text(value)
                .font(.body)
                .foregroundStyle(Theme.espresso)
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(title), \(value)")
    }

    private func deleteReview() async {
        do {
            try await reviews.delete(current)
            onDeleted()
            dismiss()
        } catch {
            reviews.errorMessage = error.localizedDescription
        }
    }
}
