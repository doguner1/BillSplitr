//
//  QuickActionsSheet.swift
//  BillSplitr
//
//  Created on 2025
//

import SwiftUI

struct QuickActionsSheet: View {
    @Environment(\.dismiss) var dismiss
    @Binding var showAddExpense: Bool
    @Binding var showScanReceipt: Bool
    @State private var showRequestMoney = false
    @State private var showReports = false
    @State private var showReminder = false
    @State private var showConverter = false
    
    let columns = [
        GridItem(.flexible()),
        GridItem(.flexible())
    ]
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: K.Spacing.lg) {
                    // Header
                    VStack(spacing: K.Spacing.sm) {
                        Image(systemName: "bolt.circle.fill")
                            .font(.system(size: 50))
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [.appPrimary, .appSecondary],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                        
                        Text("Quick Actions")
                            .font(.title2.bold())
                            .foregroundColor(.appTextPrimary)
                        
                        Text("Choose an action to perform")
                            .font(.subheadline)
                            .foregroundColor(.appTextSecondary)
                    }
                    .padding(.top, K.Spacing.lg)
                    
                    // Actions Grid
                    LazyVGrid(columns: columns, spacing: K.Spacing.md) {
                        QuickActionButton(
                            icon: "camera.fill",
                            title: "Scan Receipt",
                            color: .appPrimary
                        ) {
                            dismiss()
                            showScanReceipt = true
                        }
                        
                        QuickActionButton(
                            icon: "plus.circle.fill",
                            title: "Add Expense",
                            color: .appSecondary
                        ) {
                            dismiss()
                            showAddExpense = true
                        }
                        
                        QuickActionButton(
                            icon: "arrow.down.circle.fill",
                            title: "Request Money",
                            color: .appSuccess
                        ) {
                            showRequestMoney = true
                        }
                        
                        QuickActionButton(
                            icon: "chart.bar.fill",
                            title: "View Reports",
                            color: .orange
                        ) {
                            showReports = true
                        }
                        
                        QuickActionButton(
                            icon: "bell.fill",
                            title: "Set Reminder",
                            color: .purple
                        ) {
                            showReminder = true
                        }
                        
                        QuickActionButton(
                            icon: "dollarsign.circle.fill",
                            title: "Currency Convert",
                            color: .cyan
                        ) {
                            showConverter = true
                        }
                    }
                    .padding(.horizontal)
                }
                .padding(.bottom, K.Spacing.xl)
            }
            .background(Color.appBackground)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.title3)
                            .foregroundColor(.appTextSecondary)
                    }
                }
            }
            .sheet(isPresented: $showRequestMoney) {
                RequestMoneySheet()
            }
            .sheet(isPresented: $showReports) {
                ReportsPlaceholderView()
            }
            .sheet(isPresented: $showReminder) {
                ReminderSheet()
            }
            .sheet(isPresented: $showConverter) {
                CurrencyConverterSheet()
            }
        }
    }
}

struct QuickActionButton: View {
    let icon: String
    let title: String
    let color: Color
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: K.Spacing.md) {
                ZStack {
                    Circle()
                        .fill(color.opacity(0.15))
                        .frame(width: 70, height: 70)
                    
                    Image(systemName: icon)
                        .font(.system(size: 30))
                        .foregroundColor(color)
                }
                
                Text(title)
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(.appTextPrimary)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 140)
            .background(Color.appCardBackground)
            .cornerRadius(K.CornerRadius.large)
            .shadow(
                color: K.Shadow.subtle.color,
                radius: K.Shadow.subtle.radius,
                x: K.Shadow.subtle.x,
                y: K.Shadow.subtle.y
            )
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Placeholder Views

struct RequestMoneySheet: View {
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationStack {
            VStack(spacing: K.Spacing.xl) {
                Image(systemName: "arrow.down.circle.fill")
                    .font(.system(size: 80))
                    .foregroundColor(.appSuccess)
                
                Text("Request Money")
                    .font(.title2.bold())
                
                Text("This feature is coming soon!")
                    .font(.subheadline)
                    .foregroundColor(.appTextSecondary)
                    .multilineTextAlignment(.center)
            }
            .padding()
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}

struct ReportsPlaceholderView: View {
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationStack {
            VStack(spacing: K.Spacing.xl) {
                Image(systemName: "chart.bar.fill")
                    .font(.system(size: 80))
                    .foregroundColor(.orange)
                
                Text("Reports & Analytics")
                    .font(.title2.bold())
                
                Text("Detailed reports coming soon!")
                    .font(.subheadline)
                    .foregroundColor(.appTextSecondary)
                    .multilineTextAlignment(.center)
            }
            .padding()
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}

struct ReminderSheet: View {
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationStack {
            VStack(spacing: K.Spacing.xl) {
                Image(systemName: "bell.fill")
                    .font(.system(size: 80))
                    .foregroundColor(.purple)
                
                Text("Set Reminder")
                    .font(.title2.bold())
                
                Text("Payment reminders coming soon!")
                    .font(.subheadline)
                    .foregroundColor(.appTextSecondary)
                    .multilineTextAlignment(.center)
            }
            .padding()
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}

struct CurrencyConverterSheet: View {
    @Environment(\.dismiss) var dismiss
    @State private var amount = ""
    @State private var fromCurrency = "USD"
    @State private var toCurrency = "TRY"
    
    let currencies = ["USD", "EUR", "GBP", "TRY", "JPY", "CAD", "AUD"]
    
    var body: some View {
        NavigationStack {
            Form {
                Section("Amount") {
                    TextField("Enter amount", text: $amount)
                        .keyboardType(.decimalPad)
                }
                
                Section("From") {
                    Picker("Currency", selection: $fromCurrency) {
                        ForEach(currencies, id: \.self) { currency in
                            Text(currency).tag(currency)
                        }
                    }
                }
                
                Section("To") {
                    Picker("Currency", selection: $toCurrency) {
                        ForEach(currencies, id: \.self) { currency in
                            Text(currency).tag(currency)
                        }
                    }
                }
                
                Section("Result") {
                    HStack {
                        Text("Converted Amount")
                        Spacer()
                        Text("Coming Soon")
                            .foregroundColor(.appTextSecondary)
                    }
                }
            }
            .navigationTitle("Currency Converter")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}
