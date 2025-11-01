//
//  HomeView.swift
//  BillSplitr
//
//  Created on 2025
//

import SwiftUI

struct HomeView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @StateObject private var groupViewModel = GroupViewModel()
    @StateObject private var expenseViewModel = ExpenseViewModel()
    @StateObject private var dashboardViewModel = HomeDashboardViewModel()
    
    @State private var showAddExpense = false
    @State private var showScanReceipt = false
    @State private var showQuickActions = false
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.appBackground.ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: K.Spacing.lg) {
                        // Header Section
                        headerSection
                        
                        // Balance Overview Card
                        balanceOverviewCard
                        
                        // Quick Stats
                        quickStatsSection
                        
                        // Quick Actions Card
                        quickActionsCard
                        
                        // Spending Insights
                        spendingInsightsSection
                        
                        // Upcoming Bills
                        upcomingBillsSection
                        
                        // Group Highlights
                        groupHighlightsSection
                        
                        // Monthly Spending Chart
                        monthlySpendingSection
                        
                        // Recent Expenses Section
                        recentExpensesSection
                    }
                    .padding()
                    .padding(.bottom, 80) // Space for floating button
                }
                
            }
            .navigationTitle("BillSplitr")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showQuickActions = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.title2)
                            .foregroundColor(.appPrimary)
                    }
                }
            }
            .sheet(isPresented: $showAddExpense) {
                Text("Add Expense View")
                // TODO: AddExpenseView()
            }
            .sheet(isPresented: $showScanReceipt) {
                Text("Scan Receipt View")
                // TODO: ScanReceiptView()
            }
            .sheet(isPresented: $showQuickActions) {
                QuickActionsSheet(showAddExpense: $showAddExpense, showScanReceipt: $showScanReceipt)
            }
            .task {
                await loadData()
            }
            .refreshable {
                await loadData()
            }
        }
    }
    
    // MARK: - Header Section
    
    private var headerSection: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(greetingText)
                    .font(.subheadline)
                    .foregroundColor(.appTextSecondary)
                
                Text(authViewModel.currentUser?.fullName ?? "User")
                    .font(.title2.bold())
                    .foregroundColor(.appTextPrimary)
            }
            
            Spacer()
            
            // Notification Bell
            Button {
                // TODO: Navigate to notifications
            } label: {
                ZStack(alignment: .topTrailing) {
                    Image(systemName: "bell.fill")
                        .font(.title3)
                        .foregroundColor(.appTextPrimary)
                    
                    if dashboardViewModel.unreadNotificationsCount > 0 {
                        Circle()
                            .fill(Color.appError)
                            .frame(width: 18, height: 18)
                            .overlay(
                                Text("\(min(dashboardViewModel.unreadNotificationsCount, 9))")
                                    .font(.system(size: 10, weight: .bold))
                                    .foregroundColor(.white)
                            )
                            .offset(x: 8, y: -8)
                    }
                }
                .frame(width: 44, height: 44)
            }
            
            // Profile picture
            Circle()
                .fill(
                    LinearGradient(
                        colors: [Color.appPrimary, Color.appSecondary],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: 50, height: 50)
                .overlay(
                    Text(authViewModel.currentUser?.fullName.prefix(1).uppercased() ?? "U")
                        .font(.title3.bold())
                        .foregroundColor(.white)
                )
        }
    }
    
    private var greetingText: String {
        let hour = Calendar.current.component(.hour, from: Date())
        switch hour {
        case 0..<12:
            return "Good morning,"
        case 12..<17:
            return "Good afternoon,"
        default:
            return "Good evening,"
        }
    }
    
    // MARK: - Balance Overview Card
    
    private var balanceOverviewCard: some View {
        VStack(spacing: K.Spacing.lg) {
            if dashboardViewModel.isLoading {
                ProgressView()
                    .progressViewStyle(.circular)
                    .tint(.white)
            } else if let error = dashboardViewModel.errorMessage {
                VStack(spacing: K.Spacing.sm) {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .foregroundColor(.white)
                    Text(error)
                        .font(.footnote)
                        .foregroundColor(.white.opacity(0.8))
                        .multilineTextAlignment(.center)
                }
                .padding(.horizontal)
            } else if let summary = dashboardViewModel.balanceSummary {
                VStack(spacing: K.Spacing.sm) {
                    Text("Total Balance")
                        .font(.subheadline)
                        .foregroundColor(.white.opacity(0.8))
                    
                    Text(summary.netBalance.formatAsCurrency(code: authViewModel.currentUser?.preferredCurrency ?? "USD"))
                        .font(.system(size: 42, weight: .bold))
                        .foregroundColor(.white)
                }
                
                HStack(spacing: K.Spacing.xl) {
                    VStack(spacing: K.Spacing.sm) {
                        Text("You Owe")
                            .font(.caption)
                            .foregroundColor(.white.opacity(0.7))
                        
                        Text(summary.totalYouOwe.formatAsCurrency(code: authViewModel.currentUser?.preferredCurrency ?? "USD"))
                            .font(.title3.bold())
                            .foregroundColor(.appError)
                    }
                    
                    Rectangle()
                        .fill(Color.white.opacity(0.3))
                        .frame(width: 1, height: 40)
                    
                    VStack(spacing: K.Spacing.sm) {
                        Text("You Are Owed")
                            .font(.caption)
                            .foregroundColor(.white.opacity(0.7))
                        
                        Text(summary.totalYouAreOwed.formatAsCurrency(code: authViewModel.currentUser?.preferredCurrency ?? "USD"))
                            .font(.title3.bold())
                            .foregroundColor(.appSuccess)
                    }
                }
            } else {
                Text("Balance data unavailable")
                    .font(.footnote)
                    .foregroundColor(.white.opacity(0.8))
            }
        }
        .padding(K.Spacing.xl)
        .frame(maxWidth: .infinity)
        .background(
            LinearGradient(
                colors: [Color.appPrimary, Color.appSecondary],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .cornerRadius(K.CornerRadius.extraLarge)
        .shadow(
            color: Color.appPrimary.opacity(0.3),
            radius: 20,
            x: 0,
            y: 10
        )
    }
    
    // MARK: - Quick Stats Section
    
    @ViewBuilder
    private var quickStatsSection: some View {
        if dashboardViewModel.isLoadingQuickStats {
            HStack(spacing: K.Spacing.md) {
                ForEach(quickStatPlaceholderConfigs, id: \.title) { config in
                    StatCard(
                        icon: config.icon,
                        title: config.title,
                        value: "--",
                        color: config.color
                    )
                    .redacted(reason: .placeholder)
                }
            }
        } else if let error = dashboardViewModel.quickStatsError {
            VStack(spacing: K.Spacing.md) {
                Text("Quick stats yüklenemedi")
                    .font(.subheadline)
                    .foregroundColor(.appTextPrimary)
                Text(error)
                    .font(.caption)
                    .multilineTextAlignment(.center)
                    .foregroundColor(.appTextSecondary)
                Button("Tekrar dene") {
                    Task {
                        await dashboardViewModel.loadQuickStats()
                    }
                }
                .buttonStyle(.bordered)
            }
            .frame(maxWidth: .infinity)
            .padding()
            .background(Color.appCardBackground)
            .cornerRadius(K.CornerRadius.large)
            .shadow(
                color: K.Shadow.subtle.color,
                radius: K.Shadow.subtle.radius,
                x: K.Shadow.subtle.x,
                y: K.Shadow.subtle.y
            )
        } else if let stats = dashboardViewModel.quickStats {
            let currencyCode = authViewModel.currentUser?.preferredCurrency ?? "USD"
            let trend = monthTrendDescription(for: stats)
            HStack(spacing: K.Spacing.md) {
                StatCard(
                    icon: "person.2.fill",
                    title: "Groups",
                    value: "\(stats.groupsCount)",
                    color: .appPrimary
                )
                
                StatCard(
                    icon: "dollarsign.circle.fill",
                    title: "Expenses",
                    value: "\(stats.totalExpensesCount)",
                    color: .appSecondary,
                    footnote: stats.totalExpensesAmount.formatAsCurrency(code: currencyCode)
                )
                
                StatCard(
                    icon: "chart.bar.fill",
                    title: "This Month",
                    value: stats.thisMonthShare.formatAsCurrency(code: currencyCode),
                    color: .appSuccess,
                    footnote: trend?.text,
                    footnoteColor: trend?.color ?? .appTextSecondary
                )
            }
        } else {
            HStack(spacing: K.Spacing.md) {
                ForEach(quickStatPlaceholderConfigs, id: \.title) { config in
                    StatCard(
                        icon: config.icon,
                        title: config.title,
                        value: "--",
                        color: config.color
                    )
                }
            }
        }
    }
    
    // MARK: - Recent Expenses Section
    
    private var recentExpensesSection: some View {
        VStack(alignment: .leading, spacing: K.Spacing.md) {
            HStack {
                Text("Recent Expenses")
                    .font(.title3.bold())
                    .foregroundColor(.appTextPrimary)
                
                Spacer()
                
                NavigationLink(destination: Text("All Expenses")) {
                    Text("See All")
                        .font(.subheadline)
                        .foregroundColor(.appPrimary)
                }
            }
            
            if dashboardViewModel.isLoadingRecentExpenses {
                VStack(spacing: K.Spacing.md) {
                    ForEach(0..<3, id: \.self) { _ in
                        RoundedRectangle(cornerRadius: K.CornerRadius.large)
                            .fill(Color.appCardBackground)
                            .frame(height: 76)
                            .redacted(reason: .placeholder)
                            .shadow(
                                color: K.Shadow.subtle.color,
                                radius: K.Shadow.subtle.radius,
                                x: K.Shadow.subtle.x,
                                y: K.Shadow.subtle.y
                            )
                    }
                }
            } else if let error = dashboardViewModel.recentExpensesError {
                VStack(spacing: K.Spacing.md) {
                    Text("Expenses yüklenemedi")
                        .font(.subheadline)
                        .foregroundColor(.appTextPrimary)
                    Text(error)
                        .font(.caption)
                        .multilineTextAlignment(.center)
                        .foregroundColor(.appTextSecondary)
                    Button("Tekrar dene") {
                        Task { await dashboardViewModel.loadRecentExpenses() }
                    }
                    .buttonStyle(.bordered)
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.appCardBackground)
                .cornerRadius(K.CornerRadius.large)
                .shadow(
                    color: K.Shadow.subtle.color,
                    radius: K.Shadow.subtle.radius,
                    x: K.Shadow.subtle.x,
                    y: K.Shadow.subtle.y
                )
            } else if dashboardViewModel.recentExpenses.isEmpty {
                EmptyStateView(
                    icon: "dollarsign.circle",
                    title: "No Expenses Yet",
                    message: "Start by adding your first expense or scanning a receipt",
                    actionTitle: "Add Expense",
                    action: { showAddExpense = true }
                )
                .padding(.top, K.Spacing.lg)
            } else {
                VStack(spacing: K.Spacing.md) {
                    ForEach(dashboardViewModel.recentExpenses) { expense in
                        HomeExpenseRowView(expense: expense)
                    }
                }
            }
        }
    }
    
    // MARK: - Quick Actions Card
    
    private var quickActionsCard: some View {
        Button {
            showQuickActions = true
        } label: {
            HStack(spacing: K.Spacing.md) {
                Image(systemName: "bolt.circle.fill")
                    .font(.title2)
                    .foregroundColor(.appPrimary)
                
                VStack(alignment: .leading, spacing: 4) {
                    Text("Quick Actions")
                        .font(.headline)
                        .foregroundColor(.appTextPrimary)
                    
                    Text("Scan, add, or request payments")
                        .font(.caption)
                        .foregroundColor(.appTextSecondary)
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(.appTextSecondary)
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
        .buttonStyle(.plain)
    }
    
    // MARK: - Group Highlights Section
    
    private var groupHighlightsSection: some View {
        VStack(alignment: .leading, spacing: K.Spacing.md) {
            HStack {
                Text("Your Groups")
                    .font(.title3.bold())
                    .foregroundColor(.appTextPrimary)
                
                Spacer()
                
                if !groupViewModel.groups.isEmpty {
                    NavigationLink(destination: Text("All Groups")) {
                        Text("See All")
                            .font(.subheadline)
                            .foregroundColor(.appPrimary)
                    }
                }
            }
            
            if groupViewModel.isLoading {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: K.Spacing.md) {
                        ForEach(0..<3, id: \.self) { _ in
                            RoundedRectangle(cornerRadius: K.CornerRadius.large)
                                .fill(Color.appCardBackground)
                                .frame(width: 160, height: 180)
                                .redacted(reason: .placeholder)
                        }
                    }
                }
            } else if groupViewModel.groups.isEmpty {
                EmptyStateView(
                    icon: "person.2.circle",
                    title: "No Groups Yet",
                    message: "Create your first group to start splitting expenses",
                    actionTitle: "Create Group",
                    action: { /* TODO: Navigate to create group */ }
                )
                .padding(.top, K.Spacing.lg)
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: K.Spacing.md) {
                        ForEach(groupViewModel.groups.prefix(5)) { group in
                            GroupHighlightCard(group: group)
                        }
                    }
                }
            }
        }
    }
    
    // MARK: - Spending Insights Section
    
    @ViewBuilder
    private var spendingInsightsSection: some View {
        if dashboardViewModel.isLoadingInsights {
            RoundedRectangle(cornerRadius: K.CornerRadius.large)
                .fill(Color.appCardBackground)
                .frame(height: 200)
                .redacted(reason: .placeholder)
                .shadow(
                    color: K.Shadow.subtle.color,
                    radius: K.Shadow.subtle.radius,
                    x: K.Shadow.subtle.x,
                    y: K.Shadow.subtle.y
                )
        } else if let insights = dashboardViewModel.spendingInsights {
            SpendingInsightsCard(
                insights: insights,
                currency: authViewModel.currentUser?.preferredCurrency ?? "USD"
            )
        }
    }
    
    // MARK: - Upcoming Bills Section
    
    @ViewBuilder
    private var upcomingBillsSection: some View {
        if dashboardViewModel.isLoadingBills {
            RoundedRectangle(cornerRadius: K.CornerRadius.large)
                .fill(Color.appCardBackground)
                .frame(height: 180)
                .redacted(reason: .placeholder)
                .shadow(
                    color: K.Shadow.subtle.color,
                    radius: K.Shadow.subtle.radius,
                    x: K.Shadow.subtle.x,
                    y: K.Shadow.subtle.y
                )
        } else if !dashboardViewModel.upcomingBills.isEmpty || dashboardViewModel.billsError == nil {
            UpcomingBillsCard(
                bills: dashboardViewModel.upcomingBills,
                currency: authViewModel.currentUser?.preferredCurrency ?? "USD"
            )
        }
    }
    
    // MARK: - Monthly Spending Section
    
    @ViewBuilder
    private var monthlySpendingSection: some View {
        if dashboardViewModel.isLoadingMonthly {
            RoundedRectangle(cornerRadius: K.CornerRadius.large)
                .fill(Color.appCardBackground)
                .frame(height: 300)
                .redacted(reason: .placeholder)
                .shadow(
                    color: K.Shadow.subtle.color,
                    radius: K.Shadow.subtle.radius,
                    x: K.Shadow.subtle.x,
                    y: K.Shadow.subtle.y
                )
        } else if !dashboardViewModel.monthlySpending.isEmpty {
            MonthlySpendingChart(
                monthlyData: dashboardViewModel.monthlySpending,
                currency: authViewModel.currentUser?.preferredCurrency ?? "USD"
            )
        }
    }
    
    // MARK: - Load Data
    
    private func loadData() async {
        async let groupsTask: Void = groupViewModel.fetchGroups()
        async let balanceTask: Void = dashboardViewModel.loadBalanceSummary()
        async let statsTask: Void = dashboardViewModel.loadQuickStats()
        async let recentTask: Void = dashboardViewModel.loadRecentExpenses()
        async let insightsTask: Void = dashboardViewModel.loadSpendingInsights()
        async let billsTask: Void = dashboardViewModel.loadUpcomingBills()
        async let monthlyTask: Void = dashboardViewModel.loadMonthlySpending()
        async let notificationsTask: Void = dashboardViewModel.loadUnreadNotificationsCount()
        _ = await (groupsTask, balanceTask, statsTask, recentTask, insightsTask, billsTask, monthlyTask, notificationsTask)
    }
    
    // MARK: - Month Trend Description
    
    private func monthTrendDescription(for stats: HomeQuickStats) -> (text: String, color: Color)? {
        guard let previous = stats.previousMonthShare else { return nil }
        if previous == 0 {
            if stats.thisMonthShare == 0 {
                return (text: "No change", color: .appTextSecondary)
            } else {
                return (text: "+∞ vs last month", color: .appSuccess)
            }
        }
        let change = (stats.thisMonthShare - previous) / abs(previous)
        let percentage = (change * 100).rounded(toPlaces: 1)
        if percentage == 0 {
            return (text: "No change", color: .appTextSecondary)
        } else if percentage > 0 {
            return (text: String(format: "+%.1f%% vs last month", percentage), color: .appSuccess)
        } else {
            return (text: String(format: "%.1f%% vs last month", percentage), color: .appError)
        }
    }
    
    // MARK: - Quick Stat Placeholder Configs
    
    private struct QuickStatPlaceholderConfig: Hashable {
        let icon: String
        let title: String
        let color: Color
    }
    
    private let quickStatPlaceholderConfigs: [QuickStatPlaceholderConfig] = [
        QuickStatPlaceholderConfig(icon: "person.2.fill", title: "Groups", color: .appPrimary),
        QuickStatPlaceholderConfig(icon: "dollarsign.circle.fill", title: "Expenses", color: .appSecondary),
        QuickStatPlaceholderConfig(icon: "chart.bar.fill", title: "This Month", color: .appSuccess)
    ]
}

