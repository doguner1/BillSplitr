//
//  NotificationsSettingsView.swift
//  BillSplitr
//
//  Created on 2025
//

import SwiftUI
import Combine
import UserNotifications

struct NotificationsSettingsView: View {
    @Environment(\.dismiss) var dismiss
    @StateObject private var viewModel = NotificationsSettingsViewModel()
    @State private var showPermissionAlert = false
    
    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Toggle("Push Notifications", isOn: $viewModel.pushNotificationsEnabled)
                        .onChange(of: viewModel.pushNotificationsEnabled) { _, newValue in
                            if newValue {
                                Task {
                                    await viewModel.requestNotificationPermission()
                                }
                            }
                        }
                    
                    Toggle("Email Notifications", isOn: $viewModel.emailNotificationsEnabled)
                    
                    Toggle("SMS Alerts", isOn: $viewModel.smsAlertsEnabled)
                } header: {
                    Text("Notification Types")
                } footer: {
                    Text("Choose how you want to receive notifications")
                }
                
                Section {
                    Toggle("New Expense Added", isOn: $viewModel.notifyOnExpenseAdded)
                    Toggle("Payment Received", isOn: $viewModel.notifyOnPaymentReceived)
                    Toggle("Group Invitation", isOn: $viewModel.notifyOnGroupInvite)
                    Toggle("Settlement Request", isOn: $viewModel.notifyOnSettlement)
                    Toggle("Comment Added", isOn: $viewModel.notifyOnComment)
                } header: {
                    Text("Activity Notifications")
                }
                
                Section {
                    Picker("Reminder Frequency", selection: $viewModel.reminderFrequency) {
                        Text("Never").tag("never")
                        Text("Daily").tag("daily")
                        Text("Weekly").tag("weekly")
                        Text("Monthly").tag("monthly")
                    }
                    
                    if viewModel.reminderFrequency != "never" {
                        DatePicker("Reminder Time", selection: $viewModel.reminderTime, displayedComponents: .hourAndMinute)
                    }
                } header: {
                    Text("Payment Reminders")
                } footer: {
                    Text("Get reminded about pending payments")
                }
                
                Section {
                    DatePicker("Start Time", selection: $viewModel.quietHoursStart, displayedComponents: .hourAndMinute)
                    DatePicker("End Time", selection: $viewModel.quietHoursEnd, displayedComponents: .hourAndMinute)
                    
                    Toggle("Enable Quiet Hours", isOn: $viewModel.quietHoursEnabled)
                } header: {
                    Text("Quiet Hours")
                } footer: {
                    Text("No notifications during these hours")
                }
            }
            .navigationTitle("Notifications")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        Task {
                            await viewModel.saveSettings()
                            dismiss()
                        }
                    }
                    .bold()
                    .disabled(viewModel.isSaving)
                }
            }
            .alert("Notification Permission Required", isPresented: $showPermissionAlert) {
                Button("Open Settings", role: .none) {
                    if let url = URL(string: UIApplication.openSettingsURLString) {
                        UIApplication.shared.open(url)
                    }
                }
                Button("Cancel", role: .cancel) {
                    viewModel.pushNotificationsEnabled = false
                }
            } message: {
                Text("Please enable notifications in Settings to receive updates")
            }
            .task {
                await viewModel.loadSettings()
            }
        }
    }
}

@MainActor
final class NotificationsSettingsViewModel: ObservableObject {
    @Published var pushNotificationsEnabled = false
    @Published var emailNotificationsEnabled = false
    @Published var smsAlertsEnabled = false
    @Published var notifyOnExpenseAdded = true
    @Published var notifyOnPaymentReceived = true
    @Published var notifyOnGroupInvite = true
    @Published var notifyOnSettlement = true
    @Published var notifyOnComment = false
    @Published var reminderFrequency = "weekly"
    @Published var reminderTime = Date()
    @Published var quietHoursEnabled = false
    @Published var quietHoursStart = Calendar.current.date(from: DateComponents(hour: 22, minute: 0)) ?? Date()
    @Published var quietHoursEnd = Calendar.current.date(from: DateComponents(hour: 8, minute: 0)) ?? Date()
    @Published var isSaving = false
    
    private let supabaseService = SupabaseService.shared
    
    func loadSettings() async {
        do {
            let settings = try await supabaseService.fetchNotificationSettings()
            
            pushNotificationsEnabled = settings.pushEnabled
            emailNotificationsEnabled = settings.emailEnabled
            smsAlertsEnabled = settings.smsEnabled
            notifyOnExpenseAdded = settings.notifyExpenseAdded
            notifyOnPaymentReceived = settings.notifyPaymentReceived
            notifyOnGroupInvite = settings.notifyGroupInvite
            notifyOnSettlement = settings.notifySettlement
            notifyOnComment = settings.notifyComment
            reminderFrequency = settings.reminderFrequency
            quietHoursEnabled = settings.quietHoursEnabled
            
            if let reminderTimeStr = settings.reminderTime {
                let formatter = DateFormatter()
                formatter.dateFormat = "HH:mm"
                if let time = formatter.date(from: reminderTimeStr) {
                    reminderTime = time
                }
            }
            
            if let startStr = settings.quietHoursStart {
                let formatter = DateFormatter()
                formatter.dateFormat = "HH:mm"
                if let time = formatter.date(from: startStr) {
                    quietHoursStart = time
                }
            }
            
            if let endStr = settings.quietHoursEnd {
                let formatter = DateFormatter()
                formatter.dateFormat = "HH:mm"
                if let time = formatter.date(from: endStr) {
                    quietHoursEnd = time
                }
            }
        } catch {
            print("Error loading notification settings: \(error)")
        }
    }
    
    func saveSettings() async {
        isSaving = true
        
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        
        do {
            try await supabaseService.updateNotificationSettings(
                pushEnabled: pushNotificationsEnabled,
                emailEnabled: emailNotificationsEnabled,
                smsEnabled: smsAlertsEnabled,
                notifyExpenseAdded: notifyOnExpenseAdded,
                notifyPaymentReceived: notifyOnPaymentReceived,
                notifyGroupInvite: notifyOnGroupInvite,
                notifySettlement: notifyOnSettlement,
                notifyComment: notifyOnComment,
                reminderFrequency: reminderFrequency,
                reminderTime: formatter.string(from: reminderTime),
                quietHoursEnabled: quietHoursEnabled,
                quietHoursStart: formatter.string(from: quietHoursStart),
                quietHoursEnd: formatter.string(from: quietHoursEnd)
            )
        } catch {
            print("Error saving notification settings: \(error)")
        }
        
        isSaving = false
    }
    
    func requestNotificationPermission() async {
        let center = UNUserNotificationCenter.current()
        
        do {
            let granted = try await center.requestAuthorization(options: [.alert, .sound, .badge])
            if !granted {
                pushNotificationsEnabled = false
            }
        } catch {
            pushNotificationsEnabled = false
            print("Error requesting notification permission: \(error)")
        }
    }
}
