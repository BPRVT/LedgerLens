//
//  DataScannerView.swift
//  LedgerLens
//
//  The VisionKit bridge. Wraps DataScannerViewController in a UIViewControllerRepresentable
//  so SwiftUI can host the live camera feed and receive tapped text as plain strings.
//

import SwiftUI
import VisionKit

struct DataScannerView: UIViewControllerRepresentable {
    /// Called with the raw transcript of whatever text item the user tapped.
    let onTap: (String) -> Void

    func makeUIViewController(context: Context) -> DataScannerViewController {
        // Recognize text only; currency amounts are just text, and we parse the number
        // ourselves so the same code path works for "$42.99", "42.99", and "TOTAL 42.99".
        let scanner = DataScannerViewController(
            recognizedDataTypes: [.text()],
            qualityLevel: .balanced,
            recognizesMultipleItems: true,
            isHighFrameRateTrackingEnabled: true,
            isHighlightingEnabled: true
        )
        scanner.delegate = context.coordinator
        return scanner
    }

    func updateUIViewController(_ scanner: DataScannerViewController, context: Context) {
        // Start scanning once the view is on screen. try? is fine: a failure here just
        // means no live feed, and the overlay/fallback already covers that case.
        try? scanner.startScanning()
    }

    static func dismantleUIViewController(_ scanner: DataScannerViewController, coordinator: Coordinator) {
        scanner.stopScanning()
    }

    func makeCoordinator() -> Coordinator {
        Coordinator(onTap: onTap)
    }

    final class Coordinator: NSObject, DataScannerViewControllerDelegate {
        let onTap: (String) -> Void

        init(onTap: @escaping (String) -> Void) {
            self.onTap = onTap
        }

        func dataScanner(_ dataScanner: DataScannerViewController, didTapOn item: RecognizedItem) {
            guard case let .text(text) = item else { return }
            onTap(text.transcript)
        }
    }
}
