//
//  Activity.swift
//  BillSplitr
//
//  Created on 2025
//

import Foundation
import SwiftUI

struct Activity: Identifiable, Codable, Equatable {
    let id: UUID
    let type: ActivityType
    let userId: UUID
    let groupId: UUID?
    let expenseId: UUID?
    let settlementId: UUID?
    var description: String
    let createdAt: Date
    
    // Relations
    var user: User?
    var group: Group?
    
    enum CodingKeys: String, CodingKey {
        case id, type
        case userId = "user_id"
        case groupId = "group_id"
        case expenseId = "expense_id"
        case settlementId = "settlement_id"
        case description
        case createdAt = "created_at"
    }
    
    init(
        id: UUID = UUID(),
        type: ActivityType,
        userId: UUID,
        groupId: UUID? = nil,
        expenseId: UUID? = nil,
        settlementId: UUID? = nil,
        description: String,
        createdAt: Date = Date(),
        user: User? = nil,
        group: Group? = nil
    ) {
        self.id = id
        self.type = type
        self.userId = userId
        self.groupId = groupId
        self.expenseId = expenseId
        self.settlementId = settlementId
        self.description = description
        self.createdAt = createdAt
        self.user = user
        self.group = group
    }
    
    static func == (lhs: Activity, rhs: Activity) -> Bool {
        lhs.id == rhs.id
    }
}

// MARK: - Activity Type
enum ActivityType: String, Codable {
    case expenseAdded = "expense_added"
    case expenseUpdated = "expense_updated"
    case expenseDeleted = "expense_deleted"
    case settlementMade = "settlement_made"
    case groupCreated = "group_created"
    case memberAdded = "member_added"
    case memberRemoved = "member_removed"
    
    var icon: String {
        switch self {
        case .expenseAdded: return "plus.circle.fill"
        case .expenseUpdated: return "pencil.circle.fill"
        case .expenseDeleted: return "trash.circle.fill"
        case .settlementMade: return "checkmark.circle.fill"
        case .groupCreated: return "person.2.circle.fill"
        case .memberAdded: return "person.badge.plus.fill"
        case .memberRemoved: return "person.badge.minus.fill"
        }
    }
    
    var color: Color {
        switch self {
        case .expenseAdded: return .appPrimary
        case .expenseUpdated: return .appWarning
        case .expenseDeleted: return .appError
        case .settlementMade: return .appSuccess
        case .groupCreated: return .appSecondary
        case .memberAdded: return .appSuccess
        case .memberRemoved: return .appError
        }
    }
}

// MARK: - Mock Data
extension Activity {
    static let mock = Activity(
        type: .expenseAdded,
        userId: UUID(),
        groupId: UUID(),
        expenseId: UUID(),
        description: "John added an expense: Dinner - $45.50"
    )
    
    static let mockActivities = [
        Activity(type: .expenseAdded, userId: UUID(), description: "Alice added an expense: Groceries - $120.00"),
        Activity(type: .settlementMade, userId: UUID(), description: "Bob settled up $50.00 with Charlie"),
        Activity(type: .groupCreated, userId: UUID(), description: "Alice created a new group: Trip to Paris")
    ]
}
