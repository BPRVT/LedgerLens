//
//  CurrencyFormatter.swift
//  LedgerLens
//

import Foundation

/// Formats amounts once, in the user's locale, so every screen agrees on how money looks.
enum CurrencyFormatter {
    private static let formatter: NumberFormatter = {
        let f = NumberFormatter()
        f.numberStyle = .currency
        f.locale = Locale.current
        return f
    }()

    /// "$12.50", "€9,99", … in the current locale.
    static func string(from amount: Double) -> String {
        formatter.string(from: NSNumber(value: amount)) ?? "\(amount)"
    }

    /// A compact form for chart labels: "$1.2k" past a thousand, otherwise the plain amount.
    static func compact(from amount: Double) -> String {
        if amount >= 1000 {
            return (formatter.currencySymbol ?? "$") + String(format: "%.1fk", amount / 1000)
        }
        return string(from: amount)
    }

    /// Pulls the first currency-looking number out of a scanned string like "TOTAL $42.99".
    /// Returns nil when the text has no parseable amount.
    static func parse(_ text: String) -> Double? {
        let cleaned = text.replacingOccurrences(of: ",", with: "")
        let pattern = #"\d+(?:\.\d{1,2})?"#
        guard let range = cleaned.range(of: pattern, options: .regularExpression) else { return nil }
        return Double(cleaned[range])
    }
}
