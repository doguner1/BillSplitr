//
//  ProfileView.swift
//  BillSplitr
//
//  Created on 2025
//

import SwiftUI

struct ProfileView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @StateObject private var viewModel = ProfileViewModel()
    @State private var showEditProfile = false
    @State private var showSettings = false
    @State private var showLogoutAlert = false
    @State private var showNotifications = false
    @State private var showCurrency = false
    @State private var showAppearance = false
    @State private var showPrivacy = false
    @State private var showContactUs = false
    @State private var showAbout = false
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.appBackground.ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: K.Spacing.xl) {
                        // Profile Header Card
                        profileHeaderCard
                        
                        // Statistics Section
                        statisticsSection
                        
                        // Settings List
                        settingsSection
                        
                        // Logout Button
                        logoutButton
                    }
                    .padding()
                }
            }
            .navigationTitle("Profile")
            .sheet(isPresented: $showEditProfile) {
                EditProfileView()
            }
            .sheet(isPresented: $showNotifications) {
                NotificationsSettingsView()
            }
            .sheet(isPresented: $showCurrency) {
                CurrencySelectorView(currentCurrency: authViewModel.currentUser?.preferredCurrency ?? "USD")
                    .environmentObject(authViewModel)
            }
            .sheet(isPresented: $showAppearance) {
                AppearanceSettingsView()
            }
            .sheet(isPresented: $showPrivacy) {
                PrivacySecurityView()
            }
            .sheet(isPresented: $showContactUs) {
                ContactUsView()
            }
            .sheet(isPresented: $showAbout) {
                AboutView()
            }
            .alert("Sign Out", isPresented: $showLogoutAlert) {
                Button("Cancel", role: .cancel) { }
                Button("Sign Out", role: .destructive) {
                    Task {
                        await authViewModel.signOut()
                    }
                }
            } message: {
                Text("Are you sure you want to sign out?")
            }
            .task {
                if let userId = authViewModel.currentUser?.id {
                    await viewModel.fetchStatistics(userId: userId)
                }
            }
        }
    }
    
    // MARK: - Profile Header Card
    
    private var profileHeaderCard: some View {
        VStack(spacing: K.Spacing.lg) {
            // Avatar
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [Color.appPrimary, Color.appSecondary],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 100, height: 100)
                
                if let avatarUrl = authViewModel.currentUser?.avatarUrl {
                    // TODO: Load image from URL
                    Text(authViewModel.currentUser?.fullName.prefix(1).uppercased() ?? "U")
                        .font(.system(size: 40, weight: .bold))
                        .foregroundColor(.white)
                } else {
                    Text(authViewModel.currentUser?.fullName.prefix(1).uppercased() ?? "U")
                        .font(.system(size: 40, weight: .bold))
                        .foregroundColor(.white)
                }
                
                // Edit button
                Circle()
                    .fill(Color.appPrimary)
                    .frame(width: 32, height: 32)
                    .overlay(
                        Image(systemName: "camera.fill")
                            .font(.system(size: 14))
                            .foregroundColor(.white)
                    )
                    .offset(x: 35, y: 35)
            }
            
            // Name and Email
            VStack(spacing: 4) {
                Text(authViewModel.currentUser?.fullName ?? "User")
                    .font(.title2.bold())
                    .foregroundColor(.appTextPrimary)
                
                Text(authViewModel.currentUser?.email ?? "")
                    .font(.subheadline)
                    .foregroundColor(.appTextSecondary)
            }
            
            // Edit Profile Button
            Button(action: { showEditProfile = true }) {
                Text("Edit Profile")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.appPrimary)
                    .padding(.horizontal, K.Spacing.lg)
                    .padding(.vertical, K.Spacing.sm)
                    .background(
                        RoundedRectangle(cornerRadius: K.CornerRadius.medium)
                            .stroke(Color.appPrimary, lineWidth: 2)
                    )
            }
        }
        .padding(K.Spacing.xl)
        .frame(maxWidth: .infinity)
        .glassmorphism()
    }
    
    // MARK: - Statistics Section
    
    private var statisticsSection: some View {
        VStack(alignment: .leading, spacing: K.Spacing.md) {
            Text("Statistics")
                .font(.title3.bold())
                .foregroundColor(.appTextPrimary)
            
            HStack(spacing: K.Spacing.md) {
                StatCard(
                    icon: "dollarsign.circle.fill",
                    title: "This Month",
                    value: viewModel.totalExpensesThisMonth.formatAsCurrency(code: authViewModel.currentUser?.preferredCurrency ?? "USD"),
                    color: .appPrimary
                )
                
                StatCard(
                    icon: "person.2.fill",
                    title: "Active Groups",
                    value: "\(viewModel.activeGroupsCount)",
                    color: .appSecondary
                )
            }
            
            // Balance Card
            HStack {
                Image(systemName: "chart.bar.fill")
                    .font(.title2)
                    .foregroundColor(viewModel.totalBalance >= 0 ? .appSuccess : .appError)
                
                VStack(alignment: .leading, spacing: 4) {
                    Text("Total Balance")
                        .font(.subheadline)
                        .foregroundColor(.appTextSecondary)
                    
                    Text(viewModel.totalBalance.formatAsCurrency(code: authViewModel.currentUser?.preferredCurrency ?? "USD"))
                        .font(.title3.bold())
                        .foregroundColor(viewModel.totalBalance >= 0 ? .appSuccess : .appError)
                }
                
                Spacer()
            }
            .padding()
            .background(Color.appCardBackground)
            .cornerRadius(K.CornerRadius.large)
            .shadow(
                color: K.Shadow.subtle.color,
                radius: K.Shadow.subtle.radius,
                x: K.Shadow.subtle.x,
                y: K.Shadow.subtle.y
            )
        }
    }
    
    // MARK: - Settings Section
    
    private var settingsSection: some View {
        VStack(alignment: .leading, spacing: K.Spacing.md) {
            Text("Settings")
                .font(.title3.bold())
                .foregroundColor(.appTextPrimary)
            
            VStack(spacing: 0) {
                SettingsRow(icon: "bell.fill", title: "Notifications", color: .appWarning) {
                    showNotifications = true
                }
                Divider().padding(.leading, 60)
                
                SettingsRow(icon: "dollarsign.circle.fill", title: "Default Currency", color: .appSuccess) {
                    showCurrency = true
                }
                Divider().padding(.leading, 60)
                
                SettingsRow(icon: "moon.fill", title: "Appearance", color: .appSecondary) {
                    showAppearance = true
                }
                Divider().padding(.leading, 60)
                
                SettingsRow(icon: "lock.fill", title: "Privacy & Security", color: .appPrimary) {
                    showPrivacy = true
                }
                Divider().padding(.leading, 60)
                
                SettingsRow(icon: "envelope.fill", title: "Contact Us", color: .blue) {
                    showContactUs = true
                }
                Divider().padding(.leading, 60)
                
                SettingsRow(icon: "info.circle.fill", title: "About", color: .gray) {
                    showAbout = true
                }
            }
            .background(Color.appCardBackground)
            .cornerRadius(K.CornerRadius.large)
            .shadow(
                color: K.Shadow.subtle.color,
                radius: K.Shadow.subtle.radius,
                x: K.Shadow.subtle.x,
                y: K.Shadow.subtle.y
            )
        }
    }
    
    // MARK: - Logout Button
    
    private var logoutButton: some View {
        CustomButton(
            title: "Sign Out",
            icon: "arrow.right.square",
            style: .destructive,
            action: { showLogoutAlert = true },
            isLoading: authViewModel.isLoading
        )
        .padding(.top, K.Spacing.lg)
    }
}

