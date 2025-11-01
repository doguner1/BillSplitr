//
//  AddMoneySheet.swift
//  BillSplitr
//
//  Created on 2025
//

import SwiftUI
import Combine

struct AddMoneySheet: View {
    @Environment(\.dismiss) var dismiss
    @ObservedObject var walletViewModel: WalletViewModel
    
    @State private var amount: String = ""
    @State private var selectedCardId: UUID?
    @State private var isProcessing = false
    @State private var showSuccess = false
    
    private let quickAmounts: [Decimal] = [50, 100, 250, 500, 1000]
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.appBackground.ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: K.Spacing.xl) {
                        // Amount Input
                        amountInputSection
                        
                        // Quick Amount Buttons
                        quickAmountsSection
                        
                        // Payment Method Selection
                        paymentMethodSection
                        
                        // Add Money Button
                        addMoneyButton
                    }
                    .padding()
                }
            }
            .navigationTitle("Bakiye Ekle")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("İptal") {
                        dismiss()
                    }
                }
            }
            .overlay {
                if showSuccess {
                    successOverlay
                }
            }
        }
    }
    
    // MARK: - Amount Input Section
    
    private var amountInputSection: some View {
        VStack(spacing: K.Spacing.md) {
            Text("Yüklenecek Tutar")
                .font(.subheadline)
                .foregroundColor(.appTextSecondary)
            
            HStack(spacing: 4) {
                Text("₺")
                    .font(.system(size: 32, weight: .bold))
                    .foregroundColor(.appTextPrimary)
                
                TextField("0", text: $amount)
                    .font(.system(size: 48, weight: .bold))
                    .foregroundColor(.appPrimary)
                    .keyboardType(.decimalPad)
                    .multilineTextAlignment(.center)
                    .onChange(of: amount) { _, newValue in
                        // Only allow numbers and one decimal point
                        let filtered = newValue.filter { $0.isNumber || $0 == "." }
                        if filtered.filter({ $0 == "." }).count > 1 {
                            amount = String(filtered.dropLast())
                        } else {
                            amount = filtered
                        }
                    }
            }
            
            if let amountValue = Decimal(string: amount), amountValue > 0 {
                let newBalance = (walletViewModel.wallet?.balance ?? 0) + amountValue
                let currency = walletViewModel.wallet?.currency ?? "TRY"
                
                Text("Yeni bakiye: \(newBalance.formatAsCurrency(code: currency))")
                    .font(.subheadline)
                    .foregroundColor(.appTextSecondary)
            }
        }
        .padding()
        .background(Color.appCardBackground)
        .cornerRadius(K.CornerRadius.large)
    }
    
    // MARK: - Quick Amounts Section
    
    private var quickAmountsSection: some View {
        VStack(alignment: .leading, spacing: K.Spacing.md) {
            Text("Hızlı Seçim")
                .font(.subheadline.bold())
                .foregroundColor(.appTextPrimary)
            
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 100))], spacing: 12) {
                ForEach(quickAmounts, id: \.self) { quickAmount in
                    Button {
                        amount = String(describing: quickAmount)
                        HapticFeedback.light.generate()
                    } label: {
                        Text("₺\(quickAmount.formatted())")
                            .font(.subheadline.bold())
                            .foregroundColor(amount == String(describing: quickAmount) ? .white : .appPrimary)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(amount == String(describing: quickAmount) ? Color.appPrimary : Color.appCardBackground)
                            .cornerRadius(K.CornerRadius.medium)
                    }
                }
            }
        }
    }
    
    // MARK: - Payment Method Section
    
    private var paymentMethodSection: some View {
        VStack(alignment: .leading, spacing: K.Spacing.md) {
            HStack {
                Text("Ödeme Yöntemi")
                    .font(.subheadline.bold())
                    .foregroundColor(.appTextPrimary)
                
                Spacer()
                
                Button {
                    // Open add card sheet
                } label: {
                    Text("+ Yeni Kart")
                        .font(.caption.bold())
                        .foregroundColor(.appPrimary)
                }
            }
            
            if walletViewModel.paymentCards.isEmpty {
                VStack(spacing: K.Spacing.md) {
                    Image(systemName: "creditcard")
                        .font(.system(size: 48))
                        .foregroundColor(.appTextSecondary)
                    
                    Text("Henüz kayıtlı kart yok")
                        .font(.subheadline)
                        .foregroundColor(.appTextSecondary)
                    
                    Text("Bakiye eklemek için önce bir kart ekleyin")
                        .font(.caption)
                        .foregroundColor(.appTextSecondary)
                        .multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.appCardBackground)
                .cornerRadius(K.CornerRadius.medium)
            } else {
                VStack(spacing: K.Spacing.sm) {
                    ForEach(walletViewModel.paymentCards) { card in
                        PaymentMethodRow(
                            card: card,
                            isSelected: selectedCardId == card.id,
                            action: {
                                selectedCardId = card.id
                                HapticFeedback.light.generate()
                            }
                        )
                    }
                }
            }
        }
    }
    
    // MARK: - Add Money Button
    
    private var addMoneyButton: some View {
        Button {
            addMoney()
        } label: {
            if isProcessing {
                HStack {
                    ProgressView()
                        .tint(.white)
                    Text("İşleniyor...")
                        .font(.headline)
                        .foregroundColor(.white)
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.appPrimary.opacity(0.7))
                .cornerRadius(K.CornerRadius.medium)
            } else {
                Text("Bakiye Ekle")
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(canAddMoney ? Color.appPrimary : Color.gray)
                    .cornerRadius(K.CornerRadius.medium)
            }
        }
        .disabled(!canAddMoney || isProcessing)
    }
    
    // MARK: - Success Overlay
    
    private var successOverlay: some View {
        ZStack {
            Color.black.opacity(0.4)
                .ignoresSafeArea()
            
            VStack(spacing: K.Spacing.xl) {
                // Checkmark Animation
                ZStack {
                    Circle()
                        .fill(Color.appSuccess)
                        .frame(width: 100, height: 100)
                    
                    Image(systemName: "checkmark")
                        .font(.system(size: 50, weight: .bold))
                        .foregroundColor(.white)
                }
                
                VStack(spacing: K.Spacing.sm) {
                    Text("Ödeme Başarılı!")
                        .font(.title2.bold())
                        .foregroundColor(.appTextPrimary)
                    
                    if let amountValue = Decimal(string: amount) {
                        Text("₺\(amountValue.formatted()) bakiyeniz yüklendi")
                            .font(.subheadline)
                            .foregroundColor(.appTextSecondary)
                    }
                }
            }
            .padding(K.Spacing.xl)
            .background(Color.appCardBackground)
            .cornerRadius(K.CornerRadius.extraLarge)
            .shadow(radius: 20)
            .padding()
        }
    }
    
    // MARK: - Helper Functions
    
    private var canAddMoney: Bool {
        guard let amountValue = Decimal(string: amount), amountValue > 0 else {
            return false
        }
        return selectedCardId != nil
    }
    
    private func addMoney() {
        guard let amountValue = Decimal(string: amount) else { return }
        
        isProcessing = true
        HapticFeedback.light.generate()
        
        Task {
            let success = await walletViewModel.addBalance(
                amount: amountValue,
                cardId: selectedCardId
            )
            
            isProcessing = false
            
            if success {
                // Show success animation
                withAnimation {
                    showSuccess = true
                }
                
                // Confetti effect
                HapticFeedback.success.generate()
                
                // Dismiss after 2 seconds
                DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                    dismiss()
                }
            }
        }
    }
}

// MARK: - Payment Method Row

struct PaymentMethodRow: View {
    let card: PaymentCard
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: K.Spacing.md) {
                // Card Icon
                ZStack {
                    RoundedRectangle(cornerRadius: K.CornerRadius.small)
                        .fill(Color(hex: card.cardColor))
                        .frame(width: 50, height: 35)
                    
                    if let cardType = card.cardType {
                        Image(systemName: cardType.logo)
                            .font(.caption)
                            .foregroundColor(.white)
                    }
                }
                
                // Card Info
                VStack(alignment: .leading, spacing: 4) {
                    Text(card.displayName)
                        .font(.subheadline.bold())
                        .foregroundColor(.appTextPrimary)
                    
                    Text(card.cardNumberMasked)
                        .font(.caption)
                        .foregroundColor(.appTextSecondary)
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
        }
    }
}
