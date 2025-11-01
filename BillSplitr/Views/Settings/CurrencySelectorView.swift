//
//  CurrencySelectorView.swift
//  BillSplitr
//
//  Created on 2025
//

import SwiftUI
import Combine

struct CurrencySelectorView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var authViewModel: AuthViewModel
    @State private var searchText = ""
    @State private var selectedCurrency: String
    @State private var isSaving = false
    
    init(currentCurrency: String) {
        _selectedCurrency = State(initialValue: currentCurrency)
    }
    
    private let popularCurrencies = ["USD", "EUR", "GBP", "JPY", "CNY", "TRY", "INR", "AUD"]
    
    private var allCurrencies: [CurrencyInfo] {
        CurrencyInfo.allCurrencies
    }
    
    private var filteredCurrencies: [CurrencyInfo] {
        if searchText.isEmpty {
            return allCurrencies
        }
        return allCurrencies.filter {
            $0.code.localizedCaseInsensitiveContains(searchText) ||
            $0.name.localizedCaseInsensitiveContains(searchText)
        }
    }
    
    var body: some View {
        NavigationStack {
            List {
                if searchText.isEmpty {
                    Section("Popular Currencies") {
                        ForEach(allCurrencies.filter { popularCurrencies.contains($0.code) }, id: \.code) { currency in
                            CurrencyRow(
                                currency: currency,
                                isSelected: selectedCurrency == currency.code
                            ) {
                                selectedCurrency = currency.code
                            }
                        }
                    }
                }
                
                Section(searchText.isEmpty ? "All Currencies" : "Search Results") {
                    ForEach(filteredCurrencies, id: \.code) { currency in
                        CurrencyRow(
                            currency: currency,
                            isSelected: selectedCurrency == currency.code
                        ) {
                            selectedCurrency = currency.code
                        }
                    }
                }
            }
            .searchable(text: $searchText, prompt: "Search currencies")
            .navigationTitle("Default Currency")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        saveCurrency()
                    }
                    .bold()
                    .disabled(isSaving || selectedCurrency == authViewModel.currentUser?.preferredCurrency)
                }
            }
        }
    }
    
    private func saveCurrency() {
        isSaving = true
        Task {
            await authViewModel.updateProfile(
                fullName: authViewModel.currentUser?.fullName ?? "",
                phoneNumber: authViewModel.currentUser?.phoneNumber ?? "",
                preferredCurrency: selectedCurrency
            )
            isSaving = false
            dismiss()
        }
    }
}

struct CurrencyRow: View {
    let currency: CurrencyInfo
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: K.Spacing.md) {
                Text(currency.flag)
                    .font(.system(size: 32))
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(currency.code)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.appTextPrimary)
                    
                    Text(currency.name)
                        .font(.system(size: 14))
                        .foregroundColor(.appTextSecondary)
                }
                
                Spacer()
                
                if isSelected {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.title3)
                        .foregroundColor(.appPrimary)
                }
            }
            .padding(.vertical, 4)
        }
    }
}

struct CurrencyInfo: Identifiable {
    let id = UUID()
    let code: String
    let name: String
    let symbol: String
    let flag: String
    
    static let allCurrencies: [CurrencyInfo] = [
        CurrencyInfo(code: "USD", name: "US Dollar", symbol: "$", flag: "🇺🇸"),
        CurrencyInfo(code: "EUR", name: "Euro", symbol: "€", flag: "🇪🇺"),
        CurrencyInfo(code: "GBP", name: "British Pound", symbol: "£", flag: "🇬🇧"),
        CurrencyInfo(code: "JPY", name: "Japanese Yen", symbol: "¥", flag: "🇯🇵"),
        CurrencyInfo(code: "CNY", name: "Chinese Yuan", symbol: "¥", flag: "🇨🇳"),
        CurrencyInfo(code: "TRY", name: "Turkish Lira", symbol: "₺", flag: "🇹🇷"),
        CurrencyInfo(code: "INR", name: "Indian Rupee", symbol: "₹", flag: "🇮🇳"),
        CurrencyInfo(code: "AUD", name: "Australian Dollar", symbol: "$", flag: "🇦🇺"),
        CurrencyInfo(code: "CAD", name: "Canadian Dollar", symbol: "$", flag: "🇨🇦"),
        CurrencyInfo(code: "CHF", name: "Swiss Franc", symbol: "Fr", flag: "🇨🇭"),
        CurrencyInfo(code: "SEK", name: "Swedish Krona", symbol: "kr", flag: "🇸🇪"),
        CurrencyInfo(code: "NOK", name: "Norwegian Krone", symbol: "kr", flag: "🇳🇴"),
        CurrencyInfo(code: "DKK", name: "Danish Krone", symbol: "kr", flag: "🇩🇰"),
        CurrencyInfo(code: "PLN", name: "Polish Zloty", symbol: "zł", flag: "🇵🇱"),
        CurrencyInfo(code: "RUB", name: "Russian Ruble", symbol: "₽", flag: "🇷🇺"),
        CurrencyInfo(code: "BRL", name: "Brazilian Real", symbol: "R$", flag: "🇧🇷"),
        CurrencyInfo(code: "MXN", name: "Mexican Peso", symbol: "$", flag: "🇲🇽"),
        CurrencyInfo(code: "ARS", name: "Argentine Peso", symbol: "$", flag: "🇦🇷"),
        CurrencyInfo(code: "ZAR", name: "South African Rand", symbol: "R", flag: "🇿🇦"),
        CurrencyInfo(code: "KRW", name: "South Korean Won", symbol: "₩", flag: "🇰🇷"),
        CurrencyInfo(code: "SGD", name: "Singapore Dollar", symbol: "$", flag: "🇸🇬"),
        CurrencyInfo(code: "HKD", name: "Hong Kong Dollar", symbol: "$", flag: "🇭🇰"),
        CurrencyInfo(code: "NZD", name: "New Zealand Dollar", symbol: "$", flag: "🇳🇿"),
        CurrencyInfo(code: "THB", name: "Thai Baht", symbol: "฿", flag: "🇹🇭"),
        CurrencyInfo(code: "MYR", name: "Malaysian Ringgit", symbol: "RM", flag: "🇲🇾"),
        CurrencyInfo(code: "IDR", name: "Indonesian Rupiah", symbol: "Rp", flag: "🇮🇩"),
        CurrencyInfo(code: "PHP", name: "Philippine Peso", symbol: "₱", flag: "🇵🇭"),
        CurrencyInfo(code: "AED", name: "UAE Dirham", symbol: "د.إ", flag: "🇦🇪"),
        CurrencyInfo(code: "SAR", name: "Saudi Riyal", symbol: "﷼", flag: "🇸🇦"),
        CurrencyInfo(code: "ILS", name: "Israeli Shekel", symbol: "₪", flag: "🇮🇱"),
    ]
}
