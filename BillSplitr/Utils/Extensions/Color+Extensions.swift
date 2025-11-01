//
//  Color+Extensions.swift
//  BillSplitr
//
//  Created on 2025
//

import SwiftUI

extension Color {
    // MARK: - Light Mode Colors
    static let primaryLight = Color(hex: "#5B7FFF")
    static let secondaryLight = Color(hex: "#7C3AED")
    static let successLight = Color(hex: "#10B981")
    static let warningLight = Color(hex: "#F59E0B")
    static let errorLight = Color(hex: "#EF4444")
    static let backgroundLight = Color(hex: "#F9FAFB")
    static let cardBackgroundLight = Color(hex: "#FFFFFF")
    static let textPrimaryLight = Color(hex: "#1F2937")
    static let textSecondaryLight = Color(hex: "#6B7280")
    
    // MARK: - Dark Mode Colors
    static let primaryDark = Color(hex: "#6B8AFF")
    static let secondaryDark = Color(hex: "#9061F9")
    static let successDark = Color(hex: "#34D399")
    static let warningDark = Color(hex: "#FBBF24")
    static let errorDark = Color(hex: "#F87171")
    static let backgroundDark = Color(hex: "#0F172A")
    static let cardBackgroundDark = Color(hex: "#1E293B")
    static let textPrimaryDark = Color(hex: "#F1F5F9")
    static let textSecondaryDark = Color(hex: "#94A3B8")
    
    // MARK: - Adaptive Colors
    static var appPrimary: Color {
        adaptiveColor(light: primaryLight, dark: primaryDark)
    }
    
    static var appSecondary: Color {
        adaptiveColor(light: secondaryLight, dark: secondaryDark)
    }
    
    static var appSuccess: Color {
        adaptiveColor(light: successLight, dark: successDark)
    }
    
    static var appWarning: Color {
        adaptiveColor(light: warningLight, dark: warningDark)
    }
    
    static var appError: Color {
        adaptiveColor(light: errorLight, dark: errorDark)
    }
    
    static var appBackground: Color {
        adaptiveColor(light: backgroundLight, dark: backgroundDark)
    }
    
    static var appCardBackground: Color {
        adaptiveColor(light: cardBackgroundLight, dark: cardBackgroundDark)
    }
    
    static var appTextPrimary: Color {
        adaptiveColor(light: textPrimaryLight, dark: textPrimaryDark)
    }
    
    static var appTextSecondary: Color {
        adaptiveColor(light: textSecondaryLight, dark: textSecondaryDark)
    }
    
    private static func adaptiveColor(light: Color, dark: Color) -> Color {
        Color(UIColor { traitCollection in
            traitCollection.userInterfaceStyle == .dark ? UIColor(dark) : UIColor(light)
        })
    }
    
    // MARK: - Hex Initializer
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }
        
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue:  Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}
