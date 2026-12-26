import SwiftUI

struct FilterBar: View {
    @Binding var selectedFilters: Set<CafeFilter>

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Filters")
                .font(.headline)
                .foregroundStyle(Theme.coffeeBrown)
                .accessibilityAddTraits(.isHeader)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(CafeFilter.allCases) { filter in
                        filterButton(filter)
                    }
                }
                .padding(.vertical, 4)
            }
        }
        .padding(.horizontal)
        .padding(.top, 8)
        .accessibilityElement(children: .contain)
    }

    private func filterButton(_ filter: CafeFilter) -> some View {
        let isOn = selectedFilters.contains(filter)
        return Button {
            if isOn {
                selectedFilters.remove(filter)
            } else {
                selectedFilters.insert(filter)
            }
        } label: {
            Text(filter.title)
                .font(.body.weight(.semibold))
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
                .frame(minHeight: 44)
                .foregroundStyle(isOn ? Theme.cream : Theme.coffeeBrown)
                .background(isOn ? Theme.terracotta : Theme.cream)
                .overlay(
                    Capsule()
                        .stroke(Theme.terracotta, lineWidth: 2)
                )
                .clipShape(Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(filter.title)
        .accessibilityValue(isOn ? "On" : "Off")
        .accessibilityHint(filter.accessibilityHint)
        .accessibilityAddTraits(isOn ? [.isButton, .isSelected] : .isButton)
    }
}

#Preview {
    FilterBar(selectedFilters: .constant([.work]))
        .background(Theme.cream)
}
