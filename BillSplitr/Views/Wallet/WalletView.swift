//
//  WalletView.swift
//  BillSplitr
//
//  Created on 2025
//

import SwiftUI
import Combine

struct WalletView: View {
    @StateObject private var viewModel = WalletViewModel()
    @State private var showAddMoney = false
    @State private var showAddCard = false
    @State private var showTransactionHistory = false
    @State private var showQRScanner = false
    @State private var showPaymentOptions = false
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.appBackground.ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: K.Spacing.md) {
                        // Balance Header Card
                        balanceHeaderCard
                        
                        // Pay Button (Main Action)
                        payButton
                        
                        // Payment Cards
                        if !viewModel.paymentCards.isEmpty {
                            paymentCardsSection
                        }
                        
                        // Recent Transactions
                        recentTransactionsSection
                    }
                    .padding()
                }
            }
            .navigationTitle("Cüzdan")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        viewModel.toggleBalanceVisibility()
                    } label: {
                        Image(systemName: viewModel.balanceHidden ? "eye.slash.fill" : "eye.fill")
                            .foregroundColor(.appPrimary)
                    }
                }
            }
            .sheet(isPresented: $showAddMoney) {
                AddMoneySheet(walletViewModel: viewModel)
            }
            .sheet(isPresented: $showAddCard) {
                AddCardSheet()
                    .onDisappear {
                        Task {
                            await viewModel.fetchPaymentCards()
                        }
                    }
            }
            .sheet(isPresented: $showTransactionHistory) {
                TransactionHistoryView()
            }
            .sheet(isPresented: $showQRScanner) {
                QRScannerView()
            }
            .sheet(isPresented: $showPaymentOptions) {
                PaymentOptionsSheet()
            }
            .task {
                await viewModel.refreshAll()
            }
            .refreshable {
                await viewModel.refreshAll()
            }
            .alert("Hata", isPresented: $viewModel.showError) {
                Button("Tamam") { }
            } message: {
                Text(viewModel.errorMessage ?? "Bir hata oluştu")
            }
        }
    }
    
    // MARK: - Balance Header Card
    
    private var balanceHeaderCard: some View {
        HStack {
            // Balance Info
            VStack(alignment: .leading, spacing: 4) {
                Text("Bakiye")
                    .font(.caption)
                    .foregroundColor(.white.opacity(0.7))
                
                if viewModel.balanceHidden {
                    Text("••••••")
                        .font(.system(size: 28, weight: .bold))
                        .foregroundColor(.white)
                } else {
                    Text(viewModel.wallet?.formattedBalance ?? "₺0,00")
                        .font(.system(size: 28, weight: .bold))
                        .foregroundColor(.white)
                }
            }
            
            Spacer()
            
            // Quick Actions
            HStack(spacing: 8) {
                Button {
                    showAddMoney = true
                } label: {
                    Image(systemName: "plus.circle.fill")
                        .font(.title2)
                        .foregroundColor(.white)
                }
                
                Button {
                    showTransactionHistory = true
                } label: {
                    Image(systemName: "clock.fill")
                        .font(.title2)
                        .foregroundColor(.white.opacity(0.8))
                }
            }
        }
        .padding()
        .background(
            LinearGradient(
                colors: [Color.appPrimary, Color.appSecondary],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .cornerRadius(16)
        .shadow(color: Color.appPrimary.opacity(0.3), radius: 10, x: 0, y: 5)
    }
    
    // MARK: - Pay Button
    
    private var payButton: some View {
        HStack(spacing: 12) {
            // Main Pay Button
            Button {
                showPaymentOptions = true
                HapticFeedback.medium.generate()
            } label: {
                HStack {
                    Image(systemName: "qrcode.viewfinder")
                        .font(.title3)
                    
                    Text("ÖDE")
                        .font(.headline)
                        .tracking(0.5)
                }
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(
                    LinearGradient(
                        colors: [Color(hex: "#10B981"), Color(hex: "#059669")],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .cornerRadius(12)
            }
            
            // Quick Actions
            Button {
                showAddMoney = true
            } label: {
                VStack(spacing: 4) {
                    Image(systemName: "plus.circle.fill")
                        .font(.title3)
                    Text("Yükle")
                        .font(.caption2)
                }
                .foregroundColor(.appPrimary)
                .frame(width: 70)
                .padding(.vertical, 10)
                .background(Color.appPrimary.opacity(0.1))
                .cornerRadius(12)
            }
            
            Button {
                // Transfer
            } label: {
                VStack(spacing: 4) {
                    Image(systemName: "arrow.left.arrow.right")
                        .font(.title3)
                    Text("Transfer")
                        .font(.caption2)
                }
                .foregroundColor(.appSecondary)
                .frame(width: 70)
                .padding(.vertical, 10)
                .background(Color.appSecondary.opacity(0.1))
                .cornerRadius(12)
            }
        }
    }
    
    // MARK: - Payment Cards Section
    
    private var paymentCardsSection: some View {
        VStack(alignment: .leading, spacing: K.Spacing.md) {
            HStack {
                Text("Kartlarım")
                    .font(.title3.bold())
                    .foregroundColor(.appTextPrimary)
                
                Spacer()
                
                Button {
                    showAddCard = true
                } label: {
                    Image(systemName: "plus.circle.fill")
                        .font(.title3)
                        .foregroundColor(.appPrimary)
                }
            }
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: K.Spacing.md) {
                    ForEach(viewModel.paymentCards) { card in
                        PaymentCardView(card: card)
                            .frame(width: 300, height: 180)
                            .contextMenu {
                                if !card.isDefault {
                                    Button {
                                        Task {
                                            await viewModel.setDefaultCard(cardId: card.id)
                                        }
                                    } label: {
                                        Label("Varsayılan Yap", systemImage: "star.fill")
                                    }
                                }
                                
                                Button(role: .destructive) {
                                    Task {
                                        await viewModel.deleteCard(cardId: card.id)
                                    }
                                } label: {
                                    Label("Kartı Sil", systemImage: "trash")
                                }
                            }
                    }
                }
            }
        }
    }
    
    // MARK: - Recent Transactions
    
    private var recentTransactionsSection: some View {
        VStack(alignment: .leading, spacing: K.Spacing.md) {
            HStack {
                Text("Son İşlemler")
                    .font(.title3.bold())
                    .foregroundColor(.appTextPrimary)
                
                Spacer()
                
                Button("Tümünü Gör") {
                    showTransactionHistory = true
                }
                .font(.subheadline)
                .foregroundColor(.appPrimary)
            }
            
            if viewModel.isLoadingTransactions {
                ProgressView()
                    .frame(maxWidth: .infinity)
                    .padding()
            } else if viewModel.transactions.isEmpty {
                VStack(spacing: K.Spacing.md) {
                    Image(systemName: "tray")
                        .font(.system(size: 48))
                        .foregroundColor(.appTextSecondary)
                    
                    Text("Henüz işlem yapılmadı")
                        .font(.subheadline)
                        .foregroundColor(.appTextSecondary)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, K.Spacing.xl)
            } else {
                VStack(spacing: K.Spacing.sm) {
                    ForEach(viewModel.getRecentTransactions()) { transaction in
                        TransactionRow(transaction: transaction)
                    }
                }
            }
        }
        .padding()
        .background(Color.appCardBackground)
        .cornerRadius(K.CornerRadius.large)
    }
}

// MARK: - Payment Card View

struct PaymentCardView: View {
    let card: PaymentCard
    
    var body: some View {
        ZStack(alignment: .topTrailing) {
            // Card Background
            RoundedRectangle(cornerRadius: K.CornerRadius.large)
                .fill(
                    LinearGradient(
                        colors: [Color(hex: card.cardColor), Color(hex: card.cardColor).opacity(0.7)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
            
            VStack(alignment: .leading, spacing: K.Spacing.md) {
                // Card Type & Default Badge
                HStack {
                    if let cardType = card.cardType {
                        Image(systemName: cardType.logo)
                            .font(.title2)
                            .foregroundColor(.white)
                    }
                    
                    Spacer()
                    
                    if card.isDefault {
                        Text("Varsayılan")
                            .font(.caption.bold())
                            .foregroundColor(.white)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(Color.white.opacity(0.3))
                            .cornerRadius(K.CornerRadius.small)
                    }
                }
                
                Spacer()
                
                // Card Number
                Text(card.cardNumberMasked)
                    .font(.title3.bold())
                    .foregroundColor(.white)
                    .tracking(2)
                
                // Card Holder & Expiry
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("KART SAHİBİ")
                            .font(.caption2)
                            .foregroundColor(.white.opacity(0.7))
                        
                        Text(card.cardHolderName)
                            .font(.subheadline.bold())
                            .foregroundColor(.white)
                    }
                    
                    Spacer()
                    
                    VStack(alignment: .trailing, spacing: 4) {
                        Text("SON KULLANMA")
                            .font(.caption2)
                            .foregroundColor(.white.opacity(0.7))
                        
                        Text(card.formattedExpiry)
                            .font(.subheadline.bold())
                            .foregroundColor(.white)
                    }
                }
            }
            .padding(K.Spacing.lg)
        }
        .shadow(
            color: Color(hex: card.cardColor).opacity(0.3),
            radius: 10,
            x: 0,
            y: 5
        )
    }
}

// MARK: - Transaction Row

struct TransactionRow: View {
    let transaction: Transaction
    
    var body: some View {
        HStack(spacing: K.Spacing.md) {
            // Icon
            Image(systemName: transaction.icon)
                .font(.title3)
                .foregroundColor(Color(hex: transaction.color))
                .frame(width: 40, height: 40)
                .background(Color(hex: transaction.color).opacity(0.1))
                .cornerRadius(K.CornerRadius.small)
            
            // Description & Date
            VStack(alignment: .leading, spacing: 4) {
                Text(transaction.description ?? transaction.transactionType.displayName)
                    .font(.subheadline.bold())
                    .foregroundColor(.appTextPrimary)
                
                Text(transaction.createdAt.formatted(date: .abbreviated, time: .shortened))
                    .font(.caption)
                    .foregroundColor(.appTextSecondary)
            }
            
            Spacer()
            
            // Amount
            Text(transaction.formattedAmount)
                .font(.subheadline.bold())
                .foregroundColor(Color(hex: transaction.color))
        }
        .padding(.vertical, K.Spacing.sm)
    }
}
