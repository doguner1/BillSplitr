//
//  User.swift
//  BillSplitr
//
//  Created on 2025
//

import Foundation

struct User: Identifiable, Codable, Equatable {
    let id: UUID
    var email: String
    var fullName: String
    var avatarUrl: String?
    var phoneNumber: String?
    var preferredCurrency: String
    var bio: String?
    var notificationSettings: NotificationSettings?
    var themePreference: ThemePreference?
    var language: String?
    var faceIdEnabled: Bool?
    var autoLockTimer: Int?
    var createdAt: Date?
    var updatedAt: Date?
    var lastLogin: Date?
    
    enum CodingKeys: String, CodingKey {
        case id, email
        case fullName = "full_name"
        case avatarUrl = "avatar_url"
        case phoneNumber = "phone_number"
        case preferredCurrency = "preferred_currency"
        case bio
        case notificationSettings = "notification_settings"
        case themePreference = "theme_preference"
        case language
        case faceIdEnabled = "face_id_enabled"
        case autoLockTimer = "auto_lock_timer"
        case createdAt = "created_at"
        case updatedAt = "updated_at"
        case lastLogin = "last_login"
    }
    
    // Default initializer
    init(
        id: UUID = UUID(),
        email: String,
        fullName: String,
        avatarUrl: String? = nil,
        phoneNumber: String? = nil,
        preferredCurrency: String = "TRY",
        bio: String? = nil,
        notificationSettings: NotificationSettings? = nil,
        themePreference: ThemePreference? = nil,
        language: String? = nil,
        faceIdEnabled: Bool? = nil,
        autoLockTimer: Int? = nil,
        createdAt: Date? = nil,
        updatedAt: Date? = nil,
        lastLogin: Date? = nil
    ) {
        self.id = id
        self.email = email
        self.fullName = fullName
        self.avatarUrl = avatarUrl
        self.phoneNumber = phoneNumber
        self.preferredCurrency = preferredCurrency
        self.bio = bio
        self.notificationSettings = notificationSettings
        self.themePreference = themePreference
        self.language = language
        self.faceIdEnabled = faceIdEnabled
        self.autoLockTimer = autoLockTimer
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.lastLogin = lastLogin
    }
    
    static func == (lhs: User, rhs: User) -> Bool {
        lhs.id == rhs.id
    }
}

// MARK: - Nested Types

extension User {
    struct NotificationSettings: Codable, Equatable {
        var push: Bool
        var email: Bool
        var sms: Bool
        var frequency: Frequency
        var quietHours: QuietHours?
        
        static let `default` = NotificationSettings(
            push: true,
            email: true,
            sms: false,
            frequency: .weekly,
            quietHours: nil
        )
        
        enum Frequency: String, Codable {
            case daily
            case weekly
            case monthly
        }
        
        struct QuietHours: Codable, Equatable {
            var start: String
            var end: String
        }
    }
    
    enum ThemePreference: String, Codable {
        case light
        case dark
        case auto
    }
    
    struct DatabasePayload: Encodable {
        let id: UUID
        let email: String
        let full_name: String
        let preferred_currency: String
        
        init(user: User) {
            self.id = user.id
            self.email = user.email
            self.full_name = user.fullName
            self.preferred_currency = user.preferredCurrency
        }
    }
    
    var databasePayload: DatabasePayload {
        DatabasePayload(user: self)
    }
}

// MARK: - Mock Data
extension User {
    static let mock = User(
        email: "john@example.com",
        fullName: "John Doe",
        preferredCurrency: "USD"
    )
    
    static let mockUsers = [
        User(email: "alice@example.com", fullName: "Alice Smith"),
        User(email: "bob@example.com", fullName: "Bob Johnson"),
        User(email: "charlie@example.com", fullName: "Charlie Brown")
    ]
}
