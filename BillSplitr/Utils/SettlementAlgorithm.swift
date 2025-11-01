//
//  SettlementAlgorithm.swift
//  BillSplitr
//
//  Created on 2025
//

import Foundation

class SettlementAlgorithm {
    /// Minimize the number of transactions needed to settle all debts
    /// Uses a greedy algorithm to match largest creditors with largest debtors
    static func optimizeSettlements(balances: [UUID: Double]) -> [SettlementTransaction] {
        var creditors: [(id: UUID, amount: Double)] = []
        var debtors: [(id: UUID, amount: Double)] = []
        
        // Separate creditors (positive balance) and debtors (negative balance)
        for (id, balance) in balances {
            if balance > 0.01 {
                creditors.append((id, balance))
            } else if balance < -0.01 {
                debtors.append((id, abs(balance)))
            }
        }
        
        // Sort by amount (largest first) for optimal matching
        creditors.sort { $0.amount > $1.amount }
        debtors.sort { $0.amount > $1.amount }
        
        var transactions: [SettlementTransaction] = []
        var i = 0, j = 0
        
        // Match creditors with debtors
        while i < creditors.count && j < debtors.count {
            var creditor = creditors[i]
            var debtor = debtors[j]
            
            // Settle the minimum of what's owed and what's due
            let settleAmount = min(creditor.amount, debtor.amount)
            
            transactions.append(
                SettlementTransaction(
                    from: debtor.id,
                    to: creditor.id,
                    amount: settleAmount.rounded(toPlaces: 2)
                )
            )
            
            // Update remaining amounts
            creditor.amount -= settleAmount
            debtor.amount -= settleAmount
            
            creditors[i] = creditor
            debtors[j] = debtor
            
            // Move to next creditor/debtor if fully settled
            if creditor.amount < 0.01 {
                i += 1
            }
            if debtor.amount < 0.01 {
                j += 1
            }
        }
        
        return transactions
    }
    
    /// Calculate simplified balances between two users
    static func calculatePairBalance(userId1: UUID, userId2: UUID, balances: [UUID: Double]) -> Double {
        let balance1 = balances[userId1] ?? 0
        let balance2 = balances[userId2] ?? 0
        
        // Positive means userId1 owes userId2
        // Negative means userId2 owes userId1
        return balance1 - balance2
    }
    
    /// Get list of people user owes money to
    static func getDebts(for userId: UUID, balances: [UUID: Double]) -> [(userId: UUID, amount: Double)] {
        var debts: [(UUID, Double)] = []
        
        guard let userBalance = balances[userId], userBalance < 0 else {
            return debts
        }
        
        // Find all creditors
        for (id, balance) in balances where balance > 0 && id != userId {
            // This is a simplified calculation
            // In reality, you'd need to track individual debts
            debts.append((id, abs(userBalance)))
        }
        
        return debts
    }
    
    /// Get list of people who owe user money
    static func getCredits(for userId: UUID, balances: [UUID: Double]) -> [(userId: UUID, amount: Double)] {
        var credits: [(UUID, Double)] = []
        
        guard let userBalance = balances[userId], userBalance > 0 else {
            return credits
        }
        
        // Find all debtors
        for (id, balance) in balances where balance < 0 && id != userId {
            credits.append((id, userBalance))
        }
        
        return credits
    }
}
