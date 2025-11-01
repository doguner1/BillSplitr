//
//  GroupExpense.swift
//  BillSplitr
//
//  Created on 2025
//

import Foundation

// MARK: - Group Expense Share Model
struct GroupExpenseShare: Identifiable, Codable {
    let id: UUID
    let expenseId: UUID
    let userId: UUID
    var shareAmount: Decimal
    var paymentStatus: PaymentStatus
    var isLeader: Bool
    var paidAt: Date?
    var paymentMethod: String?
    var transactionId: UUID?
    let createdAt: Date
    var updatedAt: Date
    
    enum CodingKeys: String, CodingKey {
        case id
        case expenseId = "expense_id"
        case userId = "user_id"
        case shareAmount = "share_amount"
        case paymentStatus = "payment_status"
        case isLeader = "is_leader"
        case paidAt = "paid_at"
        case paymentMethod = "payment_method"
        case transactionId = "transaction_id"
        case createdAt = "created_at"
        case updatedAt = "updated_at"
    }
    
    var isPaid: Bool {
        return paymentStatus == .paid
    }
    
    var formattedAmount: String {
        return shareAmount.formatAsCurrency(code: "TRY")
    }
}

// MARK: - Payment Status
enum PaymentStatus: String, Codable {
    case pending = "pending"
    case paid = "paid"
    case failed = "failed"
    
    var displayName: String {
        switch self {
        case .pending:
            return "Beklemede"
        case .paid:
            return "Ödendi"
        case .failed:
            return "Başarısız"
        }
    }
    
    var color: String {
        switch self {
        case .pending:
            return "#F59E0B"
        case .paid:
            return "#10B981"
        case .failed:
            return "#EF4444"
        }
    }
    
    var icon: String {
        switch self {
        case .pending:
            return "clock.fill"
        case .paid:
            return "checkmark.circle.fill"
        case .failed:
            return "xmark.circle.fill"
        }
    }
}

// MARK: - Group Expense Detail
struct GroupExpenseDetail: Identifiable, Codable {
    var id: UUID { expense.id }
    
    let expense: Expense
    let shares: [GroupExpenseShare]
    let participants: [User]
    
    var totalPaid: Decimal {
        return shares.filter { $0.isPaid }.reduce(0) { $0 + $1.shareAmount }
    }
    
    var totalPending: Decimal {
        return shares.filter { !$0.isPaid }.reduce(0) { $0 + $1.shareAmount }
    }
    
    var paidPercentage: Double {
        guard expense.amount > 0 else { return 0 }
        let percentage = (totalPaid as NSDecimalNumber).doubleValue / (expense.amount as! NSDecimalNumber).doubleValue * 100
        return percentage
    }
}
