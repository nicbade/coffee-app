import SwiftUI

struct FeedReviewCard: View {
    let saved: SavedReview
    var tone: Int = 0

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(cardDate)
                .font(.caption.weight(.bold))
                .tracking(1.2)
                .textCase(.uppercase)
                .foregroundStyle(Theme.feedMuted)

            HStack(alignment: .center, spacing: 12) {
                cupTile
                VStack(alignment: .leading, spacing: 4) {
                    Text(saved.review.drink)
                        .font(.body.weight(.bold))
                        .foregroundStyle(Theme.feedInk)
                        .fixedSize(horizontal: false, vertical: true)
                    Text(saved.cafe.name)
                        .font(.subheadline)
                        .foregroundStyle(Theme.feedMuted)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 0)
            }
            .frame(minHeight: 56)

            VStack(alignment: .leading, spacing: 8) {
                beanRow
                if !saved.review.flavorTags.isEmpty {
                    FlowTags(tags: saved.review.flavorTags)
                }
            }
            .padding(.top, 4)
            .overlay(alignment: .top) {
                Rectangle()
                    .fill(Theme.feedLineStrong)
                    .frame(height: 1)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.feedPaper)
        .overlay(
            RoundedRectangle(cornerRadius: 22)
                .stroke(Theme.feedLineStrong, lineWidth: 1)
        )
        .clipShape(RoundedRectangle(cornerRadius: 22))
        .accessibilityElement(children: .combine)
        .accessibilityLabel(cardLabel)
        .accessibilityHint("Opens this cup review.")
    }

    private var cupTile: some View {
        let colors = tileColors
        return Image(systemName: "cup.and.saucer.fill")
            .font(.title3)
            .foregroundStyle(colors.ink)
            .frame(width: 49, height: 49)
            .background(colors.fill)
            .clipShape(RoundedRectangle(cornerRadius: 14))
            .accessibilityHidden(true)
    }

    private var beanRow: some View {
        HStack(spacing: 3) {
            ForEach(1...5, id: \.self) { value in
                BeanGlyph(filled: value <= saved.review.rating)
            }
        }
        .accessibilityHidden(true)
    }

    private var tileColors: (fill: Color, ink: Color) {
        switch tone % 3 {
        case 1:
            (Theme.feedCupTan, Theme.feedCupTanInk)
        case 2:
            (Theme.feedCupPeach, Theme.feedRust)
        default:
            (Theme.feedLichen, Theme.feedMoss)
        }
    }

    private var cardDate: String {
        saved.review.createdAt.formatted(
            Date.FormatStyle()
                .month(.abbreviated)
                .day()
                .locale(Locale(identifier: "en_US"))
        )
    }

    private var cardLabel: String {
        let beans = saved.review.rating == 1 ? "1 out of 5 beans" : "\(saved.review.rating) out of 5 beans"
        var parts = [cardDate, saved.review.drink, saved.cafe.name, beans]
        if !saved.review.flavorTags.isEmpty {
            parts.append(saved.review.flavorTags.joined(separator: ", "))
        }
        return parts.joined(separator: ", ")
    }
}

private struct BeanGlyph: View {
    let filled: Bool

    var body: some View {
        Ellipse()
            .fill(filled ? Theme.feedRust : Color.clear)
            .overlay(
                Ellipse()
                    .stroke(filled ? Theme.feedRust : Theme.feedEmptyBean, lineWidth: 1.4)
            )
            .overlay {
                Capsule()
                    .fill(filled ? Theme.feedPaper : Theme.feedEmptyBean)
                    .frame(width: 1.4, height: 9)
                    .rotationEffect(.degrees(28))
            }
            .frame(width: 11, height: 16)
            .rotationEffect(.degrees(32))
    }
}

private struct FlowTags: View {
    let tags: [String]

    var body: some View {
        TagWrapLayout(spacing: 6) {
            ForEach(tags, id: \.self) { tag in
                Text(tag)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(Theme.feedMuted)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(Theme.feedSand)
                    .clipShape(Capsule())
            }
        }
    }
}

private struct TagWrapLayout: Layout {
    var spacing: CGFloat = 6

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        arrange(proposal: proposal, subviews: subviews).size
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let result = arrange(proposal: proposal, subviews: subviews)
        for (index, origin) in result.origins.enumerated() {
            subviews[index].place(
                at: CGPoint(x: bounds.minX + origin.x, y: bounds.minY + origin.y),
                proposal: .unspecified
            )
        }
    }

    private func arrange(proposal: ProposedViewSize, subviews: Subviews) -> (origins: [CGPoint], size: CGSize) {
        let maxWidth = proposal.width ?? .infinity
        var origins: [CGPoint] = []
        var x: CGFloat = 0
        var y: CGFloat = 0
        var rowHeight: CGFloat = 0
        var width: CGFloat = 0

        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if x > 0, x + size.width > maxWidth {
                x = 0
                y += rowHeight + spacing
                rowHeight = 0
            }
            origins.append(CGPoint(x: x, y: y))
            rowHeight = max(rowHeight, size.height)
            x += size.width + spacing
            width = max(width, x - spacing)
        }

        return (origins, CGSize(width: width, height: y + rowHeight))
    }
}

#Preview {
    FeedReviewCard(
        saved: SavedReview(
            review: Review(
                id: UUID(),
                userId: UUID(),
                cafeId: UUID(),
                drink: "Oat latte",
                isIced: false,
                beanCountry: nil,
                rating: 4,
                flavorTags: ["Nutty"],
                photo: nil,
                note: nil,
                createdAt: Date()
            ),
            cafe: CafeRecord(
                id: UUID(),
                placeIdentifier: "preview",
                name: "Blue Sparrow Coffee",
                address: "1576 N Sherman St, Denver, CO",
                lat: 39.74,
                lng: -104.98
            )
        )
    )
    .padding()
    .background(Theme.feedShell)
}
