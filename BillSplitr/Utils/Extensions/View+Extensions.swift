//
//  View+Extensions.swift
//  BillSplitr
//
//  Created on 2025
//

import SwiftUI

extension View {
    // MARK: - Card Style
    func cardStyle(backgroundColor: Color = .appCardBackground) -> some View {
        self
            .padding()
            .background(
                RoundedRectangle(cornerRadius: K.CornerRadius.large)
                    .fill(backgroundColor)
                    .shadow(
                        color: K.Shadow.subtle.color,
                        radius: K.Shadow.subtle.radius,
                        x: K.Shadow.subtle.x,
                        y: K.Shadow.subtle.y
                    )
            )
    }
    
    // MARK: - Glassmorphism Effect
    func glassmorphism(cornerRadius: CGFloat = K.CornerRadius.extraLarge) -> some View {
        self
            .background(
                ZStack {
                    RoundedRectangle(cornerRadius: cornerRadius)
                        .fill(Color.appCardBackground)
                    
                    RoundedRectangle(cornerRadius: cornerRadius)
                        .fill(
                            LinearGradient(
                                colors: [
                                    Color.appPrimary.opacity(0.3),
                                    Color.appPrimary.opacity(0.1)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                }
                .shadow(
                    color: K.Shadow.medium.color,
                    radius: K.Shadow.medium.radius,
                    x: K.Shadow.medium.x,
                    y: K.Shadow.medium.y
                )
            )
    }
    
    // MARK: - Conditional Modifier
    @ViewBuilder
    func `if`<Content: View>(_ condition: Bool, transform: (Self) -> Content) -> some View {
        if condition {
            transform(self)
        } else {
            self
        }
    }
    
    // MARK: - Keyboard Dismiss
    func hideKeyboard() {
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }
    
    // MARK: - Dismiss Keyboard on Tap
    func dismissKeyboardOnTap() -> some View {
        self.onTapGesture {
            hideKeyboard()
        }
    }
}
