//
//  PayGroupShareSheet.swift
//  BillSplitr
//
//  Created on 2025
//

import SwiftUI
import Combine

struct PayGroupShareSheet: View {
    @Environment(\.dismiss) var dismiss
    @StateObject private var viewModel = PayGroupShareViewModel()
    
    let expense: Expense
    let share: GroupExpenseShare
    
    @State private var showSuccess = false
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.appBackground.ignoresSafeArea()
                
                if showSuccess {
                    PaymentSuccessView(
                        amount: share.shareAmount,
                        title: "Payınız Ödendi!",
                        subtitle: expense.description
                    )
                } else {
                    paymentContent
                }
            }
            .navigationTitle("Payı Öde")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("İptal") {
                        dismiss()
                    }
                }
            }
            .task {
                await viewModel.loadData()
            }
        }
    }
    
    // MARK: - Payment Content
    
    private var paymentContent: some View {
        ScrollView {
            VStack(spacing: K.Spacing.xl) {
                // Expense Info
                expenseInfoCard
                
                // Share Amount
                shareAmountCard
                
                // Payment Method
                paymentMethodSection
                
                // Pay Button
                payButton
            }
            .padding()
        }
    }
    
    // MARK: - Expense Info Card
    
    private var expenseInfoCard: some View {
        VStack(spacing: K.Spacing.md) {
            // Category Icon
            ZStack {
                Circle()
                    .fill(Color.appPrimary.opacity(0.2))
                    .frame(width: 60, height: 60)
                
                Text(expense.categoryIcon)
                    .font(.system(size: 30))
            }
            
            // Description
            Text(expense.description)
                .font(.headline)
                .foregroundColor(.appTextPrimary)
            
            // Total Amount
            Text("Toplam: \(expense.amount.formatAsCurrency(code: expense.currency))")
                .font(.subheadline)
                .foregroundColor(.appTextSecondary)
            
            // Date
            Text(expense.expenseDate.formatted(date: .abbreviated, time: .omitted))
                .font(.caption)
                .foregroundColor(.appTextSecondary)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color.appCardBackground)
        .cornerRadius(K.CornerRadius.large)
    }
    
    // MARK: - Share Amount Card
    
    private var shareAmountCard: some View {
        VStack(spacing: K.Spacing.sm) {
            Text("Sizin Payınız")
                .font(.subheadline)
                .foregroundColor(.appTextSecondary)
            
            Text(share.formattedAmount)
                .font(.system(size: 42, weight: .bold))
                .foregroundColor(.appPrimary)
            
            // Wallet Balance Check
            if let wallet = viewModel.wallet {
                HStack(spacing: K.Spacing.xs) {
                    Text("Cüzdan Bakiyesi:")
                        .font(.caption)
                        .foregroundColor(.appTextSecondary)
                    
                    Text(wallet.formattedBalance)
                        .font(.caption.bold())
                        .foregroundColor(wallet.balance >= share.shareAmount ? .appSuccess : .appError)
                }
                
                if wallet.balance < share.shareAmount {
                    HStack {
                        Image(systemName: "exclamationmark.triangle.fill")
                        Text("Yetersiz bakiye - Kart ile ödeme yapabilirsiniz")
                    }
                    .font(.caption)
                    .foregroundColor(.appError)
                    .padding(.horizontal, K.Spacing.md)
                    .padding(.vertical, K.Spacing.sm)
                    .background(Color.appError.opacity(0.1))
                    .cornerRadius(K.CornerRadius.medium)
                }
            }
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color.appCardBackground)
        .cornerRadius(K.CornerRadius.large)
    }
    
    // MARK: - Payment Method Section
    
    private var paymentMethodSection: some View {
        VStack(alignment: .leading, spacing: K.Spacing.md) {
            Text("Ödeme Yöntemi")
                .font(.headline)
                .foregroundColor(.appTextPrimary)
            
            // Wallet Balance Option
            PaymentMethodOption(
                icon: "wallet.pass.fill",
                title: "Cüzdan Bakiyesi",
                subtitle: viewModel.wallet?.formattedBalance ?? "₺0,00",
                isSelected: viewModel.selectedPaymentMethod == .wallet,
                isEnabled: (viewModel.wallet?.balance ?? 0) >= share.shareAmount,
                action: {
                    viewModel.selectedPaymentMethod = .wallet
                }
            )
            
            // Card Option
            if let defaultCard = viewModel.defaultCard {
                PaymentMethodOption(
                    icon: "creditcard.fill",
                    title: defaultCard.displayName,
                    subtitle: defaultCard.cardNumberMasked,
                    isSelected: viewModel.selectedPaymentMethod == .card,
                    isEnabled: true,
                    action: {
                        viewModel.selectedPaymentMethod = .card
                    }
                )
            }
        }
    }
    
    // MARK: - Pay Button
    
    private var payButton: some View {
        Button {
            processPayment()
        } label: {
            if viewModel.isProcessing {
                HStack {
                    ProgressView()
                        .tint(.white)
                    Text("İşleniyor...")
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.appPrimary.opacity(0.7))
                .cornerRadius(K.CornerRadius.medium)
            } else {
                Text("\(share.formattedAmount) Öde")
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(canPay ? Color.appPrimary : Color.gray)
                    .cornerRadius(K.CornerRadius.medium)
            }
        }
        .disabled(!canPay || viewModel.isProcessing)
    }
    
    // MARK: - Helper Properties
    
    private var canPay: Bool {
        guard viewModel.selectedPaymentMethod != nil else { return false }
        
        switch viewModel.selectedPaymentMethod {
        case .wallet:
            return (viewModel.wallet?.balance ?? 0) >= share.shareAmount
        case .card:
            return viewModel.defaultCard != nil
        case .none:
            return false
        }
    }
    
    // MARK: - Helper Functions
    
    private func processPayment() {
        HapticFeedback.light.generate()
        
        Task {
            let success = await viewModel.payGroupShare(
                shareId: share.id,
                paymentMethod: viewModel.selectedPaymentMethod
            )
            
            if success {
                withAnimation {
                    showSuccess = true
                }
                
                HapticFeedback.success.generate()
                
                // Auto dismiss after 2 seconds
                DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                    dismiss()
                }
            }
        }
    }
}

