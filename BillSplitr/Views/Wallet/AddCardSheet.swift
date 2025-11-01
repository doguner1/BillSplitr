//
//  AddCardSheet.swift
//  BillSplitr
//
//  Created on 2025
//

import SwiftUI
import Combine

struct AddCardSheet: View {
    @Environment(\.dismiss) var dismiss
    @StateObject private var viewModel = AddCardViewModel()
    
    @State private var currentStep = 1
    @State private var cardNumber = ""
    @State private var cardHolderName = ""
    @State private var expiryMonth = 1
    @State private var expiryYear = 2025
    @State private var cvv = ""
    @State private var nickname = ""
    @State private var selectedColor = "#5B7FFF"
    @State private var setAsDefault = false
    
    private let availableColors = [
        "#5B7FFF", "#7C3AED", "#10B981", "#F59E0B",
        "#EF4444", "#EC4899", "#8B5CF6", "#06B6D4"
    ]
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Progress Indicator
                progressIndicator
                
                // Content
                ScrollView {
                    VStack(spacing: K.Spacing.xl) {
                        switch currentStep {
                        case 1:
                            step1CardInfo
                        case 2:
                            step2CardDetails
                        case 3:
                            step3Preview
                        default:
                            EmptyView()
                        }
                    }
                    .padding()
                }
                
