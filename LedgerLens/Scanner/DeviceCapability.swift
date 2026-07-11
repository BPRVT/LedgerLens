//
//  DeviceCapability.swift
//  LedgerLens
//

import VisionKit

/// One place to ask "can this device actually scan?" so the UI can branch cleanly
/// instead of crashing in the Simulator or on unsupported hardware.
enum DeviceCapability {
    /// True only when DataScannerViewController is both supported (hardware/OS) and
    /// available (camera present and permitted). False in the Simulator.
    static var canLiveScan: Bool {
        DataScannerViewController.isSupported && DataScannerViewController.isAvailable
    }

    /// A human-readable reason to show on the fallback screen.
    static var unavailableReason: String {
        if !DataScannerViewController.isSupported {
            return "Live text scanning needs a device with a camera and iOS 17. "
                 + "You're likely in the Simulator — use Add Manually to try everything else."
        }
        return "The camera isn't available right now. Check camera permission in Settings, "
             + "or use Add Manually to keep logging."
    }
}
