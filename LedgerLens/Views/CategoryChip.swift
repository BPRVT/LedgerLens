//
//  CategoryChip.swift
//  LedgerLens
//

import SwiftUI

/// A selectable pill with the category's SF Symbol and color. Filled when selected,
/// tinted-outline when not, so a row of chips reads as a single control.
struct CategoryChip: View {
    let category: ExpenseCategory
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button {
            Haptics.tap()
            action()
        } label: {
            Label(category.label, systemImage: category.symbol)
                .font(.subheadline.weight(.semibold))
                .padding(.vertical, 8)
                .padding(.horizontal, 14)
                .foregroundStyle(isSelected ? .white : category.color)
                .background {
                    if isSelected {
                        Capsule().fill(category.color)
                    } else {
                        Capsule().fill(category.color.opacity(0.14))
                    }
                }
        }
        .buttonStyle(.plain)
    }
}

/// A wrapping row of every category chip, bound to a selection.
struct CategoryPicker: View {
    @Binding var selection: ExpenseCategory

    private let columns = [GridItem(.adaptive(minimum: 110), spacing: 10)]

    var body: some View {
        LazyVGrid(columns: columns, alignment: .leading, spacing: 10) {
            ForEach(ExpenseCategory.allCases) { category in
                CategoryChip(category: category, isSelected: category == selection) {
                    selection = category
                }
            }
        }
    }
}

#Preview {
    CategoryPicker(selection: .constant(.dining))
        .padding()
}