                // Navigation Buttons
                navigationButtons
            }
            .navigationTitle("Kart Ekle")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("İptal") {
                        dismiss()
                    }
                }
            }
            .alert("Hata", isPresented: $viewModel.showError) {
                Button("Tamam") { }
            } message: {
                Text(viewModel.errorMessage)
            }
        }
    }
    
    // MARK: - Progress Indicator
    
    private var progressIndicator: some View {
        HStack(spacing: K.Spacing.md) {
            ForEach(1...3, id: \.self) { step in
                Circle()
                    .fill(currentStep >= step ? Color.appPrimary : Color.gray.opacity(0.3))
                    .frame(width: 10, height: 10)
            }
        }
        .padding()
        .background(Color.appCardBackground)
    }
    
    // MARK: - Step 1: Card Info
    
    private var step1CardInfo: some View {
        VStack(spacing: K.Spacing.lg) {
            Text("Kart Bilgileri")
                .font(.title2.bold())
                .foregroundColor(.appTextPrimary)
            
            // Card Number
            VStack(alignment: .leading, spacing: K.Spacing.sm) {
                Text("Kart Numarası")
                    .font(.subheadline.bold())
                    .foregroundColor(.appTextPrimary)
                
                TextField("1234 5678 9012 3456", text: $cardNumber)
                    .keyboardType(.numberPad)
                    .onChange(of: cardNumber) { _, newValue in
                        cardNumber = formatCardNumber(newValue)
                    }
                    .padding()
                    .background(Color.appCardBackground)
                    .cornerRadius(K.CornerRadius.medium)
                    .overlay(
                        RoundedRectangle(cornerRadius: K.CornerRadius.medium)
                            .stroke(isValidCardNumber ? Color.appSuccess : Color.gray.opacity(0.3), lineWidth: 1)
                    )
                
                if !cardNumber.isEmpty {
                    HStack {
                        Image(systemName: isValidCardNumber ? "checkmark.circle.fill" : "xmark.circle.fill")
                            .foregroundColor(isValidCardNumber ? .appSuccess : .appError)
                        
                        Text(isValidCardNumber ? "Geçerli kart numarası" : "16 haneli kart numarası girin")
                            .font(.caption)
                            .foregroundColor(isValidCardNumber ? .appSuccess : .appError)
                    }
                }
            }
            
            // Card Holder Name
            VStack(alignment: .leading, spacing: K.Spacing.sm) {
                Text("Kart Sahibi")
                    .font(.subheadline.bold())
                    .foregroundColor(.appTextPrimary)
                
                TextField("AHMET YILMAZ", text: $cardHolderName)
                    .textInputAutocapitalization(.characters)
                    .onChange(of: cardHolderName) { _, newValue in
                        cardHolderName = newValue.uppercased().filter { $0.isLetter || $0.isWhitespace }
                    }
                    .padding()
                    .background(Color.appCardBackground)
                    .cornerRadius(K.CornerRadius.medium)
            }
            
            // Expiry Date
            VStack(alignment: .leading, spacing: K.Spacing.sm) {
                Text("Son Kullanma Tarihi")
                    .font(.subheadline.bold())
                    .foregroundColor(.appTextPrimary)
                
                HStack(spacing: K.Spacing.md) {
                    Picker("Ay", selection: $expiryMonth) {
                        ForEach(1...12, id: \.self) { month in
                            Text(String(format: "%02d", month)).tag(month)
                        }
                    }
                    .pickerStyle(.wheel)
                    .frame(maxWidth: .infinity)
                    .background(Color.appCardBackground)
                    .cornerRadius(K.CornerRadius.medium)
                    
                    Picker("Yıl", selection: $expiryYear) {
                        ForEach(2025...2035, id: \.self) { year in
                            Text(String(year)).tag(year)
                        }
                    }
                    .pickerStyle(.wheel)
                    .frame(maxWidth: .infinity)
                    .background(Color.appCardBackground)
                    .cornerRadius(K.CornerRadius.medium)
                }
                .frame(height: 120)
            }
            
            // CVV
            VStack(alignment: .leading, spacing: K.Spacing.sm) {
                HStack {
                    Text("CVV")
                        .font(.subheadline.bold())
                        .foregroundColor(.appTextPrimary)
                    
                    Spacer()
                    
                    Button {
                        // Show CVV info
                    } label: {
                        Image(systemName: "info.circle")
                            .foregroundColor(.appPrimary)
                    }
                }
                
                SecureField("123", text: $cvv)
                    .keyboardType(.numberPad)
                    .onChange(of: cvv) { _, newValue in
                        cvv = String(newValue.filter { $0.isNumber }.prefix(4))
                    }
                    .padding()
                    .background(Color.appCardBackground)
                    .cornerRadius(K.CornerRadius.medium)
            }
        }
    }
    
    // MARK: - Step 2: Card Details
    
    private var step2CardDetails: some View {
        VStack(spacing: K.Spacing.lg) {
            Text("Kart Detayları")
                .font(.title2.bold())
                .foregroundColor(.appTextPrimary)
            
            // Nickname
            VStack(alignment: .leading, spacing: K.Spacing.sm) {
                Text("Kart İsmi (Opsiyonel)")
                    .font(.subheadline.bold())
                    .foregroundColor(.appTextPrimary)
                
                TextField("İş Kartım, Biriktirme...", text: $nickname)
                    .padding()
                    .background(Color.appCardBackground)
                    .cornerRadius(K.CornerRadius.medium)
            }
            
            // Color Picker
            VStack(alignment: .leading, spacing: K.Spacing.sm) {
                Text("Kart Rengi")
                    .font(.subheadline.bold())
                    .foregroundColor(.appTextPrimary)
                
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 60))], spacing: 12) {
                    ForEach(availableColors, id: \.self) { color in
                        Circle()
                            .fill(Color(hex: color))
                            .frame(width: 50, height: 50)
                            .overlay(
                                Circle()
                                    .stroke(Color.white, lineWidth: selectedColor == color ? 3 : 0)
                            )
                            .overlay(
                                Circle()
                                    .stroke(Color.appPrimary, lineWidth: selectedColor == color ? 2 : 0)
                                    .scaleEffect(selectedColor == color ? 1.2 : 1.0)
                            )
                            .onTapGesture {
                                selectedColor = color
                                HapticFeedback.light.generate()
                            }
                    }
                }
                .padding(.vertical, 8)
            }
            
            // Set as Default
            Toggle(isOn: $setAsDefault) {
                Text("Varsayılan kart olarak ayarla")
                    .font(.subheadline)
                    .foregroundColor(.appTextPrimary)
            }
            .tint(.appPrimary)
            .padding()
            .background(Color.appCardBackground)
            .cornerRadius(K.CornerRadius.medium)
            
            // Preview Card
            PaymentCardView(card: previewCard)
                .frame(height: 180)
        }
    }
    
    // MARK: - Step 3: Preview
    
    private var step3Preview: some View {
        VStack(spacing: K.Spacing.xl) {
            Text("Önizleme")
                .font(.title2.bold())
                .foregroundColor(.appTextPrimary)
            
            // Card Preview
            PaymentCardView(card: previewCard)
                .frame(height: 200)
            
            // Card Details
            VStack(alignment: .leading, spacing: K.Spacing.md) {
                DetailRow(title: "Kart Numarası", value: maskedCardNumber)
                DetailRow(title: "Kart Sahibi", value: cardHolderName)
                DetailRow(title: "Son Kullanma", value: String(format: "%02d/%02d", expiryMonth, expiryYear % 100))
                if !nickname.isEmpty {
                    DetailRow(title: "Kart İsmi", value: nickname)
                }
                DetailRow(title: "Varsayılan", value: setAsDefault ? "Evet" : "Hayır")
            }
            .padding()
            .background(Color.appCardBackground)
            .cornerRadius(K.CornerRadius.large)
            
            if viewModel.isLoading {
                ProgressView()
                    .padding()
            }
        }
    }
    
    // MARK: - Navigation Buttons
    
    private var navigationButtons: some View {
        HStack(spacing: K.Spacing.md) {
            if currentStep > 1 {
                Button {
                    withAnimation {
                        currentStep -= 1
                    }
                } label: {
                    Text("Geri")
                        .font(.subheadline.bold())
                        .foregroundColor(.appPrimary)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.appCardBackground)
                        .cornerRadius(K.CornerRadius.medium)
                }
            }
            
            Button {
                handleNextButton()
            } label: {
                Text(currentStep == 3 ? "Kartı Kaydet" : "İleri")
                    .font(.subheadline.bold())
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(canProceed ? Color.appPrimary : Color.gray)
                    .cornerRadius(K.CornerRadius.medium)
            }
            .disabled(!canProceed || viewModel.isLoading)
        }
        .padding()
        .background(Color.appCardBackground)
    }
    
    // MARK: - Helper Functions
    
    private func handleNextButton() {
        HapticFeedback.light.generate()
        
        if currentStep < 3 {
            withAnimation {
                currentStep += 1
            }
        } else {
            // Save card
            Task {
                let success = await viewModel.addCard(
                    cardHolderName: cardHolderName,
                    cardNumber: cardNumber,
                    expiryMonth: expiryMonth,
                    expiryYear: expiryYear,
                    isDefault: setAsDefault,
                    cardColor: selectedColor,
                    nickname: nickname.isEmpty ? nil : nickname
                )
                
                if success {
                    HapticFeedback.success.generate()
                    dismiss()
                }
            }
        }
    }
    
    private func formatCardNumber(_ number: String) -> String {
        let digits = number.filter { $0.isNumber }
        let limited = String(digits.prefix(16))
        
        var formatted = ""
        for (index, char) in limited.enumerated() {
            if index > 0 && index % 4 == 0 {
                formatted += " "
            }
            formatted.append(char)
        }
        return formatted
    }
    
    private var isValidCardNumber: Bool {
        let digits = cardNumber.filter { $0.isNumber }
        return digits.count == 16
    }
    
    private var canProceed: Bool {
        switch currentStep {
        case 1:
            return isValidCardNumber && !cardHolderName.isEmpty && cvv.count >= 3
        case 2:
            return true
        case 3:
            return true
        default:
            return false
        }
    }
    
    private var maskedCardNumber: String {
        let digits = cardNumber.filter { $0.isNumber }
        guard digits.count == 16 else { return cardNumber }
        let last4 = String(digits.suffix(4))
        return "**** **** **** \(last4)"
    }
    
    private var previewCard: PaymentCard {
        PaymentCard(
            id: UUID(),
            userId: UUID(),
            cardHolderName: cardHolderName.isEmpty ? "KART SAHİBİ" : cardHolderName,
            cardNumberMasked: maskedCardNumber,
            cardType: detectCardType(),
            expiryMonth: expiryMonth,
            expiryYear: expiryYear,
            isDefault: setAsDefault,
            cardColor: selectedColor,
            nickname: nickname.isEmpty ? nil : nickname,
            createdAt: Date(),
            updatedAt: Date()
        )
    }
    
    private func detectCardType() -> CardType? {
        let digits = cardNumber.filter { $0.isNumber }
        guard !digits.isEmpty else { return nil }
        
        let firstDigit = String(digits.prefix(1))
        let firstTwo = String(digits.prefix(2))
        
        if firstDigit == "4" {
            return .visa
        } else if ["51", "52", "53", "54", "55"].contains(firstTwo) {
            return .mastercard
        } else if ["34", "37"].contains(firstTwo) {
            return .amex
        }
        
        return nil
    }
}

