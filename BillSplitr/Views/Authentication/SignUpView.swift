//
//  SignUpView.swift
//  BillSplitr
//
//  Created on 2025
//

import SwiftUI

struct SignUpView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var authViewModel: AuthViewModel
    
    @State private var fullName = ""
    @State private var email = ""
    @State private var password = ""
    @State private var confirmPassword = ""
    @State private var agreedToTerms = false
    @FocusState private var focusedField: Field?
    
    enum Field {
        case fullName, email, password, confirmPassword
    }
    
    var body: some View {
        ZStack {
            // Background gradient
            LinearGradient(
                colors: [
                    Color.appBackground,
                    Color.appPrimary.opacity(0.18),
                    Color.appSecondary.opacity(0.12)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            .overlay(backgroundOrbs)
            
            ScrollView(showsIndicators: false) {
                VStack(spacing: K.Spacing.xl) {
                    // Header
                    VStack(spacing: K.Spacing.md) {
                        Text("Create Account")
                            .font(.system(size: 32, weight: .bold))
                            .foregroundColor(.appTextPrimary)
                        
                        Text("Join BillSplitr and start splitting expenses")
                            .font(.subheadline)
                            .foregroundColor(.appTextSecondary)
                            .multilineTextAlignment(.center)
                    }
                    .padding(.top, K.Spacing.xl)
                    .padding(.bottom, K.Spacing.lg)
                    
                    // Sign up form
                    VStack(spacing: K.Spacing.lg) {
                        FloatingTextField(
                            placeholder: "Full Name",
                            text: $fullName,
                            icon: "person.fill",
                            autocapitalization: .words
                        )
                        .focused($focusedField, equals: .fullName)
                        .submitLabel(.next)
                        .onSubmit {
                            focusedField = .email
                        }
                        
                        FloatingTextField(
                            placeholder: "Email",
                            text: $email,
                            icon: "envelope.fill",
                            keyboardType: .emailAddress
                        )
                        .focused($focusedField, equals: .email)
                        .submitLabel(.next)
                        .onSubmit {
                            focusedField = .password
                        }
                        
                        FloatingTextField(
                            placeholder: "Password",
                            text: $password,
                            icon: "lock.fill",
                            isSecure: true
                        )
                        .focused($focusedField, equals: .password)
                        .submitLabel(.next)
                        .onSubmit {
                            focusedField = .confirmPassword
                        }
                        
                        // Password strength indicator
                        if !password.isEmpty {
                            HStack {
                                Text("Password Strength:")
                                    .font(.caption)
                                    .foregroundColor(.appTextSecondary)
                                
                                Text(authViewModel.getPasswordStrength(password).text)
                                    .font(.caption.bold())
                                    .foregroundColor(authViewModel.getPasswordStrength(password).color)
                                
                                Spacer()
                            }
                            .padding(.horizontal)
                            .transition(.move(edge: .top).combined(with: .opacity))
                        }
                        
                        FloatingTextField(
                            placeholder: "Confirm Password",
                            text: $confirmPassword,
                            icon: "lock.fill",
                            isSecure: true
                        )
                        .focused($focusedField, equals: .confirmPassword)
                        .submitLabel(.go)
                        .onSubmit {
                            handleSignUp()
                        }
                        
                        // Password match indicator
                        if !confirmPassword.isEmpty && confirmPassword != password {
                            HStack {
                                Image(systemName: "xmark.circle.fill")
                                Text("Passwords don't match")
                                    .font(.caption)
                                Spacer()
                            }
                            .foregroundColor(.appError)
                            .padding(.horizontal)
                            .transition(.move(edge: .top).combined(with: .opacity))
                        }
                        
                        // Error message
                        if let errorMessage = authViewModel.errorMessage {
                            HStack {
                                Image(systemName: "exclamationmark.triangle.fill")
                                Text(errorMessage)
                                    .font(.caption)
                            }
                            .foregroundColor(.appError)
                            .padding(.horizontal)
                            .transition(.move(edge: .top).combined(with: .opacity))
                        }
                        
                        // Terms and conditions
                        HStack(alignment: .top, spacing: K.Spacing.md) {
                            Button(action: {
                                agreedToTerms.toggle()
                                HapticFeedback.light.generate()
                            }) {
                                Image(systemName: agreedToTerms ? "checkmark.square.fill" : "square")
                                    .font(.title3)
                                    .foregroundColor(agreedToTerms ? .appPrimary : .gray)
                            }
                            
                            VStack(alignment: .leading, spacing: 4) {
                                Text("I agree to the ")
                                    .font(.caption)
                                    .foregroundColor(.appTextSecondary)
                                + Text("Terms of Service")
                                    .font(.caption)
                                    .foregroundColor(.appPrimary)
                                    .underline()
                                + Text(" and ")
                                    .font(.caption)
                                    .foregroundColor(.appTextSecondary)
                                + Text("Privacy Policy")
                                    .font(.caption)
                                    .foregroundColor(.appPrimary)
                                    .underline()
                            }
                        }
                        .padding(.top, K.Spacing.sm)
                        
                        // Sign up button
                        CustomButton(
                            title: "Create Account",
                            icon: "person.badge.plus",
                            style: .primary,
                            action: handleSignUp,
                            isLoading: authViewModel.isLoading,
                            isDisabled: !isFormValid
                        )
                        .padding(.top, K.Spacing.md)
                    }
                    .padding(.horizontal, K.Spacing.xl)
                    
                    // Sign in link
                    HStack(spacing: 4) {
                        Text("Already have an account?")
                            .foregroundColor(.appTextSecondary)
                        
                        Button("Sign In") {
                            dismiss()
                        }
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.appPrimary)
                    }
                    .padding(.bottom, K.Spacing.xl)
                }
                .padding(.vertical, K.Spacing.xl)
                .background(
                    RoundedRectangle(cornerRadius: K.CornerRadius.extraLarge, style: .continuous)
                        .fill(Color.appCardBackground.opacity(0.94))
                        .shadow(color: Color.black.opacity(0.15), radius: 30, x: 0, y: 25)
                        .overlay(
                            RoundedRectangle(cornerRadius: K.CornerRadius.extraLarge, style: .continuous)
                                .stroke(Color.white.opacity(0.06), lineWidth: 1)
                        )
                )
                .padding(.horizontal, K.Spacing.xl)
                .padding(.bottom, K.Spacing.xl)
            }
            .dismissKeyboardOnTap()
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                Button(action: { dismiss() }) {
                    Image(systemName: "xmark")
                        .foregroundColor(.appTextPrimary)
                }
            }
        }
    }
    
    private var isFormValid: Bool {
        !fullName.isEmpty &&
        !email.isEmpty &&
        password.count >= 8 &&
        password == confirmPassword &&
        agreedToTerms
    }
    
    private func handleSignUp() {
        focusedField = nil
        Task {
            await authViewModel.signUp(email: email, password: password, fullName: fullName)
        }
    }
    
    private var backgroundOrbs: some View {
        ZStack {
            Circle()
                .fill(Color.appSecondary.opacity(0.16))
                .frame(width: 300, height: 300)
                .offset(x: -140, y: -240)
                .blur(radius: 40)
            
            Circle()
                .fill(Color.appPrimary.opacity(0.14))
                .frame(width: 260, height: 260)
                .offset(x: 150, y: -110)
                .blur(radius: 35)
            
            Circle()
                .fill(Color.appSuccess.opacity(0.18))
                .frame(width: 320, height: 320)
                .offset(x: 10, y: 260)
                .blur(radius: 45)
        }
    }
}

// MARK: - Preview

struct SignUpView_Previews: PreviewProvider {
    static var previews: some View {
        NavigationStack {
            SignUpView()
                .environmentObject(AuthViewModel())
        }
    }
}