// MARK: - Stat Card

struct StatCard: View {
    let icon: String
    let title: String
    let value: String
    let color: Color
    let footnote: String?
    let footnoteColor: Color

    init(
        icon: String,
        title: String,
        value: String,
        color: Color,
        footnote: String? = nil,
        footnoteColor: Color = .appTextSecondary
    ) {
        self.icon = icon
        self.title = title
        self.value = value
        self.color = color
        self.footnote = footnote
        self.footnoteColor = footnoteColor
    }

    var body: some View {
        VStack(spacing: K.Spacing.sm) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(color)
            
            Text(value)
                .font(.title3.bold())
                .foregroundColor(.appTextPrimary)
            
            Text(title)
                .font(.caption)
                .foregroundColor(.appTextSecondary)
            
            if let footnote {
                Text(footnote)
                    .font(.caption2)
                    .foregroundColor(footnoteColor)
            }
        }
        .frame(maxWidth: .infinity)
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
}

// MARK: - Expense Row View

struct HomeExpenseRowView: View {
    let expense: HomeRecentExpense
    
    var body: some View {
        HStack(spacing: K.Spacing.md) {
            // Category icon
            ZStack {
                Circle()
                    .fill(expense.category.color.opacity(0.2))
                    .frame(width: 50, height: 50)
                
                Text(expense.category.emoji)
                    .font(.title2)
            }
            
            // Expense info
            VStack(alignment: .leading, spacing: 4) {
                Text(expense.description)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.appTextPrimary)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(expense.expenseDate.formatted(style: .medium))
                        .font(.caption)
                        .foregroundColor(.appTextSecondary)
                    Text("Paid by \(expense.paidByName) · \(expense.groupName)")
                        .font(.caption2)
                        .foregroundColor(.appTextSecondary)
                }
            }
            
