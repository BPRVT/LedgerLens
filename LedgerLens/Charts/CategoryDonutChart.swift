//
//  CategoryDonutChart.swift
//  LedgerLens
//

import SwiftUI
import Charts

/// One slice of the donut: a category and its summed spend.
struct CategoryTotal: Identifiable {
    let category: ExpenseCategory
    let total: Double
    var id: String { category.rawValue }
}

/// Total-by-category as a donut (Swift Charts `SectorMark`) with the grand total in
/// the hole. Each slice uses the category's own color so it matches the chips and list.
struct CategoryDonutChart: View {
    let totals: [CategoryTotal]

    private var grandTotal: Double {
        totals.reduce(0) { $0 + $1.total }
    }

    var body: some View {
        Chart(totals) { item in
            SectorMark(
                angle: .value("Total", item.total),
                innerRadius: .ratio(0.62),
                angularInset: 1.5
            )
            .cornerRadius(4)
            .foregroundStyle(item.category.color)
        }
        .chartLegend(.hidden)
        .frame(height: 220)
        .overlay {
            VStack(spacing: 2) {
                Text("Total")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Text(CurrencyFormatter.string(from: grandTotal))
                    .font(.title2.bold())
                    .contentTransition(.numericText())
            }
        }
    }
}

#Preview {
    CategoryDonutChart(totals: [
        CategoryTotal(category: .groceries, total: 120),
        CategoryTotal(category: .dining, total: 64),
        CategoryTotal(category: .transport, total: 40),
        CategoryTotal(category: .shopping, total: 88)
    ])
    .padding()
}
