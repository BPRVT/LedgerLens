//
//  Haptics.swift
//  LedgerLens
//

import UIKit

/// Thin wrapper over UIKit feedback generators so capture moments feel physical.
enum Haptics {
    /// A crisp tap for a successful capture.
    static func success() {
        UINotificationFeedbackGenerator().notificationOccurred(.success)
    }

    /// A light tick for selection changes (tapping a chip, switching a tab).
    static func tap() {
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
    }

    /// A soft warning for deletes and dismissals.
    static func warning() {
        UINotificationFeedbackGenerator().notificationOccurred(.warning)
    }
}
