//
//  EmptyStateView.swift
//  LedgerLens
//

import SwiftUI

/// A friendly SF Symbols–based empty state, reused wherever a list or chart has
/// nothing to show yet.
struct EmptyStateView: View {
    let symbol: String
    let title: String
    let message: String

    var body: some View {
        VStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(Theme.surfaceGradient)
                    .frame(width: 120, height: 120)
                Image(systemName: symbol)
                    .font(.system(size: 48, weight: .semibold))
                    .foregroundStyle(Theme.brandGradient)
            }
            Text(title)
                .font(.title3.bold())
            Text(message)
                .font(.callout)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 40)
    }
}

#Preview {
    EmptyStateView(symbol: "doc.text.magnifyingglass",
                   title: "No expenses yet",
                   message: "Scan a receipt or add one by hand to start your running log.")
}
