//
//  Split.swift
//  BillSplitr
//
//  Created on 2025
//

import Foundation

struct ExpenseSplit: Identifiable, Codable, Equatable {
    let id: UUID
    let expenseId: UUID
    let userId: UUID
    var shareAmount: Double
    var isSettled: Bool
    let createdAt: Date
    
    // Relations (loaded separately)
    var user: User?
    
    enum CodingKeys: String, CodingKey {
        case id
        case expenseId = "expense_id"
        case userId = "user_id"
        case shareAmount = "share_amount"
        case isSettled = "is_settled"
        case createdAt = "created_at"
    }
    
    // Default initializer
    init(
        id: UUID = UUID(),
        expenseId: UUID,
        userId: UUID,
        shareAmount: Double,
        isSettled: Bool = false,
        createdAt: Date = Date(),
        user: User? = nil
    ) {
        self.id = id
        self.expenseId = expenseId
        self.userId = userId
        self.shareAmount = shareAmount
        self.isSettled = isSettled
        self.createdAt = createdAt
        self.user = user
    }
    
    static func == (lhs: ExpenseSplit, rhs: ExpenseSplit) -> Bool {
        lhs.id == rhs.id
    }
}

// MARK: - Split Type
enum SplitType {
    case equal
    case percentage
    case custom
    case full
    
    var displayName: String {
        switch self {
        case .equal: return "Split Equally"
        case .percentage: return "Split by Percentage"
        case .custom: return "Custom Amounts"
        case .full: return "Full Amount"
        }
    }
}

// MARK: - Mock Data
extension ExpenseSplit {
    static let mock = ExpenseSplit(
        expenseId: UUID(),
        userId: UUID(),
        shareAmount: 15.17,
        isSettled: false
    )
    
    static func mockSplits(for expenseId: UUID, users: [User], totalAmount: Double) -> [ExpenseSplit] {
        let shareAmount = totalAmount / Double(users.count)
        return users.map { user in
            ExpenseSplit(
                expenseId: expenseId,
                userId: user.id,
                shareAmount: shareAmount,
                user: user
            )
        }
    }
}
