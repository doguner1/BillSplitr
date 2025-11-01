//
//  LoginView.swift
//  BillSplitr
//
//  Created on 2025
//

import SwiftUI

struct LoginView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @State private var email = ""
    @State private var password = ""
    @State private var showSignUp = false
    @FocusState private var focusedField: Field?
    
    enum Field {
        case email, password
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                // Background gradient & decorations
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
                        Spacer()
                            .frame(height: 60)
                        
                        // Logo and title
                        VStack(spacing: K.Spacing.md) {
                            // Animated logo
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
                                    .shadow(color: Color.appPrimary.opacity(0.3), radius: 20)
                                
                                Image(systemName: "dollarsign.circle.fill")
                                    .font(.system(size: 50, weight: .bold))
                                    .foregroundColor(.white)
                            }
                            
                            Text("BillSplitr")
                                .font(.system(size: 36, weight: .bold))
                                .foregroundColor(.appTextPrimary)
                            
                            Text("Split expenses with ease")
                                .font(.subheadline)
                                .foregroundColor(.appTextSecondary)
                        }
                        .padding(.bottom, K.Spacing.xl)
                        
                        // Login form
                        VStack(spacing: K.Spacing.lg) {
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
                            .submitLabel(.go)
                            .onSubmit {
                                handleLogin()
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
                            
                            // Forgot password
                            HStack {
                                Spacer()
                                Button("Forgot Password?") {
                                    // TODO: Implement forgot password
                                }
                                .font(.subheadline)
                                .foregroundColor(.appPrimary)
                            }
                            
                            // Login button
                            CustomButton(
                                title: "Sign In",
                                icon: "arrow.right",
                                style: .primary,
                                action: handleLogin,
                                isLoading: authViewModel.isLoading,
                                isDisabled: !isFormValid
                            )
                            .padding(.top, K.Spacing.md)
                        }
                        .padding(.horizontal, K.Spacing.xl)
                        
                        // Divider
                        HStack {
                            Rectangle()
                                .fill(Color.gray.opacity(0.3))
                                .frame(height: 1)
                            
                            Text("OR")
                                .font(.caption)
                                .foregroundColor(.appTextSecondary)
                                .padding(.horizontal, K.Spacing.md)
                            
                            Rectangle()
                                .fill(Color.gray.opacity(0.3))
                                .frame(height: 1)
                        }
                        .padding(.horizontal, K.Spacing.xl)
                        .padding(.vertical, K.Spacing.md)
                        
                        // Sign up link
                        HStack(spacing: 4) {
                            Text("Don't have an account?")
                                .foregroundColor(.appTextSecondary)
                            
                            Button("Sign Up") {
                                showSignUp = true
                            }
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.appPrimary)
                        }
                        
                        Spacer()
                    }
                    .padding(.vertical, K.Spacing.xl)
                    .background(
                        RoundedRectangle(cornerRadius: K.CornerRadius.extraLarge, style: .continuous)
                            .fill(Color.appCardBackground.opacity(0.92))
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
            .navigationDestination(isPresented: $showSignUp) {
                SignUpView()
            }
        }
    }
    
    private var isFormValid: Bool {
        !email.isEmpty && !password.isEmpty
    }
    
    private func handleLogin() {
        focusedField = nil
        Task {
            await authViewModel.signIn(email: email, password: password)
        }
    }
    
    private var backgroundOrbs: some View {
        ZStack {
            Circle()
                .fill(Color.appSecondary.opacity(0.18))
                .frame(width: 320, height: 320)
                .offset(x: -150, y: -230)
                .blur(radius: 40)
            
            Circle()
                .fill(Color.appPrimary.opacity(0.16))
                .frame(width: 280, height: 280)
                .offset(x: 160, y: -120)
                .blur(radius: 35)
            
            Circle()
                .fill(Color.appSuccess.opacity(0.18))
                .frame(width: 340, height: 340)
                .offset(x: 0, y: 260)
                .blur(radius: 45)
        }
    }
}

// MARK: - Preview

struct LoginView_Previews: PreviewProvider {
    static var previews: some View {
        LoginView()
            .environmentObject(AuthViewModel())
    }
}
