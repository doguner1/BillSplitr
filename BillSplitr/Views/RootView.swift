//
//  RootView.swift
//  BillSplitr
//
//  Created on 2025
//

import SwiftUI

struct RootView: View {
    @AppStorage("hasSeenOnboarding") private var hasSeenOnboarding = false
    @StateObject private var authViewModel = AuthViewModel()
    
    var body: some View {
        ZStack {
            if !hasSeenOnboarding {
                OnboardingView()
                    .environmentObject(authViewModel)
            } else if authViewModel.isAuthenticated {
                MainTabView()
                    .environmentObject(authViewModel)
            } else {
                LoginView()
                    .environmentObject(authViewModel)
            }
        }
    }
}

#Preview {
    RootView()
}
