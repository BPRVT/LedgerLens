//
//  LedgerLensApp.swift
//  LedgerLens
//
//  Point the camera at a price. Keep the expense.
//

import SwiftUI
import SwiftData

@main
struct LedgerLensApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
                .tint(Theme.accent)
        }
        // One SwiftData store for the whole app; every screen reads and writes the same log.
        .modelContainer(for: Expense.self)
    }
}
