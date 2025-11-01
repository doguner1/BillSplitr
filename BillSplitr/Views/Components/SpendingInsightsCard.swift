//
//  SpendingInsightsCard.swift
//  BillSplitr
//
//  Created on 2025
//

import SwiftUI
import Charts

struct SpendingInsightsCard: View {
    let insights: SpendingInsights
    let currency: String
    @State private var isExpanded = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: K.Spacing.md) {
            // Header
            Button {
                withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) {
                    isExpanded.toggle()
                }
            } label: {
                HStack {
                    Image(systemName: "chart.pie.fill")
                        .font(.title3)
                        .foregroundColor(.appPrimary)
                    
                    Text("Spending Insights")
                        .font(.headline)
                        .foregroundColor(.appTextPrimary)
                    
                    Spacer()
                    
                    Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                        .font(.subheadline.weight(.semibold))
                        .foregroundColor(.appTextSecondary)
                }
            }
            .buttonStyle(.plain)
            
            if isExpanded {
                expandedContent
            } else {
                collapsedContent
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
    
    // MARK: - Collapsed Content
    
    private var collapsedContent: some View {
        HStack(spacing: K.Spacing.lg) {
            // Mini Pie Chart
            if !insights.categoryBreakdown.isEmpty {
                Chart(insights.categoryBreakdown.prefix(3)) { item in
                    SectorMark(
                        angle: .value("Amount", item.amount),
                        innerRadius: .ratio(0.5),
                        angularInset: 2
                    )
                    .foregroundStyle(by: .value("Category", item.category))
                    .cornerRadius(4)
                }
                .frame(width: 80, height: 80)
                .chartLegend(.hidden)
            }
            
            // Top Category
            VStack(alignment: .leading, spacing: 4) {
                if let topCategory = insights.categoryBreakdown.first {
                    Text(topCategory.category.capitalized)
                        .font(.subheadline.weight(.semibold))
                        .foregroundColor(.appTextPrimary)
                    
                    Text(topCategory.amount.formatAsCurrency(code: currency))
                        .font(.title3.bold())
                        .foregroundColor(.appPrimary)
                    
                    Text("\(Int(topCategory.percentage))% of spending")
                        .font(.caption)
                        .foregroundColor(.appTextSecondary)
                } else {
                    Text("No data available")
                        .font(.subheadline)
                        .foregroundColor(.appTextSecondary)
                }
            }
            
            Spacer()
        }
    }
    
    // MARK: - Expanded Content
    
    private var expandedContent: some View {
        VStack(alignment: .leading, spacing: K.Spacing.lg) {
            // Large Pie Chart
            if !insights.categoryBreakdown.isEmpty {
                Chart(insights.categoryBreakdown) { item in
                    SectorMark(
                        angle: .value("Amount", item.amount),
                        innerRadius: .ratio(0.5),
                        angularInset: 2
                    )
                    .foregroundStyle(by: .value("Category", item.category))
                    .cornerRadius(4)
                }
                .frame(height: 200)
                .chartLegend(position: .bottom, alignment: .leading, spacing: 8)
            }
            
            Divider()
            
            // Stats Grid
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: K.Spacing.md) {
                StatItem(
                    title: "Total Spent",
                    value: insights.totalAmount.formatAsCurrency(code: currency),
                    icon: "dollarsign.circle.fill",
                    color: .appPrimary
                )
                
                StatItem(
                    title: "Daily Average",
                    value: insights.averagePerDay.formatAsCurrency(code: currency),
                    icon: "calendar.circle.fill",
                    color: .appSecondary
                )
                
                if let highestDay = insights.highestSpendingDay {
                    StatItem(
                        title: "Highest Day",
                        value: formatDate(highestDay),
                        icon: "arrow.up.circle.fill",
                        color: .appError
                    )
                }
                
                StatItem(
                    title: "Categories",
                    value: "\(insights.categoryBreakdown.count)",
                    icon: "square.grid.2x2.fill",
                    color: .appSuccess
                )
            }
            
            // 7-Day Trend
            if !insights.dailyTrend.isEmpty {
                Divider()
                
                VStack(alignment: .leading, spacing: K.Spacing.sm) {
                    Text("7-Day Trend")
                        .font(.subheadline.weight(.semibold))
                        .foregroundColor(.appTextPrimary)
                    
                    Chart(insights.dailyTrend) { item in
                        LineMark(
                            x: .value("Date", formatDate(item.date)),
                            y: .value("Amount", item.amount)
                        )
                        .interpolationMethod(.catmullRom)
                        .foregroundStyle(Color.appPrimary)
                        .lineStyle(StrokeStyle(lineWidth: 2))
                        
                        AreaMark(
                            x: .value("Date", formatDate(item.date)),
                            y: .value("Amount", item.amount)
                        )
                        .interpolationMethod(.catmullRom)
                        .foregroundStyle(
                            LinearGradient(
                                colors: [Color.appPrimary.opacity(0.3), Color.appPrimary.opacity(0.05)],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                    }
                    .frame(height: 100)
                    .chartXAxis {
                        AxisMarks(values: .automatic(desiredCount: 3))
                    }
                    .chartYAxis {
                        AxisMarks(position: .leading)
                    }
                }
            }
        }
    }
    
    private func formatDate(_ dateString: String) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        if let date = formatter.date(from: dateString) {
            formatter.dateFormat = "MMM d"
            return formatter.string(from: date)
        }
        return dateString
    }
}

struct StatItem: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    
    var body: some View {
        HStack(spacing: K.Spacing.sm) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundColor(color)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.caption)
                    .foregroundColor(.appTextSecondary)
                
                Text(value)
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(.appTextPrimary)
            }
            
            Spacer()
        }
        .padding(K.Spacing.sm)
        .background(color.opacity(0.1))
        .cornerRadius(K.CornerRadius.medium)
    }
}
