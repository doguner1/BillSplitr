//
//  CurrencyService.swift
//  BillSplitr
//
//  Created on 2025
//

import Foundation

class CurrencyService {
    static let shared = CurrencyService()
    
    private var cachedRates: [String: Double] = [:]
    private var lastUpdate: Date?
    private let cacheValidityDuration: TimeInterval = 3600 // 1 hour
    
    private init() {}
    
    // MARK: - Currency Conversion
    
    func convert(amount: Double, from fromCurrency: String, to toCurrency: String) async throws -> Double {
        if fromCurrency == toCurrency {
            return amount
        }
        
        // Check if cache is valid
        if let lastUpdate = lastUpdate,
           Date().timeIntervalSince(lastUpdate) < cacheValidityDuration,
           let rate = getCachedRate(from: fromCurrency, to: toCurrency) {
            return amount * rate
        }
        
        // Fetch new rates
        let rates = try await fetchExchangeRates(base: fromCurrency)
        cachedRates = rates
        lastUpdate = Date()
        
        guard let rate = rates[toCurrency] else {
            throw CurrencyError.unsupportedCurrency
        }
        
        return amount * rate
    }
    
    private func getCachedRate(from: String, to: String) -> Double? {
        let key = "\(from)_\(to)"
        return cachedRates[key]
    }
    
    // MARK: - Fetch Exchange Rates
    
    private func fetchExchangeRates(base: String) async throws -> [String: Double] {
        // Using exchangerate-api.com (free tier available)
        let urlString = "https://api.exchangerate-api.com/v4/latest/\(base)"
        
        guard let url = URL(string: urlString) else {
            throw CurrencyError.invalidURL
        }
        
        let (data, response) = try await URLSession.shared.data(from: url)
        
        guard let httpResponse = response as? HTTPURLResponse,
              httpResponse.statusCode == 200 else {
            throw CurrencyError.networkError
        }
        
        let decoder = JSONDecoder()
        let exchangeResponse = try decoder.decode(ExchangeRateResponse.self, from: data)
        
        // Store rates with base currency prefix
        var formattedRates: [String: Double] = [:]
        for (currency, rate) in exchangeResponse.rates {
            formattedRates["\(base)_\(currency)"] = rate
        }
        
        return formattedRates
    }
    
    // MARK: - Supported Currencies
    
    func getSupportedCurrencies() -> [Currency] {
        return Currency.allCases
    }
    
    func getCurrencySymbol(for code: String) -> String {
        return Currency(rawValue: code)?.symbol ?? code
    }
}

// MARK: - Currency Model

enum Currency: String, CaseIterable, Codable {
    case usd = "USD"
    case eur = "EUR"
    case gbp = "GBP"
    case jpy = "JPY"
    case cad = "CAD"
    case aud = "AUD"
    case chf = "CHF"
    case cny = "CNY"
    case inr = "INR"
    case try_ = "TRY"
    
    var name: String {
        switch self {
        case .usd: return "US Dollar"
        case .eur: return "Euro"
        case .gbp: return "British Pound"
        case .jpy: return "Japanese Yen"
        case .cad: return "Canadian Dollar"
        case .aud: return "Australian Dollar"
        case .chf: return "Swiss Franc"
        case .cny: return "Chinese Yuan"
        case .inr: return "Indian Rupee"
        case .try_: return "Turkish Lira"
        }
    }
    
    var symbol: String {
        switch self {
        case .usd: return "$"
        case .eur: return "€"
        case .gbp: return "£"
        case .jpy: return "¥"
        case .cad: return "C$"
        case .aud: return "A$"
        case .chf: return "CHF"
        case .cny: return "¥"
        case .inr: return "₹"
        case .try_: return "₺"
        }
    }
}

// MARK: - Exchange Rate Response

struct ExchangeRateResponse: Codable {
    let base: String
    let date: String
    let rates: [String: Double]
}

// MARK: - Currency Error

enum CurrencyError: Error, LocalizedError {
    case unsupportedCurrency
    case invalidURL
    case networkError
    case decodingError
    
    var errorDescription: String? {
        switch self {
        case .unsupportedCurrency:
            return "Currency not supported"
        case .invalidURL:
            return "Invalid API URL"
        case .networkError:
            return "Network error occurred"
        case .decodingError:
            return "Failed to decode response"
        }
    }
}
