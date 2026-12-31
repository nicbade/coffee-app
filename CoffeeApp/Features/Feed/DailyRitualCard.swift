import SwiftUI

struct DailyRitualCard: View {
    var photoURL: URL?
    var showsFirstSipClub: Bool
    var onExplore: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            ritualCopy
            coverPhoto
        }
        .clipShape(RoundedRectangle(cornerRadius: 25))
        .overlay(
            RoundedRectangle(cornerRadius: 25)
                .stroke(Theme.feedDen, lineWidth: 1)
        )
    }

    private var ritualCopy: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 8) {
                BeanGlyphMark()
                Text("The daily ritual")
                    .font(.caption.weight(.bold))
                    .tracking(1.6)
                    .textCase(.uppercase)
            }
            .foregroundStyle(Theme.feedGoblin)

            VStack(alignment: .leading, spacing: 0) {
                Text("Good brews.")
                    .font(.largeTitle.weight(.semibold))
                    .fontDesign(.serif)
                    .foregroundStyle(Theme.feedPaper)
                Text("Bad habits.")
                    .font(.largeTitle.weight(.semibold))
                    .fontDesign(.serif)
                    .italic()
                    .foregroundStyle(Theme.feedGoblin)
            }
            .accessibilityElement(children: .combine)
            .accessibilityAddTraits(.isHeader)

            Text("Scout out local cafés, log your favorite brews, and hoard the ones worth a second sip.")
                .font(.subheadline)
                .foregroundStyle(Theme.feedRitualBody)
                .fixedSize(horizontal: false, vertical: true)

            Button(action: onExplore) {
                HStack(spacing: 8) {
                    Text("Explore cafés")
                        .font(.subheadline.weight(.bold))
                    Image(systemName: "arrow.right")
                        .accessibilityHidden(true)
                }
                .foregroundStyle(Theme.feedDen)
                .padding(.horizontal, 16)
                .frame(minHeight: 44)
                .background(Theme.feedGoblin)
                .clipShape(Capsule())
            }
            .accessibilityLabel("Explore cafés")
            .accessibilityHint("Opens the nearby café map and address list.")
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.feedDen)
        .overlay(alignment: .bottomTrailing) {
            RitualOrnament()
                .frame(width: 160, height: 160)
                .offset(x: 28, y: 36)
                .accessibilityHidden(true)
        }
    }

    private var coverPhoto: some View {
        ZStack(alignment: .bottom) {
            coverImage
            HStack(alignment: .bottom) {
                goblinStamp
                Spacer()
                if showsFirstSipClub {
                    Text("First Sip Club")
                        .font(.caption.weight(.bold))
                        .tracking(1.2)
                        .textCase(.uppercase)
                        .foregroundStyle(Theme.feedPaper)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 8)
                        .background(Theme.feedDen.opacity(0.95))
                        .clipShape(Capsule())
                        .accessibilityLabel("First Sip Club")
                }
            }
            .padding(14)
        }
        .frame(maxWidth: .infinity)
        .frame(minHeight: 148)
        .clipped()
    }

    @ViewBuilder
    private var coverImage: some View {
        if let photoURL {
            AsyncImage(url: photoURL) { phase in
                switch phase {
                case .success(let image):
                    image
                        .resizable()
                        .scaledToFill()
                default:
                    fallbackCover
                }
            }
            .frame(maxWidth: .infinity, minHeight: 148, maxHeight: 180)
            .clipped()
            .accessibilityLabel("Latest cup photo")
        } else {
            fallbackCover
                .accessibilityLabel("Cup illustration")
        }
    }

    private var fallbackCover: some View {
        ZStack {
            LinearGradient(
                colors: [Theme.feedCoverBrown, Theme.feedCoverBrownDeep],
                startPoint: .top,
                endPoint: .bottom
            )
            Image(systemName: "cup.and.saucer.fill")
                .font(.system(size: 72))
                .foregroundStyle(Theme.feedRitualBody)
                .accessibilityHidden(true)
        }
        .frame(maxWidth: .infinity, minHeight: 148, maxHeight: 180)
    }

    private var goblinStamp: some View {
        VStack(spacing: 2) {
            Text("Goblin")
                .font(.caption2.weight(.semibold))
                .fontDesign(.serif)
                .textCase(.uppercase)
            GoblinMark(fill: Theme.feedDen, detail: Theme.feedGoblin)
                .frame(width: 36, height: 36)
            Text("Approved")
                .font(.caption2.weight(.semibold))
                .fontDesign(.serif)
                .textCase(.uppercase)
        }
        .foregroundStyle(Theme.feedDen)
        .frame(width: 94, height: 94)
        .background(Theme.feedGoblin)
        .clipShape(Circle())
        .overlay(Circle().stroke(Theme.feedDen, lineWidth: 1))
        .rotationEffect(.degrees(-12))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Goblin Approved")
    }
}

private struct BeanGlyphMark: View {
    var body: some View {
        Ellipse()
            .stroke(Theme.feedGoblin, lineWidth: 1.4)
            .frame(width: 10, height: 14)
            .rotationEffect(.degrees(32))
            .accessibilityHidden(true)
    }
}

private struct RitualOrnament: View {
    var body: some View {
        Canvas { context, size in
            let center = CGPoint(x: size.width / 2, y: size.height / 2)
            let stroke = Theme.feedOrnament
            context.stroke(
                Path(ellipseIn: CGRect(x: center.x - 51, y: center.y - 51, width: 102, height: 102)),
                with: .color(stroke),
                lineWidth: 1
            )
            context.stroke(
                Path(ellipseIn: CGRect(x: center.x - 64, y: center.y - 64, width: 128, height: 128)),
                with: .color(stroke),
                style: StrokeStyle(lineWidth: 1, dash: [2, 5])
            )
        }
    }
}

#Preview {
    DailyRitualCard(photoURL: nil, showsFirstSipClub: true, onExplore: {})
        .padding()
        .background(Theme.feedShell)
}
