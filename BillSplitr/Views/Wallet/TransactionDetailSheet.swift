//
//  TransactionDetailSheet.swift
//  BillSplitr
//
//  Created on 2025
//

import SwiftUI

struct TransactionDetailSheet: View {
    @Environment(\.dismiss) var dismiss
    let transaction: Transaction
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: K.Spacing.xl) {
                    // Header
                    headerSection
                    
                    // Details
                    detailsSection
                    
                    // Action Buttons
                    actionButtons
                }
                .padding()
            }
            .background(Color.appBackground.ignoresSafeArea())
            .navigationTitle("İşlem Detayı")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Kapat") {
                        dismiss()
                    }
                }
            }
        }
    }
    
    // MARK: - Header Section
    
    private var headerSection: some View {
        VStack(spacing: K.Spacing.lg) {
            // Icon
            ZStack {
                Circle()
                    .fill(Color(hex: transaction.color).opacity(0.2))
                    .frame(width: 80, height: 80)
                
                Image(systemName: transaction.icon)
                    .font(.system(size: 36))
                    .foregroundColor(Color(hex: transaction.color))
            }
            
            // Amount
            Text(transaction.formattedAmount)
                .font(.system(size: 42, weight: .bold))
                .foregroundColor(Color(hex: transaction.color))
            
            // Status Badge
            HStack(spacing: K.Spacing.xs) {
                Circle()
                    .fill(Color(hex: transaction.status.color))
                    .frame(width: 8, height: 8)
                
                Text(transaction.status.displayName)
                    .font(.subheadline)
                    .foregroundColor(Color(hex: transaction.status.color))
            }
            .padding(.horizontal, K.Spacing.md)
            .padding(.vertical, K.Spacing.sm)
            .background(Color(hex: transaction.status.color).opacity(0.1))
            .cornerRadius(K.CornerRadius.medium)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color.appCardBackground)
        .cornerRadius(K.CornerRadius.large)
    }
    
    // MARK: - Details Section
    
    private var detailsSection: some View {
        VStack(spacing: K.Spacing.sm) {
            TransactionDetailRow(
                icon: "number",
                title: "İşlem No",
                value: transaction.id.uuidString.prefix(8).uppercased(),
                copyable: true
            )
            
            Divider()
            
            TransactionDetailRow(
                icon: "calendar",
                title: "Tarih",
                value: transaction.createdAt.formatted(date: .long, time: .shortened)
            )
            
            Divider()
            
            TransactionDetailRow(
                icon: "tag",
                title: "İşlem Tipi",
                value: transaction.transactionType.displayName
            )
            
            if let description = transaction.description {
                Divider()
                
                TransactionDetailRow(
                    icon: "text.alignleft",
                    title: "Açıklama",
                    value: description
                )
            }
            
            if let paymentMethod = transaction.paymentMethod {
                Divider()
                
                TransactionDetailRow(
                    icon: "creditcard",
                    title: "Ödeme Yöntemi",
                    value: paymentMethod == "card" ? "Kredi Kartı" : paymentMethod == "wallet_balance" ? "Cüzdan Bakiyesi" : paymentMethod.capitalized
                )
            }
            
            if let completedAt = transaction.completedAt {
                Divider()
                
                TransactionDetailRow(
                    icon: "checkmark.circle",
                    title: "Tamamlanma",
                    value: completedAt.formatted(date: .long, time: .shortened)
                )
            }
        }
        .padding()
        .background(Color.appCardBackground)
        .cornerRadius(K.CornerRadius.large)
    }
    
    // MARK: - Action Buttons
    
    private var actionButtons: some View {
        VStack(spacing: K.Spacing.md) {
            Button {
                shareTransaction()
            } label: {
                Label("Paylaş", systemImage: "square.and.arrow.up")
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.appPrimary)
                    .foregroundColor(.white)
                    .cornerRadius(K.CornerRadius.medium)
            }
            
            if transaction.status == .pending {
                Button {
                    cancelTransaction()
                } label: {
                    Label("İşlemi İptal Et", systemImage: "xmark.circle")
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.appError.opacity(0.1))
                        .foregroundColor(.appError)
                        .cornerRadius(K.CornerRadius.medium)
                }
            }
        }
    }
    
    // MARK: - Helper Functions
    
    private func shareTransaction() {
        // Share functionality
        print("Sharing transaction")
    }
    
    private func cancelTransaction() {
        // Cancel transaction
        print("Canceling transaction")
    }
}

// MARK: - Transaction Detail Row

struct TransactionDetailRow: View {
    let icon: String
    let title: String
    let value: String
    var copyable: Bool = false
    
    @State private var showCopied = false
    
    var body: some View {
        HStack(spacing: K.Spacing.md) {
            // Icon
            Image(systemName: icon)
                .font(.title3)
                .foregroundColor(.appPrimary)
                .frame(width: 24)
            
            // Title & Value
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.caption)
                    .foregroundColor(.appTextSecondary)
                
                Text(value)
                    .font(.subheadline)
                    .foregroundColor(.appTextPrimary)
            }
            
            Spacer()
            
            // Copy Button
            if copyable {
                Button {
                    UIPasteboard.general.string = value
                    showCopied = true
                    HapticFeedback.success.generate()
                    
                    DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                        showCopied = false
                    }
                } label: {
                    Image(systemName: showCopied ? "checkmark" : "doc.on.doc")
                        .foregroundColor(showCopied ? .appSuccess : .appPrimary)
                }
            }
        }
        .padding(.vertical, K.Spacing.xs)
    }
}
