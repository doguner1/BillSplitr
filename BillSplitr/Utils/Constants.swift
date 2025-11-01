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
    // IMPORTANT: API keys must be configured in Info.plist or Xcode build settings
    // Never hardcode API keys in source code!
    // 
    // Setup Instructions:
    // 1. Add to Info.plist:
    //    <key>SUPABASE_URL</key>
    //    <string>https://your-project.supabase.co</string>
    //    <key>SUPABASE_ANON_KEY</key>
    //    <string>your-anon-key-here</string>
    //
    // 2. Or use Xcode Build Settings:
    //    Add user-defined settings: SUPABASE_URL and SUPABASE_ANON_KEY
    //
    // See SETUP.md for detailed instructions
    struct Supabase {
        static var url: String {
            guard let url = Bundle.main.object(forInfoDictionaryKey: "SUPABASE_URL") as? String,
                  !url.isEmpty else {
                fatalError("SUPABASE_URL is not configured. Please add it to Info.plist or Build Settings. See SETUP.md for instructions.")
            }
            return url
        }
        
        static var anonKey: String {
            guard let key = Bundle.main.object(forInfoDictionaryKey: "SUPABASE_ANON_KEY") as? String,
                  !key.isEmpty else {
                fatalError("SUPABASE_ANON_KEY is not configured. Please add it to Info.plist or Build Settings. See SETUP.md for instructions.")
            }
            return key
        }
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
    // Exchange Rate API key - optional, only needed for currency conversion
    struct API {
        static var exchangeRateAPIKey: String? {
            return Bundle.main.object(forInfoDictionaryKey: "EXCHANGE_RATE_API_KEY") as? String
        }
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
