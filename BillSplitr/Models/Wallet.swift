//
//  Wallet.swift
//  BillSplitr
//
//  Created on 2025
//

import Foundation

// MARK: - Wallet Model
struct Wallet: Identifiable, Codable {
    let id: UUID
    let userId: UUID
    var balance: Decimal
    var currency: String
    var isActive: Bool
    var lastTransactionAt: Date?
    let createdAt: Date
    var updatedAt: Date
    
    enum CodingKeys: String, CodingKey {
        case id
        case userId = "user_id"
        case balance
        case currency
        case isActive = "is_active"
        case lastTransactionAt = "last_transaction_at"
        case createdAt = "created_at"
        case updatedAt = "updated_at"
    }
    
    // Formatted balance
    var formattedBalance: String {
        return balance.formatAsCurrency(code: currency)
    }
    
    // Is low balance
    var isLowBalance: Bool {
        return balance < 50.00
    }
}

// MARK: - Transaction Model
struct Transaction: Identifiable, Codable {
    let id: UUID
    let walletId: UUID
    let transactionType: TransactionType
    let amount: Decimal
    let currency: String
    var description: String?
    var referenceId: UUID?
    var referenceType: String?
    let status: TransactionStatus
    var paymentMethod: String?
    var cardId: UUID?
    var metadata: [String: String]?
    let createdAt: Date
    var completedAt: Date?
    
    enum CodingKeys: String, CodingKey {
        case id
        case walletId = "wallet_id"
        case transactionType = "transaction_type"
        case amount
        case currency
        case description
        case referenceId = "reference_id"
        case referenceType = "reference_type"
        case status
        case paymentMethod = "payment_method"
        case cardId = "card_id"
        case metadata
        case createdAt = "created_at"
        case completedAt = "completed_at"
    }
    
    // Formatted amount with sign
    var formattedAmount: String {
        let sign = isCredit ? "+" : "-"
        return sign + amount.formatAsCurrency(code: currency)
    }
    
    // Is credit (incoming money)
    var isCredit: Bool {
        return transactionType == .deposit || 
               transactionType == .groupPaymentReceived ||
               transactionType == .refund
    }
    
    // Icon for transaction type
    var icon: String {
        switch transactionType {
        case .deposit:
            return "arrow.down.circle.fill"
        case .withdrawal:
            return "arrow.up.circle.fill"
        case .payment:
            return "creditcard.fill"
        case .refund:
            return "arrow.uturn.backward.circle.fill"
        case .groupPaymentReceived:
            return "person.2.fill"
        case .groupSharePaid:
            return "person.crop.circle.fill"
        }
    }
    
    // Color for transaction type
    var color: String {
        return isCredit ? "#10B981" : "#EF4444"
    }
}

// MARK: - Transaction Type
enum TransactionType: String, Codable, CaseIterable {
    case deposit = "deposit"
    case withdrawal = "withdrawal"
    case payment = "payment"
    case refund = "refund"
    case groupPaymentReceived = "group_payment_received"
    case groupSharePaid = "group_share_paid"
    
    var displayName: String {
        switch self {
        case .deposit:
            return "Para Yükleme"
        case .withdrawal:
            return "Para Çekme"
        case .payment:
            return "Ödeme"
        case .refund:
            return "İade"
        case .groupPaymentReceived:
            return "Grup Ödemesi Alındı"
        case .groupSharePaid:
            return "Grup Payı Ödendi"
        }
    }
}

// MARK: - Transaction Status
enum TransactionStatus: String, Codable {
    case pending = "pending"
    case completed = "completed"
    case failed = "failed"
    case cancelled = "cancelled"
    
    var displayName: String {
        switch self {
        case .pending:
            return "Beklemede"
        case .completed:
            return "Tamamlandı"
        case .failed:
            return "Başarısız"
        case .cancelled:
            return "İptal Edildi"
        }
    }
    
    var color: String {
        switch self {
        case .pending:
            return "#F59E0B"
        case .completed:
            return "#10B981"
        case .failed:
            return "#EF4444"
        case .cancelled:
            return "#6B7280"
        }
    }
}

// MARK: - Payment Card Model
struct PaymentCard: Identifiable, Codable {
    let id: UUID
    let userId: UUID
    var cardHolderName: String
    var cardNumberMasked: String
    var cardType: CardType?
    var expiryMonth: Int
    var expiryYear: Int
    var isDefault: Bool
    var cardColor: String
    var nickname: String?
    let createdAt: Date
    var updatedAt: Date
    
    enum CodingKeys: String, CodingKey {
        case id
        case userId = "user_id"
        case cardHolderName = "card_holder_name"
        case cardNumberMasked = "card_number_masked"
        case cardType = "card_type"
        case expiryMonth = "expiry_month"
        case expiryYear = "expiry_year"
        case isDefault = "is_default"
        case cardColor = "card_color"
        case nickname
        case createdAt = "created_at"
        case updatedAt = "updated_at"
    }
    
    // Formatted expiry
    var formattedExpiry: String {
        return String(format: "%02d/%02d", expiryMonth, expiryYear % 100)
    }
    