// MARK: - Settings Row

struct SettingsRow: View {
    let icon: String
    let title: String
    let color: Color
    let action: () -> Void
    
    var body: some View {
        Button(action: {
            HapticFeedback.light.generate()
            action()
        }) {
            HStack(spacing: K.Spacing.md) {
                ZStack {
                    Circle()
                        .fill(color.opacity(0.2))
                        .frame(width: 40, height: 40)
                    
                    Image(systemName: icon)
                        .font(.system(size: 18))
                        .foregroundColor(color)
                }
                
                Text(title)
                    .font(.system(size: 16))
                    .foregroundColor(.appTextPrimary)
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.appTextSecondary)
            }
            .padding()
        }
    }
}

// MARK: - Edit Profile View

struct EditProfileView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var authViewModel: AuthViewModel
    
    @State private var fullName = ""
    @State private var phoneNumber = ""
    @State private var selectedCurrency = "USD"
    
    var body: some View {
        NavigationStack {
            Form {
                Section("Personal Information") {
                    TextField("Full Name", text: $fullName)
                    TextField("Phone Number", text: $phoneNumber)
                        .keyboardType(.phonePad)
                }
                
                Section("Preferences") {
                    Picker("Default Currency", selection: $selectedCurrency) {
                        ForEach(Currency.allCases, id: \.rawValue) { currency in
                            Text("\(currency.symbol) \(currency.name)")
                                .tag(currency.rawValue)
                        }
                    }
                }
            }
            .navigationTitle("Edit Profile")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        saveProfile()
                    }
                    .bold()
                }
            }
            .onAppear {
                fullName = authViewModel.currentUser?.fullName ?? ""
                phoneNumber = authViewModel.currentUser?.phoneNumber ?? ""
                selectedCurrency = authViewModel.currentUser?.preferredCurrency ?? "USD"
            }
        }
    }
    
    private func saveProfile() {
        Task {
            await authViewModel.updateProfile(
                fullName: fullName,
                phoneNumber: phoneNumber,
                preferredCurrency: selectedCurrency
            )
            dismiss()
        }
    }
}

// MARK: - Preview

struct ProfileView_Previews: PreviewProvider {
    static var previews: some View {
        ProfileView()
            .environmentObject(AuthViewModel())
    }
}
