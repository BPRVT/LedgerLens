<img src="icon.png" width="50" align="left" hspace="8" vspace="4" alt="Ledger Lens app icon">

# Ledger Lens

Point your camera at a price and it becomes an expense. Ledger Lens live-scans receipts and price tags, lets you tap the amount you want, tag it with a category, and files it into a running spending log with a total-by-category donut and a monthly trend.

<br clear="left">

## Demo

<!-- Record a short clip on device, export it as "demo.gif", and drop it here in the repo root. Good shot: the reticle over a receipt, tapping the total, the tag sheet, then the new amount landing on the dashboard donut. -->

![Ledger Lens in action](demo.gif)

## The problem it solves

Expense tracking dies on data entry. By the time you've opened an app and typed in "$42.99, groceries, Whole Foods," the receipt is in the bin and the motivation is gone. Ledger Lens removes the typing: the number is already on the paper in front of you, so you point, tap, and pick a category. The log fills itself, and the dashboard turns it into something you'd actually look at.

## Using it

| Step | What happens |
|------|--------------|
| Point the reticle at a receipt or price tag | VisionKit live-scans the text in frame and highlights what it recognizes |
| Tap the amount you want | The tapped text is parsed for a currency value and a tag sheet slides up |
| Pick a category and add a note | A row of SF Symbol chips sets the bucket; the scanned merchant is carried over automatically |
| Tap **Save** | The expense is written to the log, a success haptic fires, and it appears in the session strip |

No camera handy? Every step above works from **Add Manually**, so the whole app is demoable in the Simulator.

Back on the **Dashboard** you get spending-by-category as a donut with the grand total in the middle, a monthly trend line once there's more than one month of data, and the running log where a long-press on any row offers delete.

## What each expense looks like

Expenses are stored with SwiftData, so the log is a real on-device database rather than a file we hand-roll. One record is just:

```swift
Expense(
    amount:   42.99,
    category: .groceries,
    note:     "Weekly shop",
    date:     .now,
    merchant: "Whole Foods"   // optional — captured from the scan
)
```

`category` is persisted as a string and projected back through an `ExpenseCategory` enum that owns each bucket's label, SF Symbol, and color, so a category looks identical on the chip, in the donut, and in the list.

## How the pieces fit

Plain SwiftUI over SwiftData, MVVM-lite, no third-party dependencies.

- **`Scanner/`** owns the camera path. `DataScannerView` wraps `DataScannerViewController` in a `UIViewControllerRepresentable` and hands tapped text back as a plain string; `ScanningOverlay` draws the animated reticle and sweeping scan line; `DeviceCapability` answers "can this device actually scan?" so the Simulator gets a clean fallback instead of a crash; `ScannerScreen` ties them together.
- **`Models/`** is the data: the `Expense` `@Model` and the `ExpenseCategory` enum.
- **`Charts/`** holds the two Swift Charts views — `CategoryDonutChart` (a `SectorMark` donut) and `MonthlyTrendChart` (an `AreaMark` + `LineMark` trend).
- **`Views/`** is the rest of the UI: the dashboard, the category chips, the tag sheet, the list row, and the empty states.
- **`Support/`** is the shared glue — theme colors, haptics, currency formatting, and the in-memory sample data used by previews.

If you want to read the source, start at `Expense.swift` for the data, then `ScannerScreen.swift` for the capture flow, then `DashboardView.swift` for how it all gets aggregated and drawn.

## A couple of design calls

**Tap the amount, don't OCR the whole receipt.** Trying to parse an entire receipt into line items is fragile and wrong often enough to be annoying. Letting the user tap the one number that matters is faster, always correct, and turns the hardest part of the problem into a single gesture.

**Store the raw category, present the friendly one.** The enum is the single source of truth for a bucket's name, glyph, and color. Persisting only its raw string keeps the database tiny and means restyling every "Dining" chip in the app is a one-line change.

## Build and run

You need Xcode 15 or newer and iOS 17+.

1. Open `LedgerLens.xcodeproj`.
2. Under Signing & Capabilities, select your own team. The bundle id is `com.example.LedgerLens`, so change it to something of your own.
3. Run.

**Live scanning requires a physical device.** `DataScannerViewController` needs a real camera and does not run in the Simulator — there, Ledger Lens shows a clear "camera scanning unavailable" screen and you drive everything through **Add Manually** instead. The camera permission string lives in build settings (`INFOPLIST_KEY_NSCameraUsageDescription`), so there is no separate `Info.plist` to maintain.

## Built with

**VisionKit** (`DataScannerViewController` for live text/currency scanning), **SwiftData** (on-device expense store), and **Swift Charts** (the category donut and monthly trend). Plus SwiftUI, and UIKit for haptics.

Fully on-device. No network calls, no accounts, no paid tiers.

## Screenshots

<!-- Drop exported screenshots into a screenshots/ folder and swap these in. -->

| Scanner | Dashboard | Tag sheet |
|---------|-----------|-----------|
| ![Scanner screen](screenshots/scanner.png) | ![Dashboard](screenshots/dashboard.png) | ![Tag sheet](screenshots/tag.png) |

## Ideas for later

Budgets per category with a spent-vs-limit ring. CSV and Apple Wallet export. Recurring expenses. A widget with this month's total. iCloud sync via SwiftData's CloudKit backing.
