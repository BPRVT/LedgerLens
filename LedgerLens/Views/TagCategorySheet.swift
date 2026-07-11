//
//  TagCategorySheet.swift
//  LedgerLens
//
//  The sheet that turns a scanned amount (or a blank manual entry) into a tagged expense.
//  Amount, category, merchant, and note in one place; the same view backs both the
//  camera capture and the manual-add fallback.
//

import SwiftUI

/// A plain value passed back to whoever presented the sheet, so the sheet itself
/// never touches SwiftData.
struct ExpenseDraft {
    var amount: Double
    var category: ExpenseCategory
    var note: String
    var merchant: String?
}

struct TagCategorySheet: View {
    /// A parsed amount from the scanner, or nil for manual entry.
    let initialAmount: Double?
    /// A merchant string read off the receipt, if any.
    let merchant: String?
    let onSave: (ExpenseDraft) -> Void

    @Environment(\.dismiss) private var dismiss

    @State private var amountText: String = ""
    @State private var category: ExpenseCategory = .other
    @State private var note: String = ""
    @FocusState private var amountFocused: Bool

    private var amount: Double? { Double(amountText) }
    private var canSave: Bool { (amount ?? 0) > 0 }

    var body: some View {
        NavigationStack {
            Form {
                Section("Amount") {
                    HStack {
                        Text(Locale.current.currencySymbol ?? "$")
                            .font(.system(size: 28, weight: .semibold, design: .rounded))
                            .foregroundStyle(.secondary)
                        TextField("0.00", text: $amountText)
                            .keyboardType(.decimalPad)
                            .font(.system(size: 34, weight: .bold, design: .rounded))
                            .focused($amountFocused)
                    }
                    if let merchant {
                        Label(merchant, systemImage: "storefront")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                }

                Section("Category") {
                    CategoryPicker(selection: $category)
                        .padding(.vertical, 4)
                }

                Section("Note") {
                    TextField("Optional — e.g. client lunch", text: $note, axis: .vertical)
                        .lineLimit(1...3)
                }
            }
            .navigationTitle(initialAmount == nil ? "Add Expense" : "Tag Amount")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        guard let amount else { return }
                        onSave(ExpenseDraft(amount: amount,
                                            category: category,
                                            note: note.trimmingCharacters(in: .whitespacesAndNewlines),
                                            merchant: merchant))
                        dismiss()
                    }
                    .disabled(!canSave)
                    .fontWeight(.bold)
                }
            }
            .onAppear {
                if let initialAmount {
                    amountText = String(format: "%.2f", initialAmount)
                } else {
                    amountFocused = true
                }
            }
        }
    }
}

#Preview("Scanned") {
    TagCategorySheet(initialAmount: 42.99, merchant: "Blue Bottle Coffee") { _ in }
}

#Preview("Manual") {
    TagCategorySheet(initialAmount: nil, merchant: nil) { _ in }
}
