//
//  QRPaymentSheet.swift
//  BillSplitr
//
//  Created on 2025
//

import SwiftUI
import Combine

struct QRPaymentSheet: View {
    @Environment(\.dismiss) var dismiss
    @StateObject private var viewModel = QRPaymentViewModel()
    let qrPayment: QRPayment
    
    @State private var showSuccess = false
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.appBackground.ignoresSafeArea()
                
                if showSuccess {
                    QRPaymentSuccessView(
                        amount: qrPayment.amount,
                        merchantName: qrPayment.merchantName
                    )
                } else {
                    paymentContent
                }
            }
            .navigationTitle("Ödeme Onayı")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("İptal") {
                        dismiss()
                    }
                }
            }
        }
    }
    
    // MARK: - Payment Content
    
    private var paymentContent: some View {
        ScrollView {
            VStack(spacing: K.Spacing.xl) {
                // Merchant Info
                merchantCard
                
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
    
    // MARK: - Merchant Card
    
    private var merchantCard: some View {
        VStack(spacing: K.Spacing.md) {
            // Merchant Icon
            ZStack {
                Circle()
                    .fill(Color.appPrimary.opacity(0.2))
                    .frame(width: 80, height: 80)
                
                Image(systemName: "building.2.fill")
                    .font(.system(size: 36))
                    .foregroundColor(.appPrimary)
            }
            
            // Merchant Name
            Text(qrPayment.merchantName)
                .font(.title2.bold())
                .foregroundColor(.appTextPrimary)
            
            if let merchantId = qrPayment.merchantId {
                Text("ID: \(merchantId)")
                    .font(.caption)
                    .foregroundColor(.appTextSecondary)
            }
            
            // Description
            if let description = qrPayment.description {
                Text(description)
                    .font(.subheadline)
                    .foregroundColor(.appTextSecondary)
                    .multilineTextAlignment(.center)
            }
            
            // Status Badge
            if qrPayment.isExpired {
                HStack {
                    Image(systemName: "exclamationmark.triangle.fill")
                    Text("QR Kodun Süresi Doldu")
                }
                .font(.caption.bold())
                .foregroundColor(.appError)
                .padding(.horizontal, K.Spacing.md)
                .padding(.vertical, K.Spacing.sm)
                .background(Color.appError.opacity(0.1))
                .cornerRadius(K.CornerRadius.medium)
            }
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color.appCardBackground)
        .cornerRadius(K.CornerRadius.large)
    }
    
    // MARK: - Amount Card
    
    private var amountCard: some View {
        VStack(spacing: K.Spacing.sm) {
            Text("Ödenecek Tutar")
                .font(.subheadline)
                .foregroundColor(.appTextSecondary)
            
            Text(qrPayment.formattedAmount)
                .font(.system(size: 48, weight: .bold))
                .foregroundColor(.appPrimary)
            
            // Wallet Balance
            if let wallet = viewModel.wallet {
                HStack(spacing: K.Spacing.xs) {
                    Text("Cüzdan Bakiyesi:")
                        .font(.caption)
                        .foregroundColor(.appTextSecondary)
                    
                    Text(wallet.formattedBalance)
                        .font(.caption.bold())
                        .foregroundColor(wallet.balance >= qrPayment.amount ? .appSuccess : .appError)
                }
                
                if wallet.balance < qrPayment.amount {
                    HStack {
                        Image(systemName: "exclamationmark.circle.fill")
                        Text("Yetersiz bakiye")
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
                isEnabled: (viewModel.wallet?.balance ?? 0) >= qrPayment.amount,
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
                Text("₺\(qrPayment.amount.formatted()) Öde")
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
        guard !qrPayment.isExpired else { return false }
        
        switch viewModel.selectedPaymentMethod {
        case .wallet:
            return (viewModel.wallet?.balance ?? 0) >= qrPayment.amount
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
            let success = await viewModel.processQRPayment(
                qrPayment: qrPayment,
                paymentMethod: viewModel.selectedPaymentMethod
            )
            
            if success {
                withAnimation {
                    showSuccess = true
                }
                
                HapticFeedback.success.generate()
                
                // Auto dismiss after 3 seconds
                DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
                    dismiss()
                }
            }
        }
    }
}

// MARK: - Payment Method Option

struct PaymentMethodOption: View {
    let icon: String
    let title: String
    let subtitle: String
    let isSelected: Bool
    let isEnabled: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: K.Spacing.md) {
                // Icon
                Image(systemName: icon)
                    .font(.title2)
                    .foregroundColor(isEnabled ? .appPrimary : .gray)
                    .frame(width: 40)
                
                // Title & Subtitle
                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.subheadline.bold())
                        .foregroundColor(isEnabled ? .appTextPrimary : .gray)
                    
                    Text(subtitle)
                        .font(.caption)
                        .foregroundColor(isEnabled ? .appTextSecondary : .gray)
                }
                
                Spacer()
                
                // Selection Indicator
                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                    .font(.title3)
                    .foregroundColor(isSelected ? .appPrimary : .gray)
            }
            .padding()
            .background(isSelected ? Color.appPrimary.opacity(0.1) : Color.appCardBackground)
            .cornerRadius(K.CornerRadius.medium)
            .overlay(
                RoundedRectangle(cornerRadius: K.CornerRadius.medium)
                    .stroke(isSelected ? Color.appPrimary : Color.clear, lineWidth: 2)
            )
            .opacity(isEnabled ? 1.0 : 0.5)
        }
        .disabled(!isEnabled)
    }
}

// MARK: - QRPaymentViewModel

@MainActor
final class QRPaymentViewModel: ObservableObject {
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
    
    init() {
        Task {
            await loadData()
        }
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
    
    func processQRPayment(qrPayment: QRPayment, paymentMethod: PaymentMethod?) async -> Bool {
        guard let method = paymentMethod else { return false }
        
        isProcessing = true
        
        do {
            let success = try await supabaseService.processQRPayment(
                qrCode: qrPayment.qrCode,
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
