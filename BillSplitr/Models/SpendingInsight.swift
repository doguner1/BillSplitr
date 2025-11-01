//
//  SpendingInsight.swift
//  BillSplitr
//
//  Created on 2025
//

import Foundation
import SwiftUI

struct CategorySpending: Identifiable, Codable {
    let id: UUID
    let category: String
    let amount: Double
    let percentage: Double
    let count: Int
    
    enum CodingKeys: String, CodingKey {
        case id
        case category
        case amount
        case percentage
        case count
    }
    
    init(id: UUID = UUID(), category: String, amount: Double, percentage: Double, count: Int) {
        self.id = id
        self.category = category
        self.amount = amount
        self.percentage = percentage
        self.count = count
    }
}

struct SpendingInsights: Codable {
    let categoryBreakdown: [CategorySpending]
    let totalAmount: Double
    let averagePerDay: Double
    let highestSpendingDay: String?
    let dailyTrend: [DailySpending]
    
    enum CodingKeys: String, CodingKey {
        case categoryBreakdown = "category_breakdown"
        case totalAmount = "total_amount"
        case averagePerDay = "average_per_day"
        case highestSpendingDay = "highest_spending_day"
        case dailyTrend = "daily_trend"
    }
}

struct DailySpending: Identifiable, Codable {
    let id: UUID
    let date: String
    let amount: Double
    
    enum CodingKeys: String, CodingKey {
        case date
        case amount
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.id = UUID()
        self.date = try container.decode(String.self, forKey: .date)
        self.amount = try container.decode(Double.self, forKey: .amount)
    }
    
    init(id: UUID = UUID(), date: String, amount: Double) {
        self.id = id
        self.date = date
        self.amount = amount
    }
}

struct UpcomingBill: Identifiable, Codable {
    let id: UUID
    let description: String
    let amount: Double
    let currency: String
    let category: String
    let dueDate: String
    let daysUntilDue: Int
    let recurringFrequency: String?
    
    enum CodingKeys: String, CodingKey {
        case id
        case description
        case amount
        case currency
        case category
        case dueDate = "due_date"
        case daysUntilDue = "days_until_due"
        case recurringFrequency = "recurring_frequency"
    }
}

struct MonthlySpending: Identifiable, Codable {
    let id: UUID
    let date: String
    let amount: Double
    
    enum CodingKeys: String, CodingKey {
        case date
        case amount
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.id = UUID()
        self.date = try container.decode(String.self, forKey: .date)
        self.amount = try container.decode(Double.self, forKey: .amount)
    }
    
    init(id: UUID = UUID(), date: String, amount: Double) {
        self.id = id
        self.date = date
        self.amount = amount
    }
    
    var monthName: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        if let date = formatter.date(from: date) {
            formatter.dateFormat = "MMM"
            return formatter.string(from: date)
        }
        return date
    }
}
