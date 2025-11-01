//
//  ExpenseViewModel.swift
//  BillSplitr
//
//  Created on 2025
//

import Foundation
import UIKit
import Combine

@MainActor
class ExpenseViewModel: ObservableObject {
    @Published var expenses: [Expense] = []
    @Published var selectedExpense: Expense?
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    private let supabaseService = SupabaseService.shared
    
    // MARK: - Create Expense
    
    func createExpense(
        groupId: UUID,
        amount: Double,
        description: String,
        category: ExpenseCategory,
        paidBy: UUID,
        splits: [ExpenseSplit],
        receiptImage: UIImage? = nil,
        expenseDate: Date = Date()
    ) async {
        isLoading = true
        errorMessage = nil
        
        do {
            var receiptUrl: String? = nil
            
            // Upload receipt if provided
            if let image = receiptImage {
                receiptUrl = try await supabaseService.uploadReceipt(image: image)
            }
            
            let expense = Expense(
                groupId: groupId,
                paidBy: paidBy,
                amount: amount,
                description: description,
                category: category,
                receiptUrl: receiptUrl,
                expenseDate: expenseDate
            )
            
            let createdExpense = try await supabaseService.createExpense(expense: expense, splits: splits)
            self.expenses.insert(createdExpense, at: 0)
            
            HapticFeedback.success.generate()
        } catch {
            self.errorMessage = error.localizedDescription
            HapticFeedback.error.generate()
        }
        
        isLoading = false
    }
    
    // MARK: - Fetch Expenses
    
    func fetchExpenses(groupId: UUID) async {
        isLoading = true
        errorMessage = nil
        
        do {
            let fetchedExpenses = try await supabaseService.fetchGroupExpenses(groupId: groupId)
            self.expenses = fetchedExpenses
        } catch {
            self.errorMessage = error.localizedDescription
            HapticFeedback.error.generate()
        }
        
        isLoading = false
    }
    
    // MARK: - Update Expense
    
    func updateExpense(_ expense: Expense) async {
        isLoading = true
        errorMessage = nil
        
        do {
            let updatedExpense = try await supabaseService.updateExpense(expense: expense)
            
            if let index = expenses.firstIndex(where: { $0.id == expense.id }) {
                expenses[index] = updatedExpense
            }
            
            HapticFeedback.success.generate()
        } catch {
            self.errorMessage = error.localizedDescription
            HapticFeedback.error.generate()
        }
        
        isLoading = false
    }
    
    // MARK: - Delete Expense
    
    func deleteExpense(id: UUID) async {
        isLoading = true
        errorMessage = nil
        
        do {
            try await supabaseService.deleteExpense(id: id)
            self.expenses.removeAll { $0.id == id }
            HapticFeedback.success.generate()
        } catch {
            self.errorMessage = error.localizedDescription
            HapticFeedback.error.generate()
        }
        
        isLoading = false
    }
    
    // MARK: - Calculate Splits
    
    func calculateEqualSplits(totalAmount: Double, users: [User]) -> [ExpenseSplit] {
        let shareAmount = (totalAmount / Double(users.count)).rounded(toPlaces: 2)
        
        return users.map { user in
            ExpenseSplit(
                expenseId: UUID(), // Will be set when expense is created
                userId: user.id,
                shareAmount: shareAmount,
                user: user
            )
        }
    }
    
    func calculatePercentageSplits(totalAmount: Double, percentages: [UUID: Double]) -> [ExpenseSplit] {
        return percentages.map { (userId, percentage) in
            let shareAmount = (totalAmount * percentage / 100).rounded(toPlaces: 2)
            return ExpenseSplit(
                expenseId: UUID(),
                userId: userId,
                shareAmount: shareAmount
            )
        }
    }
    
    func calculateCustomSplits(amounts: [UUID: Double]) -> [ExpenseSplit] {
        return amounts.map { (userId, amount) in
            ExpenseSplit(
                expenseId: UUID(),
                userId: userId,
                shareAmount: amount.rounded(toPlaces: 2)
            )
        }
    }
    
    // MARK: - Filter & Sort
    
    func filterExpenses(by category: ExpenseCategory? = nil, dateRange: ClosedRange<Date>? = nil) -> [Expense] {
        var filtered = expenses
        
        if let category = category {
            filtered = filtered.filter { $0.category == category }
        }
        
        if let dateRange = dateRange {
            filtered = filtered.filter { dateRange.contains($0.expenseDate) }
        }
        
        return filtered
    }
    
    func getTotalExpenses(for category: ExpenseCategory? = nil) -> Double {
        let filtered = category != nil ? expenses.filter { $0.category == category } : expenses
        return filtered.reduce(0) { $0 + $1.amount }
    }
}
