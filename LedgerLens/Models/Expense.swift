//
//  Expense.swift
//  LedgerLens
//

import Foundation
import SwiftData

/// One captured line of spending. Persisted by SwiftData, so the running log survives
/// relaunches with no JSON wrangling of our own.
@Model
final class Expense {
    /// The amount in the user's currency, always stored as a positive Double.
    var amount: Double

    /// Which bucket this belongs to. Stored as the category's raw string.
    var categoryRaw: String

    /// A short free-text note ("client lunch", "weekly shop"). May be empty.
    var note: String

    /// When it was captured. Drives the monthly trend and the sort order.
    var date: Date

    /// The merchant string the scanner read off the receipt, when there was one.
    /// Nil for manually added items.
    var merchant: String?

    init(amount: Double,
         category: ExpenseCategory,
         note: String = "",
         date: Date = .now,
         merchant: String? = nil) {
        self.amount = amount
        self.categoryRaw = category.rawValue
        self.note = note
        self.date = date
        self.merchant = merchant
    }

    /// Typed access to the category, falling back to `.other` if the stored string
    /// is ever out of range.
    var category: ExpenseCategory {
        get { ExpenseCategory(rawValue: categoryRaw) ?? .other }
        set { categoryRaw = newValue.rawValue }
    }
}
