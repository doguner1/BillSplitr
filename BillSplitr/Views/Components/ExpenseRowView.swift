//
//  ExpenseRowView.swift
//  BillSplitr
//
//  Created on 2025
//

import SwiftUI

struct ExpenseRowView: View {
    let expense: Expense
    
    var body: some View {
        HStack(spacing: K.Spacing.md) {
            // Category icon
            ZStack {
                Circle()
                    .fill(expense.category.color.opacity(0.2))
                    .frame(width: 50, height: 50)
                
                Text(expense.category.emoji)
                    .font(.title3)
            }
            
            // Expense details
            VStack(alignment: .leading, spacing: 4) {
                Text(expense.description)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.appTextPrimary)
                    .lineLimit(1)
                
                HStack(spacing: 8) {
                    Text(expense.category.displayName)
                        .font(.caption)
                        .foregroundColor(.appTextSecondary)
                    
                    Text("•")
                        .foregroundColor(.appTextSecondary)
                    
                    Text(expense.expenseDate.formatted(date: .abbreviated, time: .omitted))
                        .font(.caption)
                        .foregroundColor(.appTextSecondary)
                }
            }
            
            Spacer()
            
            // Amount
            VStack(alignment: .trailing, spacing: 4) {
                Text(expense.amount.formatAsCurrency(code: expense.currency))
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(.appTextPrimary)
                
                if let paidByUser = expense.paidByUser {
                    Text("by \(paidByUser.fullName)")
                        .font(.caption)
                        .foregroundColor(.appTextSecondary)
                        .lineLimit(1)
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
}

// MARK: - Preview

struct ExpenseRowView_Previews: PreviewProvider {
    static var previews: some View {
        ExpenseRowView(expense: .mock)
            .padding()
            .background(Color.appBackground)
    }
}
