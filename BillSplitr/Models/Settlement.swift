//
//  Settlement.swift
//  BillSplitr
//
//  Created on 2025
//

import Foundation

struct Settlement: Identifiable, Codable, Equatable {
    let id: UUID
    let groupId: UUID
    let payerId: UUID
    let payeeId: UUID
    var amount: Double
    var currency: String
    var settlementDate: Date
    var note: String?
    let createdAt: Date
    
    // Relations (loaded separately)
    var payer: User?
    var payee: User?
    
    enum CodingKeys: String, CodingKey {
        case id
        case groupId = "group_id"
        case payerId = "payer_id"
        case payeeId = "payee_id"
        case amount, currency
        case settlementDate = "settlement_date"
        case note
        case createdAt = "created_at"
    }
    
    // Default initializer
    init(
        id: UUID = UUID(),
        groupId: UUID,
        payerId: UUID,
        payeeId: UUID,
        amount: Double,
        currency: String = "USD",
        settlementDate: Date = Date(),
        note: String? = nil,
        createdAt: Date = Date(),
        payer: User? = nil,
        payee: User? = nil
    ) {
        self.id = id
        self.groupId = groupId
        self.payerId = payerId
        self.payeeId = payeeId
        self.amount = amount
        self.currency = currency
        self.settlementDate = settlementDate
        self.note = note
        self.createdAt = createdAt
        self.payer = payer
        self.payee = payee
    }
    
    static func == (lhs: Settlement, rhs: Settlement) -> Bool {
        lhs.id == rhs.id
    }
}

// MARK: - Settlement Transaction (for algorithm)
struct SettlementTransaction: Identifiable {
    let id = UUID()
    let from: UUID
    let to: UUID
    let amount: Double
    
    var fromUser: User?
    var toUser: User?
}

// MARK: - Mock Data
extension Settlement {
    static let mock = Settlement(
        groupId: UUID(),
        payerId: UUID(),
        payeeId: UUID(),
        amount: 50.00,
        currency: "USD",
        note: "Payment for groceries"
    )
    
    static let mockSettlements = [
        Settlement(groupId: UUID(), payerId: UUID(), payeeId: UUID(), amount: 50.00, note: "Groceries"),
        Settlement(groupId: UUID(), payerId: UUID(), payeeId: UUID(), amount: 30.00, note: "Utilities")
    ]
}
