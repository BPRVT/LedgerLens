//
//  ExpenseCategory.swift
//  LedgerLens
//

import SwiftUI

/// A fixed set of spending buckets, each carrying its own SF Symbol and color so a
/// category reads the same way everywhere: chips, the donut, the captured list.
enum ExpenseCategory: String, CaseIterable, Codable, Identifiable {
    case groceries
    case dining
    case transport
    case shopping
    case bills
    case health
    case entertainment
    case other

    var id: String { rawValue }

    var label: String {
        switch self {
        case .groceries:     return "Groceries"
        case .dining:        return "Dining"
        case .transport:     return "Transport"
        case .shopping:      return "Shopping"
        case .bills:         return "Bills"
        case .health:        return "Health"
        case .entertainment: return "Fun"
        case .other:         return "Other"
        }
    }

    var symbol: String {
        switch self {
        case .groceries:     return "cart.fill"
        case .dining:        return "fork.knife"
        case .transport:     return "car.fill"
        case .shopping:      return "bag.fill"
        case .bills:         return "bolt.fill"
        case .health:        return "cross.case.fill"
        case .entertainment: return "gamecontroller.fill"
        case .other:         return "square.grid.2x2.fill"
        }
    }

    var color: Color {
        switch self {
        case .groceries:     return Color(red: 0.20, green: 0.72, blue: 0.48)
        case .dining:        return Color(red: 0.95, green: 0.55, blue: 0.20)
        case .transport:     return Color(red: 0.25, green: 0.60, blue: 0.95)
        case .shopping:      return Color(red: 0.85, green: 0.35, blue: 0.65)
        case .bills:         return Color(red: 0.95, green: 0.75, blue: 0.20)
        case .health:        return Color(red: 0.90, green: 0.30, blue: 0.35)
        case .entertainment: return Color(red: 0.55, green: 0.40, blue: 0.90)
        case .other:         return Color(red: 0.50, green: 0.55, blue: 0.60)
        }
    }
}
