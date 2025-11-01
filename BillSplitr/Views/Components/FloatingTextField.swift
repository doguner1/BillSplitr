//
//  FloatingTextField.swift
//  BillSplitr
//
//  Created on 2025
//

import SwiftUI

struct FloatingTextField: View {
    let placeholder: String
    @Binding var text: String
    let icon: String?
    var keyboardType: UIKeyboardType = .default
    var isSecure: Bool = false
    var autocapitalization: TextInputAutocapitalization = .never
    
    @FocusState private var isFocused: Bool
    @State private var isPasswordVisible: Bool = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: K.Spacing.sm) {
            // Floating label
            if !text.isEmpty || isFocused {
                Text(placeholder)
                    .font(.caption)
                    .foregroundColor(isFocused ? .appPrimary : .appTextSecondary)
                    .transition(.move(edge: .top).combined(with: .opacity))
            }
            
            HStack(spacing: K.Spacing.md) {
                // Icon
                if let icon = icon {
                    Image(systemName: icon)
                        .font(.system(size: 20))
                        .foregroundColor(isFocused ? .appPrimary : .appTextSecondary)
                        .frame(width: 24)
                }
                
                // Text field
                if isSecure && !isPasswordVisible {
                    SecureField(text.isEmpty && !isFocused ? placeholder : "", text: $text)
                        .focused($isFocused)
                        .keyboardType(keyboardType)
                        .textInputAutocapitalization(autocapitalization)
                } else {
                    TextField(text.isEmpty && !isFocused ? placeholder : "", text: $text)
                        .focused($isFocused)
                        .keyboardType(keyboardType)
                        .textInputAutocapitalization(autocapitalization)
                }
                
                // Password visibility toggle
                if isSecure {
                    Button(action: {
                        isPasswordVisible.toggle()
                        HapticFeedback.light.generate()
                    }) {
                        Image(systemName: isPasswordVisible ? "eye.slash.fill" : "eye.fill")
                            .font(.system(size: 16))
                            .foregroundColor(.appTextSecondary)
                    }
                }
            }
            .padding()
            .background(
                RoundedRectangle(cornerRadius: K.CornerRadius.medium)
                    .fill(Color.appCardBackground)
            )
            .overlay(
                RoundedRectangle(cornerRadius: K.CornerRadius.medium)
                    .stroke(isFocused ? Color.appPrimary : Color.gray.opacity(0.3), lineWidth: 2)
            )
        }
        .animation(.spring(response: K.Animations.quickResponse, dampingFraction: K.Animations.quickDamping), value: isFocused)
        .animation(.spring(response: K.Animations.quickResponse, dampingFraction: K.Animations.quickDamping), value: text.isEmpty)
    }
}

// MARK: - Preview

struct FloatingTextField_Previews: PreviewProvider {
    static var previews: some View {
        VStack(spacing: 20) {
            FloatingTextField(
                placeholder: "Email",
                text: .constant(""),
                icon: "envelope.fill",
                keyboardType: .emailAddress
            )
            
            FloatingTextField(
                placeholder: "Password",
                text: .constant(""),
                icon: "lock.fill",
                isSecure: true
            )
            
            FloatingTextField(
                placeholder: "Full Name",
                text: .constant("John Doe"),
                icon: "person.fill",
                autocapitalization: .words
            )
        }
        .padding()
    }
}
