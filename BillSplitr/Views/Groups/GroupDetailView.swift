//
//  GroupDetailView.swift
//  BillSplitr
//
//  Created on 2025
//

import SwiftUI

struct GroupDetailView: View {
    let group: Group
    @StateObject private var viewModel = GroupViewModel()
    @EnvironmentObject var authViewModel: AuthViewModel
    @State private var showAddExpense = false
    @State private var showAddMember = false
    @State private var showSettleUp = false
    @State private var showPayDebt = false
    @State private var selectedMemberData: MemberData?
    
    var body: some View {
        ScrollView {
            VStack(spacing: K.Spacing.xl) {
                // Group Header
                groupHeader
                
                // Quick Stats
                quickStats
                
                // Action Buttons
                actionButtons
                
                // Members Section
                membersSection
                
                // Recent Expenses
                recentExpensesSection
                
                // Balances Section
                balancesSection
            }
            .padding()
        }
        .background(Color.appBackground.ignoresSafeArea())
        .navigationTitle(group.name)
        .navigationBarTitleDisplayMode(.large)
        .sheet(isPresented: $showAddExpense) {
            AddExpenseSheet(group: group)
                .environmentObject(AuthViewModel())
                .onDisappear {
                    Task {
                        await viewModel.fetchGroupDetails(id: group.id)
                    }
                }
        }
        .sheet(isPresented: $showAddMember) {
            AddMemberSheet(group: group)
        }
        .sheet(isPresented: $showSettleUp) {
            Text("Settle Up - Coming Soon")
        }
        .sheet(isPresented: $showPayDebt) {
            if let memberData = selectedMemberData {
                PayDebtSheet(
                    group: group,
                    debtAmount: abs(memberData.balance),
                    creditorName: group.members?.first(where: { $0.id == group.createdBy })?.fullName ?? "Admin"
                )
                .environmentObject(authViewModel)
                .onDisappear {
                    Task {
                        await viewModel.fetchGroupDetails(id: group.id)
                    }
                }
            }
        }
        .task {
            await viewModel.fetchGroupDetails(id: group.id)
        }
    }
    
    // MARK: - Group Header
    
