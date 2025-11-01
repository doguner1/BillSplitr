//
//  PayDebtSheet.swift
//  BillSplitr
//
//  Created on 2025
//

import SwiftUI
import Combine

struct PayDebtSheet: View {
    @Environment(\.dismiss) var dismiss
    @StateObject private var viewModel = PayDebtViewModel()
    
    let group: Group
    let debtAmount: Decimal
    let creditorName: String
    
    @State private var showSuccess = false
    
    init(group: Group, debtAmount: Decimal, creditorName: String) {
        self.group = group
        self.debtAmount = debtAmount
        self.creditorName = creditorName
        print("🔵 PayDebtSheet init - Amount: \(debtAmount), Creditor: \(creditorName)")
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.appBackground.ignoresSafeArea()
                
                if showSuccess {
                    successView
                } else {
                    paymentContent
                }
            }
            .navigationTitle("Pay Debt")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
            .task {
                await viewModel.loadWallet()
            }
        }
    }
    
    // MARK: - Payment Content
    
    private var paymentContent: some View {
        ScrollView {
            VStack(spacing: K.Spacing.xl) {
                // Header
                headerSection
                
                // Amount Card
                amountCard
                
                // Payment Method
                paymentMethodSection
                
                // Pay Button
                payButton
            }
            .padding()
        }
    }
    
    // MARK: - Header Section
    
    private var headerSection: some View {
        VStack(spacing: K.Spacing.md) {
            ZStack {
                Circle()
                    .fill(Color.appError.opacity(0.2))
                    .frame(width: 80, height: 80)
                
                Image(systemName: "arrow.up.circle.fill")
                    .font(.system(size: 36))
                    .foregroundColor(.appError)
            }
            
            Text("Pay Your Debt")
                .font(.title2.bold())
                .foregroundColor(.appTextPrimary)
            
            Text("to \(creditorName)")
                .font(.subheadline)
                .foregroundColor(.appTextSecondary)
        }
    }
    
    // MARK: - Amount Card
    
    private var amountCard: some View {
        VStack(spacing: K.Spacing.sm) {
            Text("Amount to Pay")
                .font(.caption)
                .foregroundColor(.appTextSecondary)
            
            Text(debtAmount.formatAsCurrency(code: "TRY"))
                .font(.system(size: 42, weight: .bold))
                .foregroundColor(.appError)
            
            // Wallet Balance Check
            if let wallet = viewModel.wallet {
                HStack(spacing: K.Spacing.xs) {
                    Text("Wallet Balance:")
                        .font(.caption)
                        .foregroundColor(.appTextSecondary)
                    
                    Text(wallet.formattedBalance)
                        .font(.caption.bold())
                        .foregroundColor(wallet.balance >= debtAmount ? .appSuccess : .appError)
                }
                
                if wallet.balance < debtAmount {
                    HStack {
                        Image(systemName: "exclamationmark.triangle.fill")
                        Text("Insufficient balance - Please add money to your wallet")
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
            Text("Payment Method")
                .font(.headline)
                .foregroundColor(.appTextPrimary)
            
            // Wallet Balance Option
            HStack {
                Image(systemName: "wallet.pass.fill")
                    .font(.title3)
                    .foregroundColor(.appPrimary)
                
                VStack(alignment: .leading, spacing: 4) {
                    Text("Wallet Balance")
                        .font(.subheadline.bold())
                        .foregroundColor(.appTextPrimary)
                    
                    Text(viewModel.wallet?.formattedBalance ?? "₺0,00")
                        .font(.caption)
                        .foregroundColor(.appTextSecondary)
                }
                
                Spacer()
                
                Image(systemName: "checkmark.circle.fill")
                    .foregroundColor(.appSuccess)
            }
            .padding()
            .background(Color.appPrimary.opacity(0.1))
            .cornerRadius(K.CornerRadius.medium)
        }
    }
    
    // MARK: - Pay Button
    
    private var payButton: some View {
        Button {
            payDebt()
        } label: {
            if viewModel.isProcessing {
                ProgressView()
                    .tint(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.appPrimary.opacity(0.7))
                    .cornerRadius(K.CornerRadius.medium)
            } else {
                Text("Pay \(debtAmount.formatAsCurrency(code: "TRY"))")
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
    
    // MARK: - Success View
    
    private var successView: some View {
        VStack(spacing: K.Spacing.xl) {
            Spacer()
            
            ZStack {
                Circle()
                    .fill(Color.appSuccess.opacity(0.2))
                    .frame(width: 120, height: 120)
                
                Image(systemName: "checkmark")
                    .font(.system(size: 60, weight: .bold))
                    .foregroundColor(.appSuccess)
            }
            
            VStack(spacing: K.Spacing.md) {
                Text("Payment Successful!")
                    .font(.title.bold())
                    .foregroundColor(.appTextPrimary)
                
                Text(debtAmount.formatAsCurrency(code: "TRY"))
                    .font(.title2)
                    .foregroundColor(.appSuccess)
                
                Text("Paid to \(creditorName)")
                    .font(.subheadline)
                    .foregroundColor(.appTextSecondary)
            }
            
            Spacer()
        }
        .padding()
        .onAppear {
            DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                dismiss()
            }
        }
    }
    
    // MARK: - Helper Properties
    
    private var canPay: Bool {
        guard let wallet = viewModel.wallet else { return false }
        return wallet.balance >= debtAmount
    }
    
    // MARK: - Helper Functions
    
    private func payDebt() {
        HapticFeedback.light.generate()
        
        Task {
            let success = await viewModel.payDebt(
                groupId: group.id,
                amount: Double(truncating: debtAmount as NSDecimalNumber)
            )
            
            if success {
                withAnimation {
                    showSuccess = true
                }
                HapticFeedback.success.generate()
            }
        }
    }
}

// MARK: - PayDebtViewModel

@MainActor
final class PayDebtViewModel: ObservableObject {
    @Published var wallet: Wallet?
    @Published var isProcessing = false
    @Published var showError = false
    @Published var errorMessage = ""
    
    private let supabaseService = SupabaseService.shared
    
    func loadWallet() async {
        print("🔵 Loading wallet...")
        do {
            wallet = try await supabaseService.fetchWallet()
            print("✅ Wallet loaded: \(wallet?.formattedBalance ?? "nil")")
        } catch {
            print("❌ Error loading wallet: \(error)")
            print("❌ Error details: \(error.localizedDescription)")
        }
    }
    
    func payDebt(groupId: UUID, amount: Double) async -> Bool {
        isProcessing = true
        
        do {
            // Deduct from wallet
            let success = try await supabaseService.settleGroupDebt(
                groupId: groupId,
                amount: amount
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