    // Is expired
    var isExpired: Bool {
        let now = Date()
        let calendar = Calendar.current
        let currentYear = calendar.component(.year, from: now)
        let currentMonth = calendar.component(.month, from: now)
        
        if expiryYear < currentYear {
            return true
        } else if expiryYear == currentYear && expiryMonth < currentMonth {
            return true
        }
        return false
    }
    
    // Display name
    var displayName: String {
        return nickname ?? cardType?.displayName ?? "Kart"
    }
}

// MARK: - Card Type
enum CardType: String, Codable {
    case visa = "visa"
    case mastercard = "mastercard"
    case amex = "amex"
    
    var displayName: String {
        switch self {
        case .visa:
            return "Visa"
        case .mastercard:
            return "Mastercard"
        case .amex:
            return "American Express"
        }
    }
    
    var logo: String {
        switch self {
        case .visa:
            return "creditcard.fill"
        case .mastercard:
            return "creditcard.circle.fill"
        case .amex:
            return "creditcard"
        }
    }
}

// MARK: - Mock Data
extension Wallet {
    static let mock = Wallet(
        id: UUID(),
        userId: UUID(),
        balance: 1250.50,
        currency: "TRY",
        isActive: true,
        lastTransactionAt: Date(),
        createdAt: Date(),
        updatedAt: Date()
    )
}

extension Transaction {
    static let mockTransactions = [
        Transaction(
            id: UUID(),
            walletId: UUID(),
            transactionType: .deposit,
            amount: 500.00,
            currency: "TRY",
            description: "Bakiye yükleme",
            referenceId: nil,
            referenceType: nil,
            status: .completed,
            paymentMethod: "card",
            cardId: UUID(),
            metadata: nil,
            createdAt: Date(),
            completedAt: Date()
        ),
        Transaction(
            id: UUID(),
            walletId: UUID(),
            transactionType: .groupSharePaid,
            amount: 150.00,
            currency: "TRY",
            description: "Grup payı ödemesi: Akşam Yemeği",
            referenceId: UUID(),
            referenceType: "expense",
            status: .completed,
            paymentMethod: "wallet_balance",
            cardId: nil,
            metadata: nil,
            createdAt: Date().addingTimeInterval(-3600),
            completedAt: Date().addingTimeInterval(-3600)
        )
    ]
}

extension PaymentCard {
    static let mockCards = [
        PaymentCard(
            id: UUID(),
            userId: UUID(),
            cardHolderName: "AHMET YILMAZ",
            cardNumberMasked: "**** **** **** 1234",
            cardType: .visa,
            expiryMonth: 12,
            expiryYear: 2027,
            isDefault: true,
            cardColor: "#5B7FFF",
            nickname: "İş Kartım",
            createdAt: Date(),
            updatedAt: Date()
        )
    ]
}

// MARK: - QR Payment Model
struct QRPayment: Identifiable, Codable {
    let id: UUID
    let qrCode: String
    let merchantName: String
    var merchantId: String?
    let amount: Decimal
    let currency: String
    var description: String?
    var transactionId: UUID?
    var userId: UUID?
    let status: QRPaymentStatus
    var expiresAt: Date?
    var scannedAt: Date?
    var completedAt: Date?
    var metadata: [String: String]?
    let createdAt: Date
    
    enum CodingKeys: String, CodingKey {
        case id
        case qrCode = "qr_code"
        case merchantName = "merchant_name"
        case merchantId = "merchant_id"
        case amount
        case currency
        case description
        case transactionId = "transaction_id"
        case userId = "user_id"
        case status
        case expiresAt = "expires_at"
        case scannedAt = "scanned_at"
        case completedAt = "completed_at"
        case metadata
        case createdAt = "created_at"
    }
    
    var isExpired: Bool {
        guard let expiresAt = expiresAt else { return false }
        return expiresAt < Date()
    }
    
    var formattedAmount: String {
        return amount.formatAsCurrency(code: currency)
    }
}

// MARK: - QR Payment Status
enum QRPaymentStatus: String, Codable {
    case pending = "pending"
    case scanned = "scanned"
    case completed = "completed"
    case expired = "expired"
    case cancelled = "cancelled"
    
    var displayName: String {
        switch self {
        case .pending:
            return "Beklemede"
        case .scanned:
            return "Tarandı"
        case .completed:
            return "Tamamlandı"
        case .expired:
            return "Süresi Doldu"
        case .cancelled:
            return "İptal Edildi"
        }
    }
    
    var color: String {
        switch self {
        case .pending:
            return "#F59E0B"
        case .scanned:
            return "#3B82F6"
        case .completed:
            return "#10B981"
        case .expired:
            return "#6B7280"
        case .cancelled:
            return "#EF4444"
        }
    }
}

// MARK: - Mock Data
extension QRPayment {
    static let mock = QRPayment(
        id: UUID(),
        qrCode: "QR202501241234567890",
        merchantName: "Starbucks Coffee",
        merchantId: "DEMO_123456",
        amount: 45.50,
        currency: "TRY",
        description: "Kahve ve tatlı",
        transactionId: nil,
        userId: nil,
        status: .pending,
        expiresAt: Date().addingTimeInterval(900), // 15 minutes
        scannedAt: nil,
        completedAt: nil,
        metadata: nil,
        createdAt: Date()
    )
}
