//
//  DashboardView.swift
//  LedgerLens
//
//  The overview: total-by-category donut, monthly trend line, and the running log of
//  recent expenses. Everything here is derived from the single SwiftData query.
//

import SwiftUI
import SwiftData

struct DashboardView: View {
    @Environment(\.modelContext) private var context

    /// The whole log, newest first. Aggregations below are computed from this.
    @Query(sort: \Expense.date, order: .reverse) private var expenses: [Expense]

    var body: some View {
        NavigationStack {
            Group {
                if expenses.isEmpty {
                    EmptyStateView(
                        symbol: "doc.text.magnifyingglass",
                        title: "No expenses yet",
                        message: "Scan a receipt or tap Add Manually to start your running log. "
                               + "Your totals and trend will appear here."
                    )
                } else {
                    content
                }
            }
            .navigationTitle("Ledger Lens")
        }
    }

    private var content: some View {
        ScrollView {
            VStack(spacing: 24) {
                summaryCard(title: "Spending by category") {
                    CategoryDonutChart(totals: categoryTotals)
                    categoryLegend
                }

                summaryCard(title: "Monthly trend") {
                    if monthlyTotals.count > 1 {
                        MonthlyTrendChart(months: monthlyTotals)
                    } else {
                        Text("One more month of data and a trend line shows up here.")
                            .font(.callout)
                            .foregroundStyle(.secondary)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.vertical, 8)
                    }
                }

                recentSection
            }
            .padding(16)
        }
    }

    // MARK: - Sections

    private func summaryCard<Content: View>(title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(title)
                .font(.headline)
            content()
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.secondarySystemGroupedBackground),
                    in: RoundedRectangle(cornerRadius: 20, style: .continuous))
    }

    private var categoryLegend: some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 120), spacing: 8)], alignment: .leading, spacing: 8) {
            ForEach(categoryTotals) { item in
                HStack(spacing: 6) {
                    Circle().fill(item.category.color).frame(width: 10, height: 10)
                    Text(item.category.label)
                        .font(.caption)
                    Spacer(minLength: 0)
                    Text(CurrencyFormatter.string(from: item.total))
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.secondary)
                }
            }
        }
    }

    private var recentSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Recent")
                .font(.headline)
            VStack(spacing: 0) {
                ForEach(expenses) { expense in
                    ExpenseRow(expense: expense)
                        .padding(.horizontal, 16)
                        .contextMenu {
                            Button(role: .destructive) {
                                delete(expense)
                            } label: {
                                Label("Delete", systemImage: "trash")
                            }
                        }
                    if expense.id != expenses.last?.id {
                        Divider().padding(.leading, 74)
                    }
                }
            }
            .padding(.vertical, 6)
            .background(Color(.secondarySystemGroupedBackground),
                        in: RoundedRectangle(cornerRadius: 20, style: .continuous))
        }
    }

    // MARK: - Aggregation

    /// Sum per category, largest first, dropping any category with no spend.
    private var categoryTotals: [CategoryTotal] {
        Dictionary(grouping: expenses, by: \.category)
            .map { CategoryTotal(category: $0.key, total: $0.value.reduce(0) { $0 + $1.amount }) }
            .filter { $0.total > 0 }
            .sorted { $0.total > $1.total }
    }

    /// Sum per calendar month, oldest first, for the trend line.
    private var monthlyTotals: [MonthlyTotal] {
        let cal = Calendar.current
        let grouped = Dictionary(grouping: expenses) { expense in
            cal.date(from: cal.dateComponents([.year, .month], from: expense.date)) ?? expense.date
        }
        return grouped
            .map { MonthlyTotal(month: $0.key, total: $0.value.reduce(0) { $0 + $1.amount }) }
            .sorted { $0.month < $1.month }
    }

    private func delete(_ expense: Expense) {
        Haptics.warning()
        context.delete(expense)
    }
}

#Preview {
    DashboardView()
        .modelContainer(SampleData.container)
}
