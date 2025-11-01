//
//  CustomButton.swift
//  BillSplitr
//
//  Created on 2025
//

import SwiftUI

struct CustomButton: View {
    let title: String
    let icon: String?
    let style: ButtonStyle
    let action: () -> Void
    var isLoading: Bool = false
    var isDisabled: Bool = false
    
    enum ButtonStyle {
        case primary
        case secondary
        case destructive
        case outline
        
        func backgroundColor(isDisabled: Bool) -> Color {
            if isDisabled {
                return Color.gray.opacity(0.3)
            }
            
            switch self {
            case .primary:
                return .appPrimary
            case .secondary:
                return .appSecondary
            case .destructive:
                return .appError
            case .outline:
                return .clear
            }
        }
        
        func foregroundColor(isDisabled: Bool) -> Color {
            if isDisabled {
                return Color.gray
            }
            
            switch self {
            case .primary, .secondary, .destructive:
                return .white
            case .outline:
                return .appPrimary
            }
        }
        
        var shadowColor: Color {
            switch self {
            case .primary:
                return Color.appPrimary.opacity(0.3)
            case .secondary:
                return Color.appSecondary.opacity(0.3)
            case .destructive:
                return Color.appError.opacity(0.3)
            case .outline:
                return .clear
            }
        }
    }
    
    var body: some View {
        Button(action: {
            if !isDisabled && !isLoading {
                HapticFeedback.light.generate()
                action()
            }
        }) {
            HStack(spacing: K.Spacing.sm) {
                if isLoading {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: style.foregroundColor(isDisabled: isDisabled)))
                } else {
                    if let icon = icon {
                        Image(systemName: icon)
                            .font(.system(size: 16, weight: .semibold))
                    }
                    Text(title)
                        .font(.system(size: 16, weight: .semibold))
                }
            }
            .frame(maxWidth: .infinity)
            .frame(height: 56)
            .background(style.backgroundColor(isDisabled: isDisabled))
            .foregroundColor(style.foregroundColor(isDisabled: isDisabled))
            .cornerRadius(K.CornerRadius.large)
            .overlay(
                RoundedRectangle(cornerRadius: K.CornerRadius.large)
                    .stroke(style == .outline ? Color.appPrimary : Color.clear, lineWidth: 2)
            )
            .shadow(
                color: isDisabled ? .clear : style.shadowColor,
                radius: 8,
                x: 0,
                y: 4
            )
        }
        .buttonStyle(ScaleButtonStyle())
        .disabled(isDisabled || isLoading)
    }
}

struct ScaleButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.95 : 1.0)
            .animation(.spring(response: K.Animations.quickResponse, dampingFraction: K.Animations.quickDamping), value: configuration.isPressed)
    }
}

// MARK: - Preview

struct CustomButton_Previews: PreviewProvider {
    static var previews: some View {
        VStack(spacing: 20) {
            CustomButton(title: "Sign In", icon: "arrow.right", style: .primary, action: {})
            CustomButton(title: "Sign Up", icon: "person.badge.plus", style: .secondary, action: {})
            CustomButton(title: "Delete", icon: "trash", style: .destructive, action: {})
            CustomButton(title: "Cancel", icon: nil, style: .outline, action: {})
            CustomButton(title: "Loading", icon: nil, style: .primary, action: {}, isLoading: true)
            CustomButton(title: "Disabled", icon: nil, style: .primary, action: {}, isDisabled: true)
        }
        .padding()
    }
}
