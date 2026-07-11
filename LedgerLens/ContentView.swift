//
//  ContentView.swift
//  LedgerLens
//

import SwiftUI

/// Two tabs: the dashboard (totals and trend) and the scanner (camera capture + manual add).
struct ContentView: View {
    var body: some View {
        TabView {
            DashboardView()
                .tabItem {
                    Label("Dashboard", systemImage: "chart.pie.fill")
                }

            ScannerScreen()
                .tabItem {
                    Label("Scan", systemImage: "viewfinder")
                }
        }
    }
}

#Preview {
    ContentView()
        .modelContainer(SampleData.container)
}
