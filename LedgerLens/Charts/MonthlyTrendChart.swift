//
//  MonthlyTrendChart.swift
//  LedgerLens
//

import SwiftUI
import Charts

/// One point on the trend line: the first day of a month and that month's total spend.
struct MonthlyTotal: Identifiable {
    let month: Date
    let total: Double
    var id: Date { month }
}

/// A monthly spend trend as a gradient area + line (Swift Charts `LineMark`/`AreaMark`),
/// with a point on each month so sparse data still reads clearly.
struct MonthlyTrendChart: View {
    let months: [MonthlyTotal]

    var body: some View {
        Chart(months) { point in
            AreaMark(
                x: .value("Month", point.month, unit: .month),
                y: .value("Spend", point.total)
            )
            .foregroundStyle(
                LinearGradient(colors: [Theme.accent.opacity(0.35), Theme.accent.opacity(0.02)],
                               startPoint: .top, endPoint: .bottom)
            )
            .interpolationMethod(.catmullRom)

            LineMark(
                x: .value("Month", point.month, unit: .month),
                y: .value("Spend", point.total)
            )
            .foregroundStyle(Theme.brandGradient)
            .lineStyle(StrokeStyle(lineWidth: 3, lineCap: .round))
            .interpolationMethod(.catmullRom)

            PointMark(
                x: .value("Month", point.month, unit: .month),
                y: .value("Spend", point.total)
            )
            .foregroundStyle(Theme.accent)
            .symbolSize(60)
        }
        .chartXAxis {
            AxisMarks(values: .stride(by: .month)) { _ in
                AxisGridLine()
                AxisValueLabel(format: .dateTime.month(.abbreviated))
            }
        }
        .chartYAxis {
            AxisMarks { value in
                AxisGridLine()
                AxisValueLabel {
                    if let amount = value.as(Double.self) {
                        Text(CurrencyFormatter.compact(from: amount))
                    }
                }
            }
        }
        .frame(height: 200)
    }
}

#Preview {
    let cal = Calendar.current
    let now = Date()
    let sample = (0..<5).reversed().map { offset -> MonthlyTotal in
        let date = cal.date(byAdding: .month, value: -offset, to: now)!
        return MonthlyTotal(month: date, total: Double.random(in: 80...400))
    }
    return MonthlyTrendChart(months: sample).padding()
}
