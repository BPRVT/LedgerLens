//
//  ExpenseRow.swift
//  LedgerLens
//

import SwiftUI

/// A single expense as a list row: category glyph, merchant/note, date, and amount.
struct ExpenseRow: View {
    let expense: Expense

    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                Circle()
                    .fill(expense.category.color.opacity(0.16))
                    .frame(width: 44, height: 44)
                Image(systemName: expense.category.symbol)
                    .foregroundStyle(expense.category.color)
            }

            VStack(alignment: .leading, spacing: 2) {
                Text(primaryLine)
                    .font(.body.weight(.medium))
                    .lineLimit(1)
                Text(expense.date, format: .dateTime.month().day().hour().minute())
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            Text(CurrencyFormatter.string(from: expense.amount))
                .font(.body.weight(.semibold))
                .monospacedDigit()
        }
        .padding(.vertical, 4)
    }

    /// Prefer the note, then the scanned merchant, then just the category label.
    private var primaryLine: String {
        if !expense.note.isEmpty { return expense.note }
        if let merchant = expense.merchant, !merchant.isEmpty { return merchant }
        return expense.category.label
    }
}
