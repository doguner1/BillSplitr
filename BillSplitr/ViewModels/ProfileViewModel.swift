//
//  ProfileViewModel.swift
//  BillSplitr
//
//  Created on 2025
//

import Foundation
import Combine

@MainActor
class ProfileViewModel: ObservableObject {
    @Published var totalExpensesThisMonth: Double = 0
    @Published var activeGroupsCount: Int = 0
    @Published var totalBalance: Double = 0
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    private let supabaseService = SupabaseService.shared
    
    // MARK: - Fetch Statistics
    
    func fetchStatistics(userId: UUID) async {
        isLoading = true
        errorMessage = nil
        
        do {
            // Fetch user's groups
            let groups = try await supabaseService.fetchUserGroups()
            self.activeGroupsCount = groups.count
            
            // Calculate total expenses for this month
            var monthlyTotal: Double = 0
            var netBalance: Double = 0
            
            for group in groups {
                let expenses = try await supabaseService.fetchGroupExpenses(groupId: group.id)
                
                // Filter for current month
                let calendar = Calendar.current
                let currentMonth = calendar.component(.month, from: Date())
                let currentYear = calendar.component(.year, from: Date())
                
                let monthlyExpenses = expenses.filter { expense in
                    let expenseMonth = calendar.component(.month, from: expense.expenseDate)
                    let expenseYear = calendar.component(.year, from: expense.expenseDate)
                    return expenseMonth == currentMonth && expenseYear == currentYear
                }
                
                monthlyTotal += monthlyExpenses.reduce(0) { $0 + $1.amount }
                
                // Calculate balance for this group
                let balances = try await supabaseService.calculateBalances(groupId: group.id)
                netBalance += balances[userId] ?? 0
            }
            
            self.totalExpensesThisMonth = monthlyTotal
            self.totalBalance = netBalance
            
        } catch {
            self.errorMessage = error.localizedDescription
            HapticFeedback.error.generate()
        }
        
        isLoading = false
    }
}
