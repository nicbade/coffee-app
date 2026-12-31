import CoreLocation
import SwiftUI

struct FeedView: View {
    @Binding var selectedTab: AppTab

    @Environment(ReviewService.self) private var reviews
    @State private var locationService = LocationService()
    @State private var cityLabel = "Nearby"
    @State private var geocodeTask: Task<Void, Never>?

    private let recentLimit = 3

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    topBar
                    denIntro
                    DailyRitualCard(
                        photoURL: latestPhotoURL,
                        showsFirstSipClub: !reviews.reviews.isEmpty,
                        onExplore: { selectedTab = .explore }
                    )
                    recentSection
                }
                .padding(.horizontal, 20)
                .padding(.top, 12)
                .padding(.bottom, 96)
            }
            .background(Theme.feedShell)
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: SavedReview.self) { saved in
                ReviewDetailView(saved: saved) {}
            }
            .refreshable {
                await reviews.loadMyReviews()
            }
            .task {
                await reviews.loadMyReviews()
                startLocationIfNeeded()
            }
            .onChange(of: selectedTab) { _, tab in
                guard tab == .feed else { return }
                Task { await reviews.loadMyReviews() }
            }
            .onChange(of: locationService.authorizationStatus) { _, _ in
                startLocationIfNeeded()
            }
            .onChange(of: locationService.location) { _, location in
                guard let location else { return }
                reverseGeocode(location)
            }
        }
    }

    private var topBar: some View {
        HStack(spacing: 8) {
            HStack(spacing: 8) {
                GoblinMark()
                    .frame(width: 32, height: 32)
                    .padding(6)
                    .background(Theme.feedDen)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                Text("Brew Goblin.")
                    .font(.title2.weight(.bold))
                    .fontDesign(.serif)
                    .foregroundStyle(Theme.feedInk)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                    .accessibilityAddTraits(.isHeader)
            }
            .accessibilityElement(children: .combine)
            .accessibilityLabel("Brew Goblin")

            Spacer(minLength: 8)

            Button {
                selectedTab = .explore
            } label: {
                HStack(spacing: 4) {
                    Image(systemName: "mappin")
                        .accessibilityHidden(true)
                    Text(locationChipTitle)
                        .font(.subheadline.weight(.semibold))
                        .lineLimit(1)
                }
                .foregroundStyle(Theme.feedMuted)
                .padding(.horizontal, 8)
                .frame(minWidth: 44, minHeight: 44)
            }
            .accessibilityLabel(locationChipAccessibility)
            .accessibilityHint("Opens Explore, with the nearby map and café addresses.")

            Button {
                selectedTab = .profile
            } label: {
                Image(systemName: "person")
                    .font(.body.weight(.semibold))
                    .foregroundStyle(Theme.feedMoss)
                    .frame(width: 44, height: 44)
                    .background(Theme.feedLichen)
                    .clipShape(Circle())
                    .overlay(Circle().stroke(Theme.feedLineStrong, lineWidth: 1))
            }
            .accessibilityLabel("Open my journal")
            .accessibilityHint("Opens Profile and your reviews.")
        }
        .padding(.bottom, 8)
        .overlay(alignment: .bottom) {
            Rectangle()
                .fill(Theme.feedLineStrong)
                .frame(height: 1)
        }
    }

    private var denIntro: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 8) {
                Rectangle()
                    .fill(Theme.feedMoss)
                    .frame(width: 20, height: 1)
                    .accessibilityHidden(true)
                Text(todayLine)
                    .font(.caption.weight(.bold))
                    .tracking(1.6)
                    .textCase(.uppercase)
                    .foregroundStyle(Theme.feedMoss)
            }
            .accessibilityElement(children: .combine)
            .accessibilityLabel(todayLine)

            HStack(alignment: .firstTextBaseline, spacing: 0) {
                Text("The Goblin Den")
                    .font(.largeTitle.weight(.semibold))
                    .fontDesign(.serif)
                    .foregroundStyle(Theme.feedInk)
                Text(".")
                    .font(.largeTitle.weight(.semibold))
                    .fontDesign(.serif)
                    .foregroundStyle(Theme.feedRust)
            }
            .accessibilityElement(children: .combine)
            .accessibilityLabel("The Goblin Den.")
            .accessibilityAddTraits(.isHeader)

            Text("A coffee journal for the café-obsessed.")
                .font(.body)
                .foregroundStyle(Theme.feedMuted)

            Button {
                selectedTab = .review
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: "plus")
                        .accessibilityHidden(true)
                    Text("Log a cup")
                        .font(.subheadline.weight(.bold))
                }
                .foregroundStyle(Theme.feedPaper)
                .padding(.horizontal, 20)
                .frame(minHeight: 44)
                .background(Theme.feedDen)
                .clipShape(Capsule())
            }
            .accessibilityLabel("Log a cup")
            .accessibilityHint("Opens the Review tab so you can add a cup.")
        }
    }

    private var recentSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .bottom) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Fresh field notes")
                        .font(.caption.weight(.bold))
                        .tracking(1.6)
                        .textCase(.uppercase)
                        .foregroundStyle(Theme.feedMoss)
                    Text("Recent brews")
                        .font(.title.weight(.semibold))
                        .fontDesign(.serif)
                        .foregroundStyle(Theme.feedInk)
                        .accessibilityAddTraits(.isHeader)
                }
                Spacer()
                Button {
                    selectedTab = .profile
                } label: {
                    HStack(spacing: 6) {
                        Text("My journal")
                            .font(.subheadline.weight(.bold))
                        Image(systemName: "arrow.right")
                            .accessibilityHidden(true)
                    }
                    .foregroundStyle(Theme.feedMoss)
                    .frame(minHeight: 44)
                }
                .accessibilityLabel("My journal")
                .accessibilityHint("Opens Profile and your full review list.")
            }

            if reviews.isLoading && reviews.reviews.isEmpty {
                ProgressView("Loading reviews")
                    .font(.body)
                    .foregroundStyle(Theme.feedInk)
                    .frame(maxWidth: .infinity, minHeight: 88)
                    .accessibilityLabel("Loading reviews")
            } else if let errorMessage = reviews.errorMessage, reviews.reviews.isEmpty {
                VStack(alignment: .leading, spacing: 12) {
                    Text(errorMessage)
                        .font(.body)
                        .foregroundStyle(Theme.feedInk)
                    Button("Try again") {
                        Task { await reviews.loadMyReviews() }
                    }
                    .font(.body.weight(.semibold))
                    .foregroundStyle(Theme.feedDen)
                    .frame(minHeight: 44)
                    .accessibilityHint("Loads your cup reviews again.")
                }
                .padding(16)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Theme.feedPaper)
                .overlay(
                    RoundedRectangle(cornerRadius: 22)
                        .stroke(Theme.feedLineStrong, lineWidth: 1)
                )
            } else if reviews.reviews.isEmpty {
                VStack(alignment: .leading, spacing: 12) {
                    Text("No cups yet.")
                        .font(.title3.weight(.semibold))
                        .fontDesign(.serif)
                        .foregroundStyle(Theme.feedInk)
                    Text("Log a cup to start your journal.")
                        .font(.body)
                        .foregroundStyle(Theme.feedMuted)
                    Button {
                        selectedTab = .review
                    } label: {
                        Text("Log a cup")
                            .font(.subheadline.weight(.bold))
                            .foregroundStyle(Theme.feedPaper)
                            .padding(.horizontal, 20)
                            .frame(minHeight: 44)
                            .background(Theme.feedDen)
                            .clipShape(Capsule())
                    }
                    .accessibilityLabel("Log a cup")
                    .accessibilityHint("Opens the Review tab so you can add a cup.")
                }
                .padding(16)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Theme.feedPaper)
                .overlay(
                    RoundedRectangle(cornerRadius: 22)
                        .stroke(Theme.feedLineStrong, lineWidth: 1)
                )
            } else {
                ForEach(Array(recentReviews.enumerated()), id: \.element.id) { index, saved in
                    NavigationLink(value: saved) {
                        FeedReviewCard(saved: saved, tone: index)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private var recentReviews: [SavedReview] {
        Array(reviews.reviews.prefix(recentLimit))
    }

    private var latestPhotoURL: URL? {
        guard let photo = reviews.reviews.first?.review.photo else { return nil }
        return URL(string: photo)
    }

    private var todayLine: String {
        Date.now.formatted(
            Date.FormatStyle()
                .weekday(.wide)
                .month(.wide)
                .day()
                .locale(Locale(identifier: "en_US"))
        )
    }

    private var locationChipTitle: String {
        if locationService.isDenied {
            return "Find cafés"
        }
        return cityLabel
    }

    private var locationChipAccessibility: String {
        if locationService.isDenied {
            return "Location off. Find cafés"
        }
        return cityLabel
    }

    private func startLocationIfNeeded() {
        if locationService.isDenied {
            cityLabel = "Find cafés"
            return
        }
        if locationService.authorizationStatus == .notDetermined {
            locationService.requestWhenInUse()
            return
        }
        locationService.startUpdating()
        if let location = locationService.location {
            reverseGeocode(location)
        }
    }

    private func reverseGeocode(_ location: CLLocation) {
        geocodeTask?.cancel()
        geocodeTask = Task {
            let geocoder = CLGeocoder()
            do {
                let marks = try await geocoder.reverseGeocodeLocation(location)
                guard !Task.isCancelled else { return }
                if let mark = marks.first {
                    cityLabel = formattedCity(mark)
                }
            } catch {
                guard !Task.isCancelled else { return }
                if cityLabel == "Nearby" {
                    cityLabel = "Nearby"
                }
            }
        }
    }

    private func formattedCity(_ mark: CLPlacemark) -> String {
        let city = mark.locality ?? mark.subAdministrativeArea ?? mark.name
        let region = mark.administrativeArea
        switch (city, region) {
        case let (city?, region?) where !city.isEmpty && !region.isEmpty:
            return "\(city), \(region)"
        case let (city?, _) where !city.isEmpty:
            return city
        default:
            return "Nearby"
        }
    }
}

#Preview {
    FeedView(selectedTab: .constant(.feed))
        .environment(ReviewService(auth: AuthService()))
}
