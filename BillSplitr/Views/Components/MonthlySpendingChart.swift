//
//  MonthlySpendingChart.swift
//  BillSplitr
//
//  Created on 2025
//

import SwiftUI
import Charts

struct MonthlySpendingChart: View {
    let monthlyData: [MonthlySpending]
    let currency: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: K.Spacing.md) {
            // Header
            HStack {
                Image(systemName: "chart.bar.fill")
                    .font(.title3)
                    .foregroundColor(.appSecondary)
                
                Text("Monthly Spending")
                    .font(.headline)
                    .foregroundColor(.appTextPrimary)
                
                Spacer()
                
                NavigationLink(destination: Text("Analytics")) {
                    Image(systemName: "arrow.up.right")
                        .font(.subheadline.weight(.semibold))
                        .foregroundColor(.appPrimary)
                }
            }
            
            if monthlyData.isEmpty {
                emptyState
            } else {
                VStack(alignment: .leading, spacing: K.Spacing.sm) {
                    // Chart
                    Chart(monthlyData) { item in
                        BarMark(
                            x: .value("Month", item.monthName),
                            y: .value("Amount", item.amount)
                        )
                        .foregroundStyle(
                            LinearGradient(
                                colors: [Color.appPrimary, Color.appSecondary],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                        .cornerRadius(8)
                    }
                    .frame(height: 180)
                    .chartYAxis {
                        AxisMarks(position: .leading) { value in
                            AxisGridLine()
                            AxisValueLabel {
                                if let amount = value.as(Double.self) {
                                    Text(formatAmount(amount))
                                        .font(.caption2)
                                }
                            }
                        }
                    }
                    .chartXAxis {
                        AxisMarks { value in
                            AxisValueLabel {
                                if let month = value.as(String.self) {
                                    Text(month)
                                        .font(.caption)
                                }
                            }
                        }
                    }
                    
                    // Summary Stats
                    HStack(spacing: K.Spacing.lg) {
                        StatBox(
                            title: "Average",
                            value: averageSpending.formatAsCurrency(code: currency),
                            color: .appPrimary
                        )
                        
                        StatBox(
                            title: "Highest",
                            value: highestSpending.formatAsCurrency(code: currency),
                            color: .appError
                        )
                        
                        StatBox(
                            title: "Lowest",
                            value: lowestSpending.formatAsCurrency(code: currency),
                            color: .appSuccess
                        )
                    }
                }
            }
        }
        .padding()
        .background(Color.appCardBackground)
        .cornerRadius(K.CornerRadius.large)
        .shadow(
            color: K.Shadow.subtle.color,
            radius: K.Shadow.subtle.radius,
            x: K.Shadow.subtle.x,
            y: K.Shadow.subtle.y
        )
    }
    
    private var emptyState: some View {
        VStack(spacing: K.Spacing.sm) {
            Image(systemName: "chart.bar")
                .font(.system(size: 40))
                .foregroundColor(.appTextSecondary.opacity(0.5))
            
            Text("No spending data")
                .font(.subheadline.weight(.semibold))
                .foregroundColor(.appTextPrimary)
            
            Text("Start adding expenses to see your monthly trend")
                .font(.caption)
                .foregroundColor(.appTextSecondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, K.Spacing.xl)
    }
    
    private var averageSpending: Double {
        guard !monthlyData.isEmpty else { return 0 }
        let total = monthlyData.reduce(0) { $0 + $1.amount }
        return total / Double(monthlyData.count)
    }
    
    private var highestSpending: Double {
        monthlyData.map { $0.amount }.max() ?? 0
    }
    
    private var lowestSpending: Double {
        monthlyData.map { $0.amount }.min() ?? 0
    }
    
    private func formatAmount(_ amount: Double) -> String {
        if amount >= 1000 {
            return String(format: "%.1fk", amount / 1000)
        }
        return String(format: "%.0f", amount)
    }
}

struct StatBox: View {
    let title: String
    let value: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 4) {
            Text(title)
                .font(.caption)
                .foregroundColor(.appTextSecondary)
            
            Text(value)
                .font(.caption.weight(.semibold))
                .foregroundColor(color)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, K.Spacing.sm)
        .background(color.opacity(0.1))
        .cornerRadius(K.CornerRadius.small)
    }
}