    private var groupHeader: some View {
        VStack(spacing: K.Spacing.md) {
            ZStack {
                Circle()
                    .fill(Color(hex: group.color).opacity(0.2))
                    .frame(width: 100, height: 100)
                
                Text(group.icon)
                    .font(.system(size: 50))
            }
            
            if let description = group.description {
                Text(description)
                    .font(.subheadline)
                    .foregroundColor(.appTextSecondary)
                    .multilineTextAlignment(.center)
            }
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(
            LinearGradient(
                colors: [Color(hex: group.color).opacity(0.1), Color.appBackground],
                startPoint: .top,
                endPoint: .bottom
            )
        )
        .cornerRadius(K.CornerRadius.extraLarge)
    }
    
    // MARK: - Quick Stats
    
    private var quickStats: some View {
        HStack(spacing: K.Spacing.md) {
            GroupStatCard(
                icon: "person.2.fill",
                title: "Members",
                value: "\(viewModel.groupMembers.count)",
                color: .appPrimary
            )
            
            GroupStatCard(
                icon: "receipt.fill",
                title: "Expenses",
                value: "\(group.totalExpensesCount ?? 0)",
                color: .appSecondary
            )
            
            GroupStatCard(
                icon: "dollarsign.circle.fill",
                title: "Balance",
                value: (group.totalBalance ?? 0).formatAsCurrency(code: "USD"),
                color: group.totalBalance ?? 0 >= 0 ? .appSuccess : .appError
            )
        }
    }
    
    // MARK: - Action Buttons
    
    private var actionButtons: some View {
        HStack(spacing: K.Spacing.md) {
            ActionButton(
                title: "Add Expense",
                icon: "plus.circle.fill",
                color: .appPrimary,
                action: { showAddExpense = true }
            )
            
            ActionButton(
                title: "Add Member",
                icon: "person.badge.plus.fill",
                color: .appSecondary,
                action: { showAddMember = true }
            )
            
            ActionButton(
                title: "Settle Up",
                icon: "checkmark.circle.fill",
                color: .appSuccess,
                action: { showSettleUp = true }
            )
        }
    }
    
    // MARK: - Members Section
    
    private var membersSection: some View {
        VStack(alignment: .leading, spacing: K.Spacing.md) {
            Text("Members")
                .font(.title3.bold())
                .foregroundColor(.appTextPrimary)
            
            if viewModel.groupMembers.isEmpty {
                Text("No members yet")
                    .font(.subheadline)
                    .foregroundColor(.appTextSecondary)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding()
            } else {
                ForEach(viewModel.groupMembers) { memberData in
                    MemberRowView(
                        memberData: memberData,
                        isCreator: memberData.member.userId == group.createdBy,
                        currentUserId: authViewModel.currentUser?.id ?? UUID(),
                        onRemove: {
                            // TODO: Remove member
                        },
                        onPayDebt: {
                            selectedMemberData = memberData
                            showPayDebt = true
                        }
                    )
                }
            }
        }
        .padding()
        .background(Color.appCardBackground)
        .cornerRadius(K.CornerRadius.large)
    }
    
    // MARK: - Recent Expenses Section
    
    private var recentExpensesSection: some View {
        VStack(alignment: .leading, spacing: K.Spacing.md) {
            HStack {
                Text("Recent Expenses")
                    .font(.title3.bold())
                    .foregroundColor(.appTextPrimary)
                
                Spacer()
                
                Button("See All") {
                    // Navigate to all expenses
                }
                .font(.subheadline)
                .foregroundColor(.appPrimary)
            }
            
            if viewModel.groupExpenses.isEmpty {
                Text("No expenses yet")
                    .font(.subheadline)
                    .foregroundColor(.appTextSecondary)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding()
            } else {
                ForEach(viewModel.groupExpenses.prefix(5)) { expense in
                    ExpenseRow(expense: expense)
                }
            }
        }
        .padding()
        .background(Color.appCardBackground)
        .cornerRadius(K.CornerRadius.large)
    }
    
    // MARK: - Balances Section
    
    private var balancesSection: some View {
        VStack(alignment: .leading, spacing: K.Spacing.md) {
            Text("Balances")
                .font(.title3.bold())
                .foregroundColor(.appTextPrimary)
            
            if viewModel.groupBalances.isEmpty {
                Text("All settled up! 🎉")
                    .font(.subheadline)
                    .foregroundColor(.appTextSecondary)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding()
            } else {
                ForEach(Array(viewModel.groupBalances.keys), id: \.self) { userId in
                    if let balance = viewModel.groupBalances[userId] {
                        BalanceRow(userId: userId, balance: balance)
                    }
                }
            }
        }
        .padding()
        .background(Color.appCardBackground)
        .cornerRadius(K.CornerRadius.large)
    }
}

// MARK: - Supporting Views

struct GroupStatCard: View {
    let icon: String
    let title: String
    let value: String
    let color: Color
    
    var body: some View {
        VStack(spacing: K.Spacing.sm) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(color)
                .frame(height: 28)
            
            Text(value)
                .font(.title3.bold())
                .foregroundColor(.appTextPrimary)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
            
            Text(title)
                .font(.caption)
                .foregroundColor(.appTextSecondary)
                .lineLimit(1)
        }
        .frame(maxWidth: .infinity, minHeight: 100)
        .padding()
        .background(Color.appCardBackground)
        .cornerRadius(K.CornerRadius.medium)
    }
}

struct ActionButton: View {
    let title: String
    let icon: String
    let color: Color
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: K.Spacing.xs) {
                Image(systemName: icon)
                    .font(.title3)
                
                Text(title)
                    .font(.caption)
            }
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, K.Spacing.md)
            .background(color)
            .cornerRadius(K.CornerRadius.medium)
        }
    }
}

// MARK: - Member Data Model
struct MemberData: Identifiable {
    let id: UUID
    let member: GroupMember
    let user: User
    let balance: Decimal // Positive = gets back (creditor), Negative = owes (debtor)
    
