import SwiftUI

struct BeanRatingView: View {
    @Binding var rating: Int

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Beans")
                .font(.body.weight(.semibold))
                .foregroundStyle(Theme.espresso)
                .accessibilityAddTraits(.isHeader)

            Text(ratingLabel)
                .font(.body)
                .foregroundStyle(Theme.espresso)
                .accessibilityHidden(true)

            HStack(spacing: 8) {
                ForEach(1...5, id: \.self) { value in
                    Button {
                        rating = value
                    } label: {
                        VStack(spacing: 4) {
                            Image(systemName: value <= rating ? "circle.fill" : "circle")
                                .font(.title2)
                                .accessibilityHidden(true)
                            Text("\(value)")
                                .font(.body.weight(.semibold))
                        }
                        .frame(maxWidth: .infinity, minHeight: 44)
                        .foregroundStyle(Theme.espresso)
                        .background(value <= rating ? Theme.tangerine : Color.white)
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(Theme.espresso, lineWidth: 2)
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                    .accessibilityLabel(beanAccessibilityLabel(value))
                    .accessibilityHint("Sets the rating to \(value) \(value == 1 ? "bean" : "beans").")
                    .accessibilityAddTraits(rating == value ? [.isButton, .isSelected] : .isButton)
                }
            }
            .accessibilityElement(children: .contain)
            .accessibilityLabel("Beans, 1 to 5")
        }
    }

    private var ratingLabel: String {
        if rating == 0 {
            return "Pick 1 to 5 beans."
        }
        return rating == 1 ? "1 bean" : "\(rating) beans"
    }

    private func beanAccessibilityLabel(_ value: Int) -> String {
        let name = value == 1 ? "1 bean" : "\(value) beans"
        if rating == value {
            return "\(name), selected"
        }
        return name
    }
}

#Preview {
    BeanRatingView(rating: .constant(3))
        .padding()
        .background(Theme.oatCream)
}
