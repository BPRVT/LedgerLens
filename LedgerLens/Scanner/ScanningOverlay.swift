//
//  ScanningOverlay.swift
//  LedgerLens
//
//  The animated reticle drawn on top of the camera feed: four corner brackets and a
//  mint scan line that sweeps up and down. Purely decorative — it never blocks taps.
//

import SwiftUI

struct ScanningOverlay: View {
    /// Drives the vertical position of the sweeping scan line, 0...1.
    @State private var sweep: CGFloat = 0

    var body: some View {
        GeometryReader { geo in
            let side = min(geo.size.width, geo.size.height) * 0.72
            let frame = CGRect(
                x: (geo.size.width - side) / 2,
                y: (geo.size.height - side) / 2,
                width: side,
                height: side
            )

            ZStack {
                // Dim everything outside the reticle so the eye lands inside it.
                Color.black.opacity(0.35)
                    .mask(
                        Rectangle()
                            .overlay(
                                RoundedRectangle(cornerRadius: 28, style: .continuous)
                                    .frame(width: side, height: side)
                                    .blendMode(.destinationOut)
                            )
                            .compositingGroup()
                    )
                    .allowsHitTesting(false)

                CornerBrackets()
                    .stroke(Color.white.opacity(0.95), style: StrokeStyle(lineWidth: 5, lineCap: .round, lineJoin: .round))
                    .frame(width: side, height: side)
                    .position(x: geo.size.width / 2, y: geo.size.height / 2)
                    .allowsHitTesting(false)

                // The sweeping scan line, confined to the reticle.
                LinearGradient(colors: [Theme.scanLine.opacity(0), Theme.scanLine, Theme.scanLine.opacity(0)],
                               startPoint: .leading, endPoint: .trailing)
                    .frame(width: side, height: 3)
                    .shadow(color: Theme.scanLine, radius: 8)
                    .position(x: geo.size.width / 2,
                              y: frame.minY + sweep * side)
                    .allowsHitTesting(false)
            }
            .onAppear {
                withAnimation(.easeInOut(duration: 2.2).repeatForever(autoreverses: true)) {
                    sweep = 1
                }
            }
        }
        .ignoresSafeArea()
    }
}

/// Four L-shaped corner brackets sized to the frame, matching the app icon.
private struct CornerBrackets: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let arm = rect.width * 0.18

        // Top-left
        path.move(to: CGPoint(x: rect.minX, y: rect.minY + arm))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.minX + arm, y: rect.minY))
        // Top-right
        path.move(to: CGPoint(x: rect.maxX - arm, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY + arm))
        // Bottom-right
        path.move(to: CGPoint(x: rect.maxX, y: rect.maxY - arm))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.maxX - arm, y: rect.maxY))
        // Bottom-left
        path.move(to: CGPoint(x: rect.minX + arm, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY - arm))

        return path
    }
}

#Preview {
    ZStack {
        Color.gray
        ScanningOverlay()
    }
}