            Spacer()
            
            // Amount
            Text(expense.amount.formatAsCurrency(code: expense.currency))
                .font(.system(size: 16, weight: .bold))
                .foregroundColor(.appPrimary)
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
}

// MARK: - Empty State View

struct EmptyStateView: View {
    let icon: String
    let title: String
    let message: String
    let actionTitle: String?
    let action: (() -> Void)?
    
    var body: some View {
        VStack(spacing: K.Spacing.md) {
            ZStack {
                Circle()
                    .fill(Color.appTextSecondary.opacity(0.1))
                    .frame(width: 80, height: 80)
                
                Image(systemName: icon)
                    .font(.system(size: 36))
                    .foregroundColor(.appTextSecondary.opacity(0.6))
            }
            
            VStack(spacing: 8) {
                Text(title)
                    .font(.headline)
                    .foregroundColor(.appTextPrimary)
                
                Text(message)
                    .font(.caption)
                    .foregroundColor(.appTextSecondary)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
            }
            
            if let actionTitle = actionTitle, let action = action {
                Button(action: action) {
                    HStack {
                        Image(systemName: "plus.circle.fill")
                        Text(actionTitle)
                    }
                    .font(.subheadline.bold())
                    .foregroundColor(.white)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 10)
                    .background(Color.appPrimary)
                    .cornerRadius(10)
                }
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 24)
    }
}

