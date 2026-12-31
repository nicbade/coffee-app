import SwiftUI

/// Simple goblin mark drawn in SwiftUI. Decorative beside the visible Brew Goblin name.
struct GoblinMark: View {
    var fill: Color = Theme.feedGoblin
    var detail: Color = Theme.feedDen

    var body: some View {
        Canvas { context, size in
            let scale = min(size.width, size.height) / 64
            var transform = CGAffineTransform(scaleX: scale, y: scale)
            transform = transform.translatedBy(
                x: (size.width / scale - 64) / 2,
                y: (size.height / scale - 64) / 2
            )

            var ears = Path()
            ears.move(to: CGPoint(x: 16, y: 23))
            ears.addLine(to: CGPoint(x: 4, y: 17))
            ears.addLine(to: CGPoint(x: 8, y: 34))
            ears.addLine(to: CGPoint(x: 18, y: 41))
            ears.addQuadCurve(to: CGPoint(x: 46, y: 41), control: CGPoint(x: 32, y: 54))
            ears.addLine(to: CGPoint(x: 56, y: 34))
            ears.addLine(to: CGPoint(x: 60, y: 17))
            ears.addLine(to: CGPoint(x: 48, y: 23))
            ears.addQuadCurve(to: CGPoint(x: 16, y: 23), control: CGPoint(x: 32, y: 8))
            ears.closeSubpath()
            context.fill(ears.applying(transform), with: .color(fill))

            var brows = Path()
            brows.move(to: CGPoint(x: 19, y: 30))
            brows.addLine(to: CGPoint(x: 27, y: 33))
            brows.move(to: CGPoint(x: 45, y: 30))
            brows.addLine(to: CGPoint(x: 37, y: 33))
            context.stroke(
                brows.applying(transform),
                with: .color(detail),
                style: StrokeStyle(lineWidth: 2.4 * scale, lineCap: .round)
            )

            var smile = Path()
            smile.move(to: CGPoint(x: 24, y: 40))
            smile.addQuadCurve(to: CGPoint(x: 40, y: 39), control: CGPoint(x: 32, y: 48))
            context.stroke(
                smile.applying(transform),
                with: .color(detail),
                style: StrokeStyle(lineWidth: 2.6 * scale, lineCap: .round)
            )
        }
        .accessibilityHidden(true)
    }
}

#Preview {
    GoblinMark()
        .frame(width: 44, height: 44)
        .padding()
        .background(Theme.feedDen)
}
