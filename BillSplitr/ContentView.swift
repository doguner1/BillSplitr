//
//  ContentView.swift
//  BillSplitr
//
//  Created by qwerty on 18.10.2025.
//

import SwiftUI

struct ContentView: View {
    var body: some View {
        ZStack {
            // Background gradient
            LinearGradient(
                colors: [
                    Color.blue.opacity(0.1),
                    Color.white,
                    Color.purple.opacity(0.1)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            VStack(spacing: 30) {
                Spacer()
                
                // Logo
                ZStack {
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [Color.blue, Color.purple],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 120, height: 120)
                        .shadow(color: Color.blue.opacity(0.3), radius: 20)
                    
                    Image(systemName: "dollarsign.circle.fill")
                        .font(.system(size: 60, weight: .bold))
                        .foregroundColor(.white)
                }
                
                // Title
                VStack(spacing: 10) {
                    Text("BillSplitr")
                        .font(.system(size: 42, weight: .bold))
                        .foregroundColor(.primary)
                    
                    Text("Split expenses with ease")
                        .font(.title3)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                // Status
                VStack(spacing: 15) {
                    ProgressView()
                        .scaleEffect(1.5)
                    
                    Text("Setting up...")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    
                    Text("Phase 1-7 Complete ✓")
                        .font(.caption)
                        .foregroundColor(.green)
                        .padding(.horizontal, 20)
                        .padding(.vertical, 8)
                        .background(Color.green.opacity(0.1))
                        .cornerRadius(20)
                }
                
                Spacer()
                
                // Info
                Text("Configure Supabase to continue")
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .padding(.bottom, 30)
            }
            .padding()
        }
    }
}

#Preview {
    ContentView()
}
