//
//  WalletViewModel.swift
//  BillSplitr
//
//  Created on 2025
//

import Foundation
import Combine

@MainActor
final class WalletViewModel: ObservableObject {
    @Published var wallet: Wallet?
    @Published var transactions: [Transaction] = []
    @Published var paymentCards: [PaymentCard] = []
    
    @Published var isLoading = false
    @Published var isLoadingTransactions = false
    @Published var isLoadingCards = false
    
    @Published var errorMessage: String?
    @Published var showError = false
    
    @Published var balanceHidden = false
    
    private let supabaseService = SupabaseService.shared
    
    // MARK: - Fetch Wallet
    
    func fetchWallet() async {
        isLoading = true
        errorMessage = nil
        
        do {
            let fetchedWallet = try await supabaseService.fetchWallet()
            self.wallet = fetchedWallet
        } catch {
            self.errorMessage = error.localizedDescription
            self.showError = true
            HapticFeedback.error.generate()
        }
        
        isLoading = false
    }
    
    // MARK: - Fetch Transactions
    
    func fetchTransactions(limit: Int = 10) async {
        isLoadingTransactions = true
        errorMessage = nil
        
        do {
            let fetchedTransactions = try await supabaseService.fetchTransactions(limit: limit)
            self.transactions = fetchedTransactions
        } catch {
            self.errorMessage = error.localizedDescription
            self.showError = true
        }
        
        isLoadingTransactions = false
    }
    
    // MARK: - Fetch Payment Cards
    
    func fetchPaymentCards() async {
        isLoadingCards = true
        errorMessage = nil
        
        do {
            let fetchedCards = try await supabaseService.fetchPaymentCards()
            self.paymentCards = fetchedCards
        } catch {
            self.errorMessage = error.localizedDescription
            self.showError = true
        }
        
        isLoadingCards = false
    }
    
    // MARK: - Add Balance
    
    func addBalance(amount: Decimal, cardId: UUID?, description: String = "Bakiye yükleme") async -> Bool {
        isLoading = true
        errorMessage = nil
        
        do {
            let result = try await supabaseService.addWalletBalance(
                amount: amount,
                paymentMethod: cardId != nil ? "card" : "bank_transfer",
                cardId: cardId,
                description: description
            )
            
            if result.success {
                // Update wallet balance
                if var currentWallet = self.wallet {
                    currentWallet.balance = result.newBalance
                    currentWallet.lastTransactionAt = Date()
                    self.wallet = currentWallet
                }
                
                // Refresh transactions
                await fetchTransactions()
                
                HapticFeedback.success.generate()
                isLoading = false
                return true
            } else {
                self.errorMessage = result.message
                self.showError = true
                HapticFeedback.error.generate()
                isLoading = false
                return false
            }
        } catch {
            self.errorMessage = error.localizedDescription
            self.showError = true
            HapticFeedback.error.generate()
            isLoading = false
            return false
        }
    }
    
    // MARK: - Delete Card
    
    func deleteCard(cardId: UUID) async {
        isLoading = true
        errorMessage = nil
        
        do {
            try await supabaseService.deletePaymentCard(cardId: cardId)
            self.paymentCards.removeAll { $0.id == cardId }
            HapticFeedback.success.generate()
        } catch {
            self.errorMessage = error.localizedDescription
            self.showError = true
            HapticFeedback.error.generate()
        }
        
        isLoading = false
    }
    
    // MARK: - Set Default Card
    
    func setDefaultCard(cardId: UUID) async {
        isLoading = true
        errorMessage = nil
        
        do {
            try await supabaseService.setDefaultCard(cardId: cardId)
            
            // Update local state
            for index in paymentCards.indices {
                paymentCards[index].isDefault = (paymentCards[index].id == cardId)
            }
            
            HapticFeedback.success.generate()
        } catch {
            self.errorMessage = error.localizedDescription
            self.showError = true
            HapticFeedback.error.generate()
        }
        
        isLoading = false
    }
    
    // MARK: - Toggle Balance Visibility
    
    func toggleBalanceVisibility() {
        balanceHidden.toggle()
        HapticFeedback.light.generate()
    }
    
    // MARK: - Refresh All
    
    func refreshAll() async {
        async let walletTask: Void = fetchWallet()
        async let transactionsTask: Void = fetchTransactions()
        async let cardsTask: Void = fetchPaymentCards()
        
        _ = await (walletTask, transactionsTask, cardsTask)
    }
    
    // MARK: - Get Default Card
    
    var defaultCard: PaymentCard? {
        return paymentCards.first { $0.isDefault }
    }
    
    // MARK: - Get Recent Transactions
    
    func getRecentTransactions(count: Int = 5) -> [Transaction] {
        return Array(transactions.prefix(count))
    }
}
