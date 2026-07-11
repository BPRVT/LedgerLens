//
//  ScannerScreen.swift
//  LedgerLens
//
//  The camera capture flow. Live-scans text with VisionKit, lets the user tap a detected
//  amount, then tags it and files it into the running log. Falls back to manual entry
//  when there's no camera (Simulator, permissions off, unsupported hardware).
//

import SwiftUI
import SwiftData

struct ScannerScreen: View {
    @Environment(\.modelContext) private var context

    /// The text the user just tapped, waiting to be tagged. Non-nil drives the tag sheet.
    @State private var pendingCapture: String?
    @State private var showManualAdd = false
    /// Items captured in this scanning session, newest first, for the bottom sheet.
    @State private var sessionCaptures: [Expense] = []

    var body: some View {
        ZStack(alignment: .bottom) {
            cameraLayer
            controls
        }
        .sheet(item: $pendingCapture) { text in
            TagCategorySheet(
                initialAmount: CurrencyFormatter.parse(text),
                merchant: merchantGuess(from: text),
                onSave: save
            )
            .presentationDetents([.medium, .large])
        }
        .sheet(isPresented: $showManualAdd) {
            TagCategorySheet(initialAmount: nil, merchant: nil, onSave: save)
                .presentationDetents([.medium, .large])
        }
    }

    // MARK: - Layers

    @ViewBuilder
    private var cameraLayer: some View {
        if DeviceCapability.canLiveScan {
            DataScannerView { transcript in
                Haptics.tap()
                pendingCapture = transcript
            }
            .ignoresSafeArea()
            ScanningOverlay()
        } else {
            unavailableFallback
        }
    }

    private var unavailableFallback: some View {
        ZStack {
            Theme.surfaceGradient.ignoresSafeArea()
            VStack(spacing: 18) {
                Image(systemName: "camera.metering.unknown")
                    .font(.system(size: 64))
                    .foregroundStyle(Theme.brandGradient)
                Text("Camera scanning unavailable")
                    .font(.title2.bold())
                Text(DeviceCapability.unavailableReason)
                    .font(.callout)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)
            }
        }
    }

    private var controls: some View {
        VStack(spacing: 12) {
            if !sessionCaptures.isEmpty {
                capturedStrip
            }
            HStack(spacing: 12) {
                if DeviceCapability.canLiveScan {
                    Label("Tap an amount to capture", systemImage: "hand.tap.fill")
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(.white)
                        .padding(.vertical, 10)
                        .padding(.horizontal, 14)
                        .background(.ultraThinMaterial, in: Capsule())
                }
                Spacer(minLength: 0)
                Button {
                    Haptics.tap()
                    showManualAdd = true
                } label: {
                    Label("Add Manually", systemImage: "plus")
                        .font(.subheadline.bold())
                        .foregroundStyle(.white)
                        .padding(.vertical, 12)
                        .padding(.horizontal, 18)
                        .background(Theme.brandGradient, in: Capsule())
                        .shadow(color: Theme.accent.opacity(0.4), radius: 8, y: 4)
                }
            }
        }
        .padding(.horizontal, 16)
        .padding(.bottom, 12)
    }

    /// A compact "captured this session" bottom strip, matching the request for a
    /// bottom sheet of captured items without stealing the camera view.
    private var capturedStrip: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                ForEach(sessionCaptures) { expense in
                    HStack(spacing: 8) {
                        Image(systemName: expense.category.symbol)
                            .foregroundStyle(expense.category.color)
                        Text(CurrencyFormatter.string(from: expense.amount))
                            .font(.subheadline.bold())
                    }
                    .padding(.vertical, 8)
                    .padding(.horizontal, 12)
                    .background(.ultraThinMaterial, in: Capsule())
                }
            }
            .padding(.horizontal, 2)
        }
    }

    // MARK: - Actions

    private func save(_ draft: ExpenseDraft) {
        let expense = Expense(amount: draft.amount,
                              category: draft.category,
                              note: draft.note,
                              merchant: draft.merchant)
        context.insert(expense)
        sessionCaptures.insert(expense, at: 0)
        Haptics.success()
    }

    /// A cheap heuristic: if the scanned line has letters, keep it as the merchant guess.
    private func merchantGuess(from text: String) -> String? {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.contains(where: \.isLetter) ? trimmed : nil
    }
}

/// Lets `String` be used directly as a `.sheet(item:)` binding.
extension String: Identifiable {
    public var id: String { self }
}

#Preview {
    ScannerScreen()
        .modelContainer(for: Expense.self, inMemory: true)
}
