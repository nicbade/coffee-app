import SwiftUI

struct MyReviewsView: View {
    var showsProfileChrome = false

    @Environment(AuthService.self) private var auth
    @Environment(ReviewService.self) private var reviews
    @State private var showAdd = false

    var body: some View {
        NavigationStack {
            Group {
                if reviews.isLoading {
                    ProgressView("Loading reviews")
                        .font(.body)
                        .foregroundStyle(Theme.espresso)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .accessibilityLabel("Loading reviews")
                } else if reviews.reviews.isEmpty {
                    VStack(spacing: 16) {
                        if showsProfileChrome {
                            settingsPlaceholder
                        }
                        Text("No reviews yet.")
                            .font(.title2.weight(.semibold))
                            .foregroundStyle(Theme.espresso)
                        Text("Open Explore to find a café, then add a cup review.")
                            .font(.body)
                            .foregroundStyle(Theme.espresso)
                            .multilineTextAlignment(.center)
                        addButton
                    }
                    .padding(24)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    List {
                        if showsProfileChrome {
                            settingsPlaceholder
                                .listRowBackground(Theme.oatCream)
                        }
                        ForEach(reviews.reviews) { saved in
                            NavigationLink {
                                ReviewDetailView(saved: saved) {}
                            } label: {
                                reviewRow(saved)
                            }
                            .listRowBackground(Theme.oatCream)
                        }
                        .onDelete(perform: deleteAt)
                    }
                    .listStyle(.plain)
                    .scrollContentBackground(.hidden)
                }
            }
            .background(Theme.oatCream)
            .navigationTitle(showsProfileChrome ? "Profile" : "My reviews")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(Theme.oatCream, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbarColorScheme(.light, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Add review") {
                        showAdd = true
                    }
                    .font(.body.weight(.semibold))
                    .foregroundStyle(Theme.espresso)
                    .accessibilityLabel("Add review")
                    .accessibilityHint("Opens a form for a new cup review.")
                }
                if showsProfileChrome {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button("Sign out") {
                            Task { await auth.signOut() }
                        }
                        .font(.body.weight(.semibold))
                        .foregroundStyle(Theme.espresso)
                        .disabled(auth.isBusy)
                        .accessibilityLabel("Sign out")
                        .accessibilityHint("Signs you out of Brewgoblin.")
                    }
                }
            }
            .navigationDestination(isPresented: $showAdd) {
                AddReviewView(existing: nil, startingCafe: nil) { _ in }
            }
            .task {
                await reviews.loadMyReviews()
            }
            .refreshable {
                await reviews.loadMyReviews()
            }
        }
    }

    private var settingsPlaceholder: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Settings")
                .font(.title2.weight(.semibold))
                .foregroundStyle(Theme.espresso)
                .accessibilityAddTraits(.isHeader)
            Text("Username, avatar, and more settings come later.")
                .font(.body)
                .foregroundStyle(Theme.espresso)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.vertical, 8)
    }

    private var addButton: some View {
        Button {
            showAdd = true
        } label: {
            Text("Add review")
                .font(.body.weight(.semibold))
                .frame(maxWidth: .infinity, minHeight: 44)
                .foregroundStyle(Theme.espresso)
                .background(Theme.tangerine)
                .clipShape(RoundedRectangle(cornerRadius: 12))
        }
        .accessibilityLabel("Add review")
        .accessibilityHint("Opens a form for a new cup review.")
    }

    private func reviewRow(_ saved: SavedReview) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(saved.cafe.name)
                .font(.headline)
                .foregroundStyle(Theme.espresso)
            Text(saved.review.drink)
                .font(.body)
                .foregroundStyle(Theme.espresso)
            Text(saved.review.rating == 1 ? "1 bean" : "\(saved.review.rating) beans")
                .font(.body)
                .foregroundStyle(Theme.espresso)
            if let note = saved.review.note, !note.isEmpty {
                Text(note)
                    .font(.subheadline)
                    .foregroundStyle(Theme.espresso)
                    .lineLimit(2)
            }
        }
        .padding(.vertical, 6)
        .accessibilityElement(children: .combine)
        .accessibilityLabel(rowLabel(saved))
    }

    private func rowLabel(_ saved: SavedReview) -> String {
        let beans = saved.review.rating == 1 ? "1 bean" : "\(saved.review.rating) beans"
        var parts = [saved.cafe.name, saved.review.drink, beans]
        if let note = saved.review.note, !note.isEmpty {
            parts.append(note)
        }
        return parts.joined(separator: ", ")
    }

    private func deleteAt(_ offsets: IndexSet) {
        let toDelete = offsets.map { reviews.reviews[$0] }
        Task {
            for saved in toDelete {
                try? await reviews.delete(saved)
            }
        }
    }
}

#Preview {
    MyReviewsView()
        .environment(AuthService())
        .environment(ReviewService(auth: AuthService()))
        .environment(CafeCatalog())
}
