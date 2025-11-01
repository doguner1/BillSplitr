//
//  NotificationService.swift
//  BillSplitr
//
//  Created on 2025
//

import Foundation
import UserNotifications
import UIKit

class NotificationService {
    static let shared = NotificationService()
    
    private init() {}
    
    // MARK: - Authorization
    
    func requestAuthorization() async throws -> Bool {
        let center = UNUserNotificationCenter.current()
        
        let granted = try await center.requestAuthorization(options: [.alert, .badge, .sound])
        
        if granted {
            await MainActor.run {
                UIApplication.shared.registerForRemoteNotifications()
            }
        }
        
        return granted
    }
    
    func checkAuthorizationStatus() async -> UNAuthorizationStatus {
        let center = UNUserNotificationCenter.current()
        let settings = await center.notificationSettings()
        return settings.authorizationStatus
    }
    
    // MARK: - Schedule Notifications
    
    func schedulePaymentReminder(for expense: Expense, to user: User, in days: Int = 3) async throws {
        let content = UNMutableNotificationContent()
        content.title = "Payment Reminder"
        content.body = "You owe \(expense.amount.formatAsCurrency(code: expense.currency)) for \(expense.description)"
        content.sound = .default
        content.badge = 1
        
        // Schedule for X days from now
        var dateComponents = DateComponents()
        dateComponents.day = days
        let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: false)
        
        let request = UNNotificationRequest(
            identifier: "payment-\(expense.id.uuidString)",
            content: content,
            trigger: trigger
        )
        
        try await UNUserNotificationCenter.current().add(request)
    }
    
    func sendGroupInviteNotification(to user: User, group: Group) async throws {
        let content = UNMutableNotificationContent()
        content.title = "New Group Invitation"
        content.body = "You've been added to \(group.name)"
        content.sound = .default
        content.badge = 1
        
        // Send immediately
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 1, repeats: false)
        
        let request = UNNotificationRequest(
            identifier: "invite-\(group.id.uuidString)",
            content: content,
            trigger: trigger
        )
        
        try await UNUserNotificationCenter.current().add(request)
    }
    
    func scheduleMonthlyReport() async throws {
        let content = UNMutableNotificationContent()
        content.title = "Monthly Expense Report"
        content.body = "Your monthly expense summary is ready"
        content.sound = .default
        
        // Schedule for first day of next month
        var dateComponents = DateComponents()
        dateComponents.day = 1
        dateComponents.hour = 9
        dateComponents.minute = 0
        
        let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: true)
        
        let request = UNNotificationRequest(
            identifier: "monthly-report",
            content: content,
            trigger: trigger
        )
        
        try await UNUserNotificationCenter.current().add(request)
    }
    
    func sendExpenseAddedNotification(expense: Expense, group: Group) async throws {
        let content = UNMutableNotificationContent()
        content.title = "New Expense in \(group.name)"
        content.body = "\(expense.description) - \(expense.amount.formatAsCurrency(code: expense.currency))"
        content.sound = .default
        content.badge = 1
        
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 1, repeats: false)
        
        let request = UNNotificationRequest(
            identifier: "expense-\(expense.id.uuidString)",
            content: content,
            trigger: trigger
        )
        
        try await UNUserNotificationCenter.current().add(request)
    }
    
    func sendSettlementNotification(settlement: Settlement, from payer: User, to payee: User) async throws {
        let content = UNMutableNotificationContent()
        content.title = "Payment Received"
        content.body = "\(payer.fullName) paid you \(settlement.amount.formatAsCurrency(code: settlement.currency))"
        content.sound = .default
        content.badge = 1
        
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 1, repeats: false)
        
        let request = UNNotificationRequest(
            identifier: "settlement-\(settlement.id.uuidString)",
            content: content,
            trigger: trigger
        )
        
        try await UNUserNotificationCenter.current().add(request)
    }
    
    // MARK: - Cancel Notifications
    
    func cancelNotification(identifier: String) {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [identifier])
    }
    
    func cancelAllNotifications() {
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
    }
    
    // MARK: - Badge Management
    
    func setBadgeCount(_ count: Int) async {
        if #available(iOS 17.0, *) {
            try? await UNUserNotificationCenter.current().setBadgeCount(count)
        } else {
            await MainActor.run {
                UIApplication.shared.applicationIconBadgeNumber = count
            }
        }
    }
    
    func clearBadge() async {
        if #available(iOS 17.0, *) {
            try? await UNUserNotificationCenter.current().setBadgeCount(0)
        } else {
            await MainActor.run {
                UIApplication.shared.applicationIconBadgeNumber = 0
            }
        }
    }
}
