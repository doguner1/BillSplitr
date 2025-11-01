//
//  MainTabView.swift
//  BillSplitr
//
//  Created on 2025
//

import SwiftUI

struct MainTabView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @State private var selectedTab = 0
    
    var body: some View {
        TabView(selection: $selectedTab) {
            HomeView()
                .tabItem {
                    Label("Ana Sayfa", systemImage: "house.fill")
                }
                .tag(0)
            
            GroupsView()
                .tabItem {
                    Label("Gruplar", systemImage: "person.2.fill")
                }
                .tag(1)
            
            WalletView()
                .tabItem {
                    Label("Cüzdan", systemImage: "creditcard.fill")
                }
                .tag(2)
            
            ActivityView()
                .tabItem {
                    Label("Aktivite", systemImage: "clock.fill")
                }
                .tag(3)
            
            ProfileView()
                .tabItem {
                    Label("Profil", systemImage: "person.circle.fill")
                }
                .tag(4)
        }
        .accentColor(.appPrimary)
    }
}

// MARK: - Preview

struct MainTabView_Previews: PreviewProvider {
    static var previews: some View {
        MainTabView()
            .environmentObject(AuthViewModel())
    }
}
