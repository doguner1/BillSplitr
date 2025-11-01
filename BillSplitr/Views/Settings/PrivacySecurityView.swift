//
//  PrivacySecurityView.swift
//  BillSplitr
//
//  Created on 2025
//

import SwiftUI
import Combine
import LocalAuthentication

struct PrivacySecurityView: View {
    @Environment(\.dismiss) var dismiss
    @StateObject private var viewModel = PrivacySecurityViewModel()
    @State private var showDeleteAccountAlert = false
    @State private var showExportDataSheet = false
    
    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Toggle("Face ID / Touch ID", isOn: $viewModel.biometricAuthEnabled)
                        .onChange(of: viewModel.biometricAuthEnabled) { _, newValue in
                            if newValue {
                                Task {
                                    await viewModel.authenticateWithBiometrics()
                                }
                            }
                        }
                    
                    if viewModel.biometricAuthEnabled {
                        Toggle("Require on Launch", isOn: $viewModel.requireBiometricOnLaunch)
                    }
                } header: {
                    Text("Biometric Authentication")
                } footer: {
                    Text(viewModel.biometricType == .faceID ? "Use Face ID to unlock the app" : "Use Touch ID to unlock the app")
                }
                
                Section {
                    Picker("Auto-Lock Timer", selection: $viewModel.autoLockTimer) {
                        Text("Never").tag(0)
                        Text("1 minute").tag(60)
                        Text("5 minutes").tag(300)
                        Text("15 minutes").tag(900)
                        Text("30 minutes").tag(1800)
                    }
                } header: {
                    Text("Auto-Lock")
                } footer: {
                    Text("Automatically lock the app after inactivity")
                }
                
                Section {
                    Toggle("Hide Balance on Home", isOn: $viewModel.hideBalanceOnHome)
                    Toggle("Hide Amounts in Notifications", isOn: $viewModel.hideAmountsInNotifications)
                    Toggle("Blur Screenshots", isOn: $viewModel.blurScreenshots)
                } header: {
                    Text("Privacy")
                } footer: {
                    Text("Protect sensitive financial information")
                }
                
                Section {
                    Button {
                        showExportDataSheet = true
                    } label: {
                        HStack {
                            Image(systemName: "square.and.arrow.up")
                                .foregroundColor(.appPrimary)
                            Text("Export My Data")
                                .foregroundColor(.appTextPrimary)
                        }
                    }
                } header: {
                    Text("Data Management")
                } footer: {
                    Text("Download all your data in CSV or JSON format")
                }
                
                Section {
                    Button(role: .destructive) {
                        showDeleteAccountAlert = true
                    } label: {
                        HStack {
                            Image(systemName: "trash")
                            Text("Delete Account")
                        }
                    }
                } footer: {
                    Text("This action cannot be undone. All your data will be permanently deleted.")
                }
            }
            .navigationTitle("Privacy & Security")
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
            .alert("Delete Account", isPresented: $showDeleteAccountAlert) {
                Button("Cancel", role: .cancel) { }
                Button("Delete", role: .destructive) {
                    Task {
                        await viewModel.deleteAccount()
                    }
                }
            } message: {
                Text("Are you sure you want to delete your account? This action cannot be undone and all your data will be permanently deleted.")
            }
            .sheet(isPresented: $showExportDataSheet) {
                ExportDataSheet()
            }
            .task {
                await viewModel.loadSettings()
            }
        }
    }
}

struct ExportDataSheet: View {
    @Environment(\.dismiss) var dismiss
    @State private var selectedFormat = "csv"
    @State private var isExporting = false
    
    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Picker("Format", selection: $selectedFormat) {
                        Text("CSV").tag("csv")
                        Text("JSON").tag("json")
                    }
                    .pickerStyle(.segmented)
                } header: {
                    Text("Export Format")
                }
                
                Section {
                    Toggle("Expenses", isOn: .constant(true))
                    Toggle("Groups", isOn: .constant(true))
                    Toggle("Settlements", isOn: .constant(true))
                    Toggle("Activities", isOn: .constant(true))
                } header: {
                    Text("Data to Export")
                }
                
                Section {
                    Button {
                        exportData()
                    } label: {
                        if isExporting {
                            HStack {
                                Spacer()
                                ProgressView()
                                Text("Exporting...")
                                    .padding(.leading, 8)
                                Spacer()
                            }
                        } else {
                            HStack {
                                Spacer()
                                Text("Export Data")
                                Spacer()
                            }
                        }
                    }
                    .disabled(isExporting)
                }
            }
            .navigationTitle("Export Data")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
    
    private func exportData() {
        isExporting = true
        // TODO: Implement export functionality
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
            isExporting = false
            dismiss()
        }
    }
}

@MainActor
final class PrivacySecurityViewModel: ObservableObject {
    @Published var biometricAuthEnabled = false
    @Published var requireBiometricOnLaunch = true
    @Published var autoLockTimer = 300
    @Published var hideBalanceOnHome = false
    @Published var hideAmountsInNotifications = false
    @Published var blurScreenshots = false
    @Published var isSaving = false
    @Published var biometricType: LABiometryType = .none
    
    private let supabaseService = SupabaseService.shared
    private let context = LAContext()
    
    init() {
        checkBiometricAvailability()
    }
    
    func checkBiometricAvailability() {
        var error: NSError?
        if context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error) {
            biometricType = context.biometryType
        }
    }
    
    func authenticateWithBiometrics() async {
        let context = LAContext()
        var error: NSError?
        
        guard context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error) else {
            biometricAuthEnabled = false
            return
        }
        
        do {
            let success = try await context.evaluatePolicy(
                .deviceOwnerAuthenticationWithBiometrics,
                localizedReason: "Authenticate to enable biometric login"
            )
            
            if !success {
                biometricAuthEnabled = false
            }
        } catch {
            biometricAuthEnabled = false
        }
    }
    
    func loadSettings() async {
        do {
            let settings = try await supabaseService.fetchPrivacySettings()
            biometricAuthEnabled = settings.biometricEnabled
            requireBiometricOnLaunch = settings.requireBiometricOnLaunch
            autoLockTimer = settings.autoLockTimer
            hideBalanceOnHome = settings.hideBalance
            hideAmountsInNotifications = settings.hideAmounts
            blurScreenshots = settings.blurScreenshots
        } catch {
            print("Error loading privacy settings: \(error)")
        }
    }
    
    func saveSettings() async {
        isSaving = true
        
        do {
            try await supabaseService.updatePrivacySettings(
                biometricEnabled: biometricAuthEnabled,
                requireBiometricOnLaunch: requireBiometricOnLaunch,
                autoLockTimer: autoLockTimer,
                hideBalance: hideBalanceOnHome,
                hideAmounts: hideAmountsInNotifications,
                blurScreenshots: blurScreenshots
            )
        } catch {
            print("Error saving privacy settings: \(error)")
        }
        
        isSaving = false
    }
    
    func deleteAccount() async {
        do {
            try await supabaseService.deleteUserAccount()
            // TODO: Sign out and navigate to login
        } catch {
            print("Error deleting account: \(error)")
        }
    }
}
