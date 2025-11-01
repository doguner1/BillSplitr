//
//  UserSettings.swift
//  BillSplitr
//
//  Created on 2025
//

import Foundation

struct NotificationSettings: Codable {
    let pushEnabled: Bool
    let emailEnabled: Bool
    let smsEnabled: Bool
    let notifyExpenseAdded: Bool
    let notifyPaymentReceived: Bool
    let notifyGroupInvite: Bool
    let notifySettlement: Bool
    let notifyComment: Bool
    let reminderFrequency: String
    let reminderTime: String?
    let quietHoursEnabled: Bool
    let quietHoursStart: String?
    let quietHoursEnd: String?
    
    enum CodingKeys: String, CodingKey {
        case pushEnabled = "push_enabled"
        case emailEnabled = "email_enabled"
        case smsEnabled = "sms_enabled"
        case notifyExpenseAdded = "notify_expense_added"
        case notifyPaymentReceived = "notify_payment_received"
        case notifyGroupInvite = "notify_group_invite"
        case notifySettlement = "notify_settlement"
        case notifyComment = "notify_comment"
        case reminderFrequency = "reminder_frequency"
        case reminderTime = "reminder_time"
        case quietHoursEnabled = "quiet_hours_enabled"
        case quietHoursStart = "quiet_hours_start"
        case quietHoursEnd = "quiet_hours_end"
    }
}

struct AppearanceSettings: Codable {
    let themeMode: String
    let reduceMotion: Bool
    let reduceTransparency: Bool
    let fontSize: String
    
    enum CodingKeys: String, CodingKey {
        case themeMode = "theme_mode"
        case reduceMotion = "reduce_motion"
        case reduceTransparency = "reduce_transparency"
        case fontSize = "font_size"
    }
}

struct PrivacySettings: Codable {
    let biometricEnabled: Bool
    let requireBiometricOnLaunch: Bool
    let autoLockTimer: Int
    let hideBalance: Bool
    let hideAmounts: Bool
    let blurScreenshots: Bool
    
    enum CodingKeys: String, CodingKey {
        case biometricEnabled = "biometric_enabled"
        case requireBiometricOnLaunch = "require_biometric_on_launch"
        case autoLockTimer = "auto_lock_timer"
        case hideBalance = "hide_balance"
        case hideAmounts = "hide_amounts"
        case blurScreenshots = "blur_screenshots"
    }
}
