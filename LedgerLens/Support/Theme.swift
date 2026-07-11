//
//  Theme.swift
//  LedgerLens
//

import SwiftUI

/// Central palette so the app reads as one designed system, not a pile of views.
enum Theme {
    static let accent = Color(red: 0.36, green: 0.28, blue: 0.90)        // indigo
    static let accentSecondary = Color(red: 0.55, green: 0.20, blue: 0.85) // violet
    static let scanLine = Color(red: 0.55, green: 1.0, blue: 0.85)        // mint scan glow

    /// Bold diagonal gradient used for primary actions and the app mark.
    static var brandGradient: LinearGradient {
        LinearGradient(colors: [accent, accentSecondary],
                       startPoint: .topLeading, endPoint: .bottomTrailing)
    }

    /// Soft version of the brand gradient for card backgrounds.
    static var surfaceGradient: LinearGradient {
        LinearGradient(colors: [accent.opacity(0.24), accentSecondary.opacity(0.06)],
                       startPoint: .top, endPoint: .bottom)
    }
}

extension View {
    /// A rounded, gradient-filled "hero" button style used across the app.
    func heroButton() -> some View {
        self
            .font(.headline)
            .foregroundStyle(.white)
            .padding(.vertical, 16)
            .frame(maxWidth: .infinity)
            .background(Theme.brandGradient, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            .shadow(color: Theme.accent.opacity(0.35), radius: 12, y: 6)
    }
}