// MARK: - Detail Row

struct DetailRow: View {
    let title: String
    let value: String
    
    var body: some View {
        HStack {
            Text(title)
                .font(.subheadline)
                .foregroundColor(.appTextSecondary)
            
            Spacer()
            
            Text(value)
                .font(.subheadline.bold())
                .foregroundColor(.appTextPrimary)
        }
    }
}

// MARK: - AddCardViewModel

@MainActor
final class AddCardViewModel: ObservableObject {
    @Published var isLoading = false
    @Published var showError = false
    @Published var errorMessage = ""
    
    private let supabaseService = SupabaseService.shared
    
    func addCard(
        cardHolderName: String,
        cardNumber: String,
        expiryMonth: Int,
        expiryYear: Int,
        isDefault: Bool,
        cardColor: String,
        nickname: String?
    ) async -> Bool {
        isLoading = true
        
        do {
            // Mask card number
            let digits = cardNumber.filter { $0.isNumber }
            let last4 = String(digits.suffix(4))
            let maskedNumber = "**** **** **** \(last4)"
            
            // Detect card type
            let cardType = detectCardType(from: cardNumber)
            
            try await supabaseService.addPaymentCard(
                cardHolderName: cardHolderName,
                cardNumberMasked: maskedNumber,
                cardType: cardType,
                expiryMonth: expiryMonth,
                expiryYear: expiryYear,
                isDefault: isDefault,
                cardColor: cardColor,
                nickname: nickname
            )
            
            isLoading = false
            return true
        } catch {
            errorMessage = error.localizedDescription
            showError = true
            isLoading = false
            return false
        }
    }
    
    private func detectCardType(from cardNumber: String) -> String? {
        let digits = cardNumber.filter { $0.isNumber }
        guard !digits.isEmpty else { return nil }
        
        let firstDigit = String(digits.prefix(1))
        let firstTwo = String(digits.prefix(2))
        
        if firstDigit == "4" {
            return "visa"
        } else if ["51", "52", "53", "54", "55"].contains(firstTwo) {
            return "mastercard"
        } else if ["34", "37"].contains(firstTwo) {
            return "amex"
        }
        
        return nil
    }
}
