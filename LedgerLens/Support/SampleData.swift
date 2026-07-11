//
//  SampleData.swift
//  LedgerLens
//
//  An in-memory container seeded with a few expenses so SwiftUI previews and the
//  Simulator have something to show. Never used in a real run.
//

import Foundation
import SwiftData

enum SampleData {
    /// A ready-to-use in-memory model container with a handful of expenses across
    /// categories and a couple of months, so the charts render immediately.
    static var container: ModelContainer = {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try! ModelContainer(for: Expense.self, configurations: config)
        let context = container.mainContext

        let cal = Calendar.current
        let now = Date()
        func daysAgo(_ d: Int) -> Date { cal.date(byAdding: .day, value: -d, to: now)! }

        let seed: [Expense] = [
            Expense(amount: 42.99, category: .groceries, note: "Weekly shop", date: daysAgo(1), merchant: "Whole Foods"),
            Expense(amount: 12.50, category: .dining, note: "Client coffee", date: daysAgo(2), merchant: "Blue Bottle"),
            Expense(amount: 28.00, category: .transport, note: "Airport ride", date: daysAgo(4)),
            Expense(amount: 89.99, category: .shopping, note: "Running shoes", date: daysAgo(6)),
            Expense(amount: 15.75, category: .dining, note: "Lunch", date: daysAgo(9)),
            Expense(amount: 64.20, category: .bills, note: "Electric", date: daysAgo(38)),
            Expense(amount: 22.00, category: .entertainment, note: "Cinema", date: daysAgo(41)),
            Expense(amount: 34.10, category: .groceries, date: daysAgo(45), merchant: "Trader Joe's")
        ]
        seed.forEach { context.insert($0) }
        return container
    }()
}
