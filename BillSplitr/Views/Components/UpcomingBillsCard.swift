//
//  UpcomingBillsCard.swift
//  BillSplitr
//
//  Created on 2025
//

import SwiftUI

struct UpcomingBillsCard: View {
    let bills: [UpcomingBill]
    let currency: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: K.Spacing.md) {
            // Header
            HStack {
                Image(systemName: "calendar.badge.clock")
                    .font(.title3)
                    .foregroundColor(.orange)
                
                Text("Upcoming Bills")
                    .font(.headline)
                    .foregroundColor(.appTextPrimary)
                
                Spacer()
                
                if !bills.isEmpty {
                    Text("\(bills.count)")
                        .font(.caption.weight(.semibold))
                        .foregroundColor(.white)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Color.orange)
                        .cornerRadius(10)
                }
            }
            
            if bills.isEmpty {
                emptyState
            } else {
                VStack(spacing: K.Spacing.sm) {
                    ForEach(bills) { bill in
                        BillRow(bill: bill, currency: currency)
                    }
                }
            }
        }
        .padding()
        .background(Color.appCardBackground)
        .cornerRadius(K.CornerRadius.large)
        .shadow(
            color: K.Shadow.subtle.color,
            radius: K.Shadow.subtle.radius,
            x: K.Shadow.subtle.x,
            y: K.Shadow.subtle.y
        )
    }
    
    private var emptyState: some View {
        VStack(spacing: K.Spacing.sm) {
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 40))
                .foregroundColor(.appSuccess)
            
            Text("No upcoming bills")
                .font(.subheadline.weight(.semibold))
                .foregroundColor(.appTextPrimary)
            
            Text("You're all caught up!")
                .font(.caption)
                .foregroundColor(.appTextSecondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, K.Spacing.lg)
    }
}

struct BillRow: View {
    let bill: UpcomingBill
    let currency: String
    
    var body: some View {
        HStack(spacing: K.Spacing.md) {
            // Category Icon
            ZStack {
                Circle()
                    .fill(categoryColor.opacity(0.2))
                    .frame(width: 45, height: 45)
                
                Text(categoryEmoji)
                    .font(.title3)
            }
            
            // Bill Info
            VStack(alignment: .leading, spacing: 4) {
                Text(bill.description)
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(.appTextPrimary)
                    .lineLimit(1)
                
                HStack(spacing: 4) {
                    Image(systemName: "calendar")
                        .font(.caption2)
                    
                    Text(daysUntilText)
                        .font(.caption)
                    
                    if let frequency = bill.recurringFrequency {
                        Text("•")
                            .font(.caption)
                        Text(frequency.capitalized)
                            .font(.caption)
                    }
                }
                .foregroundColor(.appTextSecondary)
            }
            
            Spacer()
            
            // Amount
            VStack(alignment: .trailing, spacing: 2) {
                Text(bill.amount.formatAsCurrency(code: bill.currency))
                    .font(.subheadline.weight(.bold))
                    .foregroundColor(.appPrimary)
                
                Button {
                    // TODO: Pay action
                } label: {
                    Text("Pay")
                        .font(.caption.weight(.semibold))
                        .foregroundColor(.white)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 4)
                        .background(Color.appPrimary)
                        .cornerRadius(8)
                }
            }
        }
        .padding(K.Spacing.sm)
        .background(Color.appBackground)
        .cornerRadius(K.CornerRadius.medium)
    }
    
    private var daysUntilText: String {
        if bill.daysUntilDue == 0 {
            return "Due today"
        } else if bill.daysUntilDue == 1 {
            return "Due tomorrow"
        } else {
            return "Due in \(bill.daysUntilDue) days"
        }
    }
    
    private var categoryEmoji: String {
        ExpenseCategory(rawValue: bill.category)?.emoji ?? "📄"
    }
    
    private var categoryColor: Color {
        ExpenseCategory(rawValue: bill.category)?.color ?? .gray
    }
}
