//
//  Constants.swift
//  BillSplitr
//
//  Created on 2025
//

import Foundation
import SwiftUI

struct K {
    // MARK: - Supabase Configuration
    // IMPORTANT: Replace these with your own Supabase credentials
    // Get your credentials from: https://app.supabase.com
    struct Supabase {
        static let url = Bundle.main.object(forInfoDictionaryKey: "SUPABASE_URL") as? String ?? "YOUR_SUPABASE_URL_HERE"
        static let anonKey = Bundle.main.object(forInfoDictionaryKey: "SUPABASE_ANON_KEY") as? String ?? "YOUR_SUPABASE_ANON_KEY_HERE"
        
        // Alternative: Use environment variables
        // Add these to your Info.plist or use Xcode build settings:
        // SUPABASE_URL = $(SUPABASE_URL)
        // SUPABASE_ANON_KEY = $(SUPABASE_ANON_KEY)
    }
    
    // MARK: - Animation Constants
    struct Animations {
        static let springResponse: Double = 0.35
        static let springDamping: Double = 0.8
        static let quickResponse: Double = 0.3
        static let quickDamping: Double = 0.7
        static let smoothResponse: Double = 0.5
        static let smoothDamping: Double = 0.9
        static let bouncyResponse: Double = 0.4
        static let bouncyDamping: Double = 0.6
    }
    
    // MARK: - Spacing Scale
    struct Spacing {
        static let xs: CGFloat = 4
        static let sm: CGFloat = 8
        static let md: CGFloat = 16
        static let lg: CGFloat = 24
        static let xl: CGFloat = 32
        static let xxl: CGFloat = 48
    }
    
    // MARK: - Corner Radius
    struct CornerRadius {
        static let small: CGFloat = 8
        static let medium: CGFloat = 12
        static let large: CGFloat = 16
        static let extraLarge: CGFloat = 20
        static let full: CGFloat = 999
    }
    
    // MARK: - Shadow Styles
    struct Shadow {
        static let subtle = (color: Color.black.opacity(0.05), radius: CGFloat(8), x: CGFloat(0), y: CGFloat(2))
        static let medium = (color: Color.black.opacity(0.1), radius: CGFloat(12), x: CGFloat(0), y: CGFloat(4))
        static let high = (color: Color.black.opacity(0.15), radius: CGFloat(20), x: CGFloat(0), y: CGFloat(8))
    }
    
    // MARK: - Icon Sizes
    struct IconSize {
        static let small: CGFloat = 20
        static let normal: CGFloat = 24
        static let large: CGFloat = 32
    }
    
    // MARK: - API Keys
    struct API {
        static let exchangeRateAPIKey = "YOUR_EXCHANGE_RATE_API_KEY"
    }
    
    // MARK: - App Configuration
    struct App {
        static let freeGroupLimit = 3
        static let freeGroupMemberLimit = 10
        static let premiumGroupMemberLimit = 50
    }
    
    // MARK: - Product IDs
    struct Products {
        static let premiumMonthly = "com.billsplitr.premium.monthly"
        static let premiumYearly = "com.billsplitr.premium.yearly"
    }
}
