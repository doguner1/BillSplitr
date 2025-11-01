//
//  Group.swift
//  BillSplitr
//
//  Created on 2025
//

import Foundation

struct Group: Identifiable, Codable, Equatable {
    let id: UUID
    var name: String
    var description: String?
    var icon: String
    var color: String
    let createdBy: UUID
    let createdAt: Date
    var updatedAt: Date
    
    // Relations (not stored in DB, loaded separately)
    var members: [User]?
    var totalBalance: Double?
    var totalExpensesCount: Int?
    
    enum CodingKeys: String, CodingKey {
        case id, name, description, icon, color
        case createdBy = "created_by"
        case createdAt = "created_at"
        case updatedAt = "updated_at"
    }
    
    // Default initializer
    init(
        id: UUID = UUID(),
        name: String,
        description: String? = nil,
        icon: String = "🏠",
        color: String = "#5B7FFF",
        createdBy: UUID,
        createdAt: Date = Date(),
        updatedAt: Date = Date(),
        members: [User]? = nil,
        totalBalance: Double? = nil,
        totalExpensesCount: Int? = nil
    ) {
        self.id = id
        self.name = name
        self.description = description
        self.icon = icon
        self.color = color
        self.createdBy = createdBy
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.members = members
        self.totalBalance = totalBalance
        self.totalExpensesCount = totalExpensesCount
    }
    
    static func == (lhs: Group, rhs: Group) -> Bool {
        lhs.id == rhs.id
    }
}

// MARK: - Group Member
struct GroupMember: Identifiable, Codable {
    let id: UUID
    let groupId: UUID
    let userId: UUID
    var role: MemberRole
    let joinedAt: Date
    
    enum MemberRole: String, Codable {
        case admin
        case member
    }
    
    enum CodingKeys: String, CodingKey {
        case id
        case groupId = "group_id"
        case userId = "user_id"
        case role
        case joinedAt = "joined_at"
    }
}

// MARK: - Mock Data
extension Group {
    static let mock = Group(
        name: "Roommates",
        description: "Apartment expenses",
        icon: "🏠",
        color: "#5B7FFF",
        createdBy: UUID(),
        members: User.mockUsers,
        totalBalance: 250.50
    )
    
    static let mockGroups = [
        Group(name: "Roommates", icon: "🏠", color: "#5B7FFF", createdBy: UUID()),
        Group(name: "Trip to Paris", icon: "✈️", color: "#7C3AED", createdBy: UUID()),
        Group(name: "Family", icon: "👨‍👩‍👧‍👦", color: "#10B981", createdBy: UUID())
    ]
}