// MARK: - Payment Success View

struct PaymentSuccessView: View {
    let amount: Decimal
    let title: String
    let subtitle: String
    
    @State private var showCheckmark = false
    
    var body: some View {
        VStack(spacing: K.Spacing.xl) {
            Spacer()
            
            // Success Animation
            ZStack {
                Circle()
                    .fill(Color.appSuccess.opacity(0.2))
                    .frame(width: 120, height: 120)
                    .scaleEffect(showCheckmark ? 1.0 : 0.5)
                
                Image(systemName: "checkmark")
                    .font(.system(size: 60, weight: .bold))
                    .foregroundColor(.appSuccess)
                    .scaleEffect(showCheckmark ? 1.0 : 0.5)
                    .opacity(showCheckmark ? 1.0 : 0.0)
            }
            
            // Success Message
            VStack(spacing: K.Spacing.md) {
                Text(title)
                    .font(.title.bold())
                    .foregroundColor(.appTextPrimary)
                
                Text(amount.formatAsCurrency(code: "TRY"))
                    .font(.title2)
                    .foregroundColor(.appSuccess)
                
                Text(subtitle)
                    .font(.subheadline)
                    .foregroundColor(.appTextSecondary)
                    .multilineTextAlignment(.center)
            }
            
            Spacer()
        }
        .padding()
        .onAppear {
            withAnimation(.spring(response: 0.6, dampingFraction: 0.7)) {
                showCheckmark = true
            }
        }
    }
}

// MARK: - PayGroupShareViewModel

@MainActor
final class PayGroupShareViewModel: ObservableObject {
    @Published var wallet: Wallet?
    @Published var defaultCard: PaymentCard?
    @Published var selectedPaymentMethod: PaymentMethod?
    @Published var isProcessing = false
    @Published var showError = false
    @Published var errorMessage = ""
    
    private let supabaseService = SupabaseService.shared
    
    enum PaymentMethod {
        case wallet, card
    }
    
    func loadData() async {
        do {
            wallet = try await supabaseService.fetchWallet()
            let cards = try await supabaseService.fetchPaymentCards()
            defaultCard = cards.first { $0.isDefault }
            
            // Auto-select payment method
            if let wallet = wallet, wallet.balance >= 0 {
                selectedPaymentMethod = .wallet
            } else if defaultCard != nil {
                selectedPaymentMethod = .card
            }
        } catch {
            print("Error loading data: \(error)")
        }
    }
    
    func payGroupShare(shareId: UUID, paymentMethod: PaymentMethod?) async -> Bool {
        guard let method = paymentMethod else { return false }
        
        isProcessing = true
        
        do {
            let success = try await supabaseService.payGroupShare(
                shareId: shareId,
                paymentMethod: method == .wallet ? "wallet_balance" : "card",
                cardId: method == .card ? defaultCard?.id : nil
            )
            
            isProcessing = false
            return success
        } catch {
            errorMessage = error.localizedDescription
            showError = true
            isProcessing = false
            return false
        }
    }
}