// MARK: - Group Highlight Card

struct GroupHighlightCard: View {
    let group: Group
    
    var body: some View {
        VStack(alignment: .leading, spacing: K.Spacing.sm) {
            // Group icon
            Text(group.icon)
                .font(.system(size: 40))
                .frame(width: 60, height: 60)
                .background(
                    Circle()
                        .fill(Color(hex: group.color).opacity(0.2))
                )
            
            // Group name
            Text(group.name)
                .font(.headline)
                .foregroundColor(.appTextPrimary)
                .lineLimit(2)
                .fixedSize(horizontal: false, vertical: true)
            
            Spacer()
            
            // Member count
            HStack(spacing: 4) {
                Image(systemName: "person.2.fill")
                    .font(.caption)
                    .foregroundColor(.appTextSecondary)
                
                Text("\(group.totalExpensesCount ?? 0) expenses")
                    .font(.caption)
                    .foregroundColor(.appTextSecondary)
            }
            
            // Balance (placeholder)
            Text("Tap to view")
                .font(.caption2)
                .foregroundColor(.appPrimary)
        }
        .padding()
        .frame(width: 160, height: 180)
        .background(Color.appCardBackground)
        .cornerRadius(K.CornerRadius.large)
        .shadow(
            color: K.Shadow.subtle.color,
            radius: K.Shadow.subtle.radius,
            x: K.Shadow.subtle.x,
            y: K.Shadow.subtle.y
        )
    }
}

// MARK: - Preview

struct HomeView_Previews: PreviewProvider {
    static var previews: some View {
        HomeView()
            .environmentObject(AuthViewModel())
    }
}
