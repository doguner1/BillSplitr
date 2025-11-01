//
//  AuthViewModel.swift
//  BillSplitr
//
//  Created on 2025
//

import Foundation
import SwiftUI
import Combine

@MainActor
class AuthViewModel: ObservableObject {
    @Published var currentUser: User?
    @Published var isAuthenticated = false
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    private let supabaseService = SupabaseService.shared
    
    init() {
        Task {
            await checkAuthStatus()
        }
    }
    
    // MARK: - Authentication Status
    
    func checkAuthStatus() async {
        do {
            if let user = try await supabaseService.getCurrentUser() {
                self.currentUser = user
                self.isAuthenticated = true
            } else {
                self.isAuthenticated = false
            }
        } catch {
            print("Auth check failed: \(error.localizedDescription)")
            self.isAuthenticated = false
        }
    }
    
    // MARK: - Sign In
    
    func signIn(email: String, password: String) async {
        guard validateEmail(email) else {
            errorMessage = "Please enter a valid email address"
            return
        }
        
        guard !password.isEmpty else {
            errorMessage = "Please enter your password"
            return
        }
        
        isLoading = true
        errorMessage = nil
        
        do {
            let user = try await supabaseService.signIn(email: email, password: password)
            self.currentUser = user
            self.isAuthenticated = true
            HapticFeedback.success.generate()
        } catch {
            self.errorMessage = error.localizedDescription
            HapticFeedback.error.generate()
        }
        
        isLoading = false
    }
    
    // MARK: - Sign Up
    
    func signUp(email: String, password: String, fullName: String) async {
        guard validateEmail(email) else {
            errorMessage = "Please enter a valid email address"
            return
        }
        
        guard password.count >= 8 else {
            errorMessage = "Password must be at least 8 characters"
            return
        }
        
        guard !fullName.isEmpty else {
            errorMessage = "Please enter your full name"
            return
        }
        
        isLoading = true
        errorMessage = nil
        
        do {
            let user = try await supabaseService.signUp(email: email, password: password, fullName: fullName)
            self.currentUser = user
            self.isAuthenticated = true
            HapticFeedback.success.generate()
        } catch {
            self.errorMessage = error.localizedDescription
            HapticFeedback.error.generate()
        }
        
        isLoading = false
    }
    
    // MARK: - Sign Out
    
    func signOut() async {
        isLoading = true
        
        do {
            try await supabaseService.signOut()
            self.currentUser = nil
            self.isAuthenticated = false
            HapticFeedback.success.generate()
        } catch {
            self.errorMessage = error.localizedDescription
            HapticFeedback.error.generate()
        }
        
        isLoading = false
    }
    
    // MARK: - Update Profile
    
    func updateProfile(fullName: String? = nil, phoneNumber: String? = nil, preferredCurrency: String? = nil, avatarUrl: String? = nil) async {
        guard var user = currentUser else { return }
        
        isLoading = true
        errorMessage = nil
        
        if let fullName = fullName {
            user.fullName = fullName
        }
        if let phoneNumber = phoneNumber {
            user.phoneNumber = phoneNumber
        }
        if let preferredCurrency = preferredCurrency {
            user.preferredCurrency = preferredCurrency
        }
        if let avatarUrl = avatarUrl {
            user.avatarUrl = avatarUrl
        }
        
        user.updatedAt = Date()
        
        do {
            let updatedUser = try await supabaseService.updateProfile(user: user)
            self.currentUser = updatedUser
            HapticFeedback.success.generate()
        } catch {
            self.errorMessage = error.localizedDescription
            HapticFeedback.error.generate()
        }
        
        isLoading = false
    }
    
    // MARK: - Upload Avatar
    
    func uploadAvatar(image: UIImage) async {
        isLoading = true
        errorMessage = nil
        
        do {
            let avatarUrl = try await supabaseService.uploadAvatar(image: image)
            await updateProfile(avatarUrl: avatarUrl)
        } catch {
            self.errorMessage = error.localizedDescription
            HapticFeedback.error.generate()
        }
        
        isLoading = false
    }
    
    // MARK: - Validation
    
    private func validateEmail(_ email: String) -> Bool {
        return email.isValidEmail
    }
    
    func getPasswordStrength(_ password: String) -> PasswordStrength {
        if password.isEmpty {
            return .none
        } else if password.count < 8 {
            return .weak
        } else if password.count < 12 {
            return .medium
        } else {
            return .strong
        }
    }
}

// MARK: - Password Strength

enum PasswordStrength {
    case none
    case weak
    case medium
    case strong
    
    var color: Color {
        switch self {
        case .none: return .gray
        case .weak: return .appError
        case .medium: return .appWarning
        case .strong: return .appSuccess
        }
    }
    
    var text: String {
        switch self {
        case .none: return ""
        case .weak: return "Weak"
        case .medium: return "Medium"
        case .strong: return "Strong"
        }
    }
}
