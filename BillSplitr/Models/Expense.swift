//
//  Expense.swift
//  BillSplitr
//
//  Created on 2025
//

import Foundation
import SwiftUI

struct Expense: Identifiable, Codable, Equatable {
    let id: UUID
    let groupId: UUID
    let paidBy: UUID
    var amount: Double
    var currency: String
    var description: String
    var category: ExpenseCategory
    var receiptUrl: String?
    var expenseDate: Date
    let createdAt: Date
    var updatedAt: Date
    
    // Relations (loaded separately)
    var splits: [ExpenseSplit]?
    var paidByUser: User?
    
    enum CodingKeys: String, CodingKey {
        case id
        case groupId = "group_id"
        case paidBy = "paid_by"
        case amount, currency, description, category
        case receiptUrl = "receipt_url"
        case expenseDate = "expense_date"
        case createdAt = "created_at"
        case updatedAt = "updated_at"
    }
    
    // Default initializer
    init(
        id: UUID = UUID(),
        groupId: UUID,
        paidBy: UUID,
        amount: Double,
        currency: String = "USD",
        description: String,
        category: ExpenseCategory,
        receiptUrl: String? = nil,
        expenseDate: Date = Date(),
        createdAt: Date = Date(),
        updatedAt: Date = Date(),
        splits: [ExpenseSplit]? = nil,
        paidByUser: User? = nil
    ) {
        self.id = id
        self.groupId = groupId
        self.paidBy = paidBy
        self.amount = amount
        self.currency = currency
        self.description = description
        self.category = category
        self.receiptUrl = receiptUrl
        self.expenseDate = expenseDate
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.splits = splits
        self.paidByUser = paidByUser
    }
    
    static func == (lhs: Expense, rhs: Expense) -> Bool {
        lhs.id == rhs.id
    }
    
    // Helper computed property
    var categoryIcon: String {
        return category.emoji
    }
    
    // Custom decoder for flexible date parsing
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        
        id = try container.decode(UUID.self, forKey: .id)
        groupId = try container.decode(UUID.self, forKey: .groupId)
        paidBy = try container.decode(UUID.self, forKey: .paidBy)
        amount = try container.decode(Double.self, forKey: .amount)
        currency = try container.decode(String.self, forKey: .currency)
        description = try container.decode(String.self, forKey: .description)
        category = try container.decode(ExpenseCategory.self, forKey: .category)
        receiptUrl = try container.decodeIfPresent(String.self, forKey: .receiptUrl)
        
        // Flexible date parsing
        let expenseDateString = try container.decode(String.self, forKey: .expenseDate)
        if let date = ISO8601DateFormatter().date(from: expenseDateString) {
            expenseDate = date
        } else if let date = DateFormatter.yyyyMMdd.date(from: expenseDateString) {
            expenseDate = date
        } else {
            expenseDate = Date()
        }
        
        let createdAtString = try container.decode(String.self, forKey: .createdAt)
        createdAt = ISO8601DateFormatter().date(from: createdAtString) ?? Date()
        
        let updatedAtString = try container.decode(String.self, forKey: .updatedAt)
        updatedAt = ISO8601DateFormatter().date(from: updatedAtString) ?? Date()
    }
}

extension DateFormatter {
    static let yyyyMMdd: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.timeZone = TimeZone(secondsFromGMT: 0)
        return formatter
    }()
}

// MARK: - Expense Category
enum ExpenseCategory: String, Codable, CaseIterable {
    case food = "food"
    case transport = "transport"
    case utilities = "utilities"
    case entertainment = "entertainment"
    case shopping = "shopping"
    case other = "other"
    
    var displayName: String {
        switch self {
        case .food: return "Food"
        case .transport: return "Transport"
        case .utilities: return "Utilities"
        case .entertainment: return "Entertainment"
        case .shopping: return "Shopping"
        case .other: return "Other"
        }
    }
    
    var emoji: String {
        switch self {
        case .food: return "🍔"
        case .transport: return "🚗"
        case .utilities: return "💡"
        case .entertainment: return "🎬"
        case .shopping: return "🛍️"
        case .other: return "📦"
        }
    }
    
    var color: Color {
        switch self {
        case .food: return .orange
        case .transport: return .blue
        case .utilities: return .yellow
        case .entertainment: return .purple
        case .shopping: return .pink
        case .other: return .gray
        }
    }
}

// MARK: - Mock Data
extension Expense {
    static let mock = Expense(
        groupId: UUID(),
        paidBy: UUID(),
        amount: 45.50,
        currency: "USD",
        description: "Dinner at restaurant",
        category: .food,
        expenseDate: Date()
    )
    
    static let mockExpenses = [
        Expense(groupId: UUID(), paidBy: UUID(), amount: 45.50, description: "Dinner", category: .food),
        Expense(groupId: UUID(), paidBy: UUID(), amount: 120.00, description: "Electricity bill", category: .utilities),
        Expense(groupId: UUID(), paidBy: UUID(), amount: 25.00, description: "Uber ride", category: .transport)
    ]
}
