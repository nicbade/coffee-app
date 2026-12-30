import SwiftUI

struct FlavorTagPicker: View {
    @Binding var selected: Set<String>

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Flavor tags")
                .font(.body.weight(.semibold))
                .foregroundStyle(Theme.espresso)
                .accessibilityAddTraits(.isHeader)

            Text("Pick any that fit this cup.")
                .font(.body)
                .foregroundStyle(Theme.espresso)

            LazyVGrid(columns: [GridItem(.adaptive(minimum: 120), spacing: 8)], spacing: 8) {
                ForEach(FlavorTag.allCases) { tag in
                    let isOn = selected.contains(tag.rawValue)
                    Button {
                        if isOn {
                            selected.remove(tag.rawValue)
                        } else {
                            selected.insert(tag.rawValue)
                        }
                    } label: {
                        HStack(spacing: 6) {
                            Image(systemName: isOn ? "checkmark" : "plus")
                                .accessibilityHidden(true)
                            Text(tag.rawValue)
                                .font(.body.weight(.semibold))
                        }
                        .frame(maxWidth: .infinity, minHeight: 44)
                        .foregroundStyle(isOn ? Color.white : Theme.espresso)
                        .background(isOn ? Theme.matcha : Color.white)
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(Theme.espresso, lineWidth: 2)
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                    .accessibilityLabel(isOn ? "\(tag.rawValue), selected" : tag.rawValue)
                    .accessibilityHint(isOn ? "Removes this flavor tag." : "Adds this flavor tag.")
                    .accessibilityAddTraits(isOn ? [.isButton, .isSelected] : .isButton)
                }
            }
        }
    }
}

#Preview {
    FlavorTagPicker(selected: .constant(["Nutty"]))
        .padding()
        .background(Theme.oatCream)
}
