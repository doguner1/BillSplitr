//
//  PaymentOptionsSheet.swift
//  BillSplitr
//
//  Created on 2025
//

import SwiftUI

struct PaymentOptionsSheet: View {
    @Environment(\.dismiss) var dismiss
    @State private var showQRScanner = false
    @State private var showSendMoney = false
    @State private var showRequestMoney = false
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Header
                headerSection
                
                // Payment Options
                ScrollView {
                    VStack(spacing: K.Spacing.lg) {
                        // Quick Actions
                        quickActionsSection
                        
                        // Other Options
                        otherOptionsSection
                    }
                    .padding()
                }
            }
            .background(Color.appBackground.ignoresSafeArea())
            .navigationTitle("Ödeme Yap")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Kapat") {
                        dismiss()
                    }
                }
            }
            .sheet(isPresented: $showQRScanner) {
                QRScannerView()
            }
            .sheet(isPresented: $showSendMoney) {
                Text("Send Money - Coming Soon")
            }
            .sheet(isPresented: $showRequestMoney) {
                Text("Request Money - Coming Soon")
            }
        }
    }
    
    // MARK: - Header Section
    
    private var headerSection: some View {
        VStack(spacing: K.Spacing.md) {
            // Icon
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [Color.appPrimary, Color.appSecondary],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 80, height: 80)
                
                Image(systemName: "creditcard.fill")
                    .font(.system(size: 36))
                    .foregroundColor(.white)
            }
            
            Text("Nasıl ödeme yapmak istersiniz?")
                .font(.headline)
                .foregroundColor(.appTextPrimary)
                .multilineTextAlignment(.center)
        }
        .padding()
        .frame(maxWidth: .infinity)
        .background(Color.appCardBackground)
    }
    
    // MARK: - Quick Actions Section
    
    private var quickActionsSection: some View {
        VStack(alignment: .leading, spacing: K.Spacing.md) {
            Text("Hızlı İşlemler")
                .font(.headline)
                .foregroundColor(.appTextPrimary)
            
            VStack(spacing: K.Spacing.sm) {
                PaymentOptionCard(
                    icon: "qrcode.viewfinder",
                    title: "QR Kod ile Öde",
                    subtitle: "QR kod tarayarak anında ödeme yapın",
                    color: .appPrimary,
                    action: {
                        showQRScanner = true
                    }
                )
                
                PaymentOptionCard(
                    icon: "arrow.up.circle.fill",
                    title: "Para Gönder",
                    subtitle: "Arkadaşlarınıza para gönderin",
                    color: .appSuccess,
                    action: {
                        showSendMoney = true
                    }
                )
                
                PaymentOptionCard(
                    icon: "arrow.down.circle.fill",
                    title: "Para İste",
                    subtitle: "Arkadaşlarınızdan para isteyin",
                    color: .appSecondary,
                    action: {
                        showRequestMoney = true
                    }
                )
            }
        }
    }
    
    // MARK: - Other Options Section
    
    private var otherOptionsSection: some View {
        VStack(alignment: .leading, spacing: K.Spacing.md) {
            Text("Diğer Seçenekler")
                .font(.headline)
                .foregroundColor(.appTextPrimary)
            
            VStack(spacing: K.Spacing.sm) {
                PaymentOptionCard(
                    icon: "person.2.fill",
                    title: "Grup Payı Öde",
                    subtitle: "Bekleyen grup paylarınızı ödeyin",
                    color: .purple,
                    action: {
                        // Navigate to groups
                        dismiss()
                    }
                )
                
                PaymentOptionCard(
                    icon: "building.2.fill",
                    title: "Fatura Öde",
                    subtitle: "Elektrik, su, internet faturalarınızı ödeyin",
                    color: .orange,
                    action: {
                        // Coming soon
                    }
                )
                
                PaymentOptionCard(
                    icon: "phone.fill",
                    title: "Telefon Yükle",
                    subtitle: "Cep telefonu kontör yükleyin",
                    color: .cyan,
                    action: {
                        // Coming soon
                    }
                )
            }
        }
    }
}

// MARK: - Payment Option Card

struct PaymentOptionCard: View {
    let icon: String
    let title: String
    let subtitle: String
    let color: Color
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: K.Spacing.md) {
                // Icon
                ZStack {
                    Circle()
                        .fill(color.opacity(0.2))
                        .frame(width: 50, height: 50)
                    
                    Image(systemName: icon)
                        .font(.title3)
                        .foregroundColor(color)
                }
                
                // Text
                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.subheadline.bold())
                        .foregroundColor(.appTextPrimary)
                    
                    Text(subtitle)
                        .font(.caption)
                        .foregroundColor(.appTextSecondary)
                        .lineLimit(2)
                }
                
                Spacer()
                
                // Arrow
                Image(systemName: "chevron.right")
                    .font(.subheadline)
                    .foregroundColor(.appTextSecondary)
            }
            .padding()
            .background(Color.appCardBackground)
            .cornerRadius(K.CornerRadius.medium)
        }
    }
}