    var balanceText: String {
        if balance == 0 {
            return "Settled up"
        } else if balance > 0 {
            return "Gets back \(balance.formatAsCurrency(code: "TRY"))"
        } else {
            return "Owes \(abs(balance).formatAsCurrency(code: "TRY"))"
        }
    }
    
    var balanceColor: Color {
        if balance == 0 {
            return .appSuccess
        } else if balance > 0 {
            return .appSuccess // Creditor = green
        } else {
            return .appError // Debtor = red
        }
    }
    
    var owesAmount: Decimal {
        return balance < 0 ? abs(balance) : 0
    }
}

struct MemberRowView: View {
    let memberData: MemberData
    let isCreator: Bool
    let currentUserId: UUID
    let onRemove: () -> Void
    let onPayDebt: () -> Void
    
    var body: some View {
        VStack(spacing: 8) {
            HStack(spacing: K.Spacing.md) {
                // Avatar
                Circle()
                    .fill(Color.appPrimary.opacity(0.2))
                    .frame(width: 44, height: 44)
                    .overlay(
                        Text(memberData.user.fullName.prefix(1).uppercased())
                            .font(.headline)
                            .foregroundColor(.appPrimary)
                    )
                
                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 6) {
                        Text(memberData.user.fullName)
                            .font(.subheadline.bold())
                            .foregroundColor(.appTextPrimary)
                        
                        if isCreator {
                            Text("ADMIN")
                                .font(.caption2.bold())
                                .foregroundColor(.white)
                                .padding(.horizontal, 6)
                                .padding(.vertical, 2)
                                .background(Color.appPrimary)
                                .cornerRadius(4)
                        }
                    }
                    
                    Text(memberData.balanceText)
                        .font(.caption)
                        .foregroundColor(memberData.balanceColor)
                }
                
                Spacer()
                
                // Balance amount
                if memberData.balance != 0 {
                    Text(memberData.balance > 0 ? "+\(memberData.balance.formatAsCurrency(code: "TRY"))" : memberData.balance.formatAsCurrency(code: "TRY"))
                        .font(.subheadline.bold())
                        .foregroundColor(memberData.balanceColor)
                } else {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(.appSuccess)
                }
            }
            
            // Pay Debt Button - Only show if:
            // 1. This member owes money (balance < 0)
            // 2. Current user is viewing their own row
            if memberData.balance < 0 && memberData.user.id == currentUserId {
                Button {
                    onPayDebt()
                } label: {
                    HStack {
                        Image(systemName: "creditcard.fill")
                        Text("Pay Debt")
                    }
                    .font(.caption.bold())
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
                    .background(Color.appError)
                    .cornerRadius(8)
                }
            }
        }
        .padding(.vertical, 8)
    }
}

struct ExpenseRow: View {
    let expense: Expense
    
    var body: some View {
        HStack(spacing: K.Spacing.md) {
            // Category Icon
            Text(expense.category.emoji)
                .font(.title3)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(expense.description)
                    .font(.subheadline.bold())
                    .foregroundColor(.appTextPrimary)
                
                Text(expense.expenseDate.formatted(date: .abbreviated, time: .omitted))
                    .font(.caption)
                    .foregroundColor(.appTextSecondary)
            }
            
            Spacer()
            
            Text(expense.amount.formatAsCurrency(code: expense.currency))
                .font(.subheadline.bold())
                .foregroundColor(.appTextPrimary)
        }
        .padding(.vertical, K.Spacing.xs)
    }
}

struct BalanceRow: View {
    let userId: UUID
    let balance: Double
    
    var body: some View {
        HStack {
            Text("User \(userId.uuidString.prefix(8))")
                .font(.subheadline)
                .foregroundColor(.appTextPrimary)
            
            Spacer()
            
            Text(balance.formatAsCurrency(code: "USD"))
                .font(.subheadline.bold())
                .foregroundColor(balance >= 0 ? .appSuccess : .appError)
        }
        .padding(.vertical, K.Spacing.xs)
    }
}
