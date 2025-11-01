//
//  AddExpenseSheet.swift
//  BillSplitr
//
//  Created on 2025
//

import SwiftUI
import Combine

struct AddExpenseSheet: View {
    @Environment(\.dismiss) var dismiss
    @StateObject private var viewModel = AddExpenseViewModel()
    @EnvironmentObject var authViewModel: AuthViewModel
    
    let group: Group
    
    @State private var amount = ""
    @State private var description = ""
    @State private var selectedCategory: ExpenseCategory = .food
    @State private var selectedDate = Date()
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: K.Spacing.xl) {
                    // Header
                    headerSection
                    
                    // Amount Input
                    amountSection
                    
                    // Description
                    descriptionSection
                    
                    // Category
                    categorySection
                    
                    // Date
                    dateSection
                    
                    // Split Info
                    splitInfoSection
                    
                    // Add Button
                    addButton
                }
                .padding()
            }
            .background(Color.appBackground.ignoresSafeArea())
            .navigationTitle("Add Expense")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
            .alert("Success", isPresented: $viewModel.showSuccess) {
                Button("OK") {
                    dismiss()
                }
            } message: {
                Text("Expense added and split among members!")
            }
            .alert("Error", isPresented: $viewModel.showError) {
                Button("OK") { }
            } message: {
                Text(viewModel.errorMessage)
            }
        }
    }
    
    // MARK: - Header Section
    
    private var headerSection: some View {
        VStack(spacing: K.Spacing.md) {
            ZStack {
                Circle()
                    .fill(Color.appPrimary.opacity(0.2))
                    .frame(width: 80, height: 80)
                
                Image(systemName: "plus.circle.fill")
                    .font(.system(size: 36))
                    .foregroundColor(.appPrimary)
            }
            
            Text("Add Group Expense")
                .font(.title2.bold())
                .foregroundColor(.appTextPrimary)
            
            Text("This expense will be split equally among all members")
                .font(.caption)
                .foregroundColor(.appTextSecondary)
                .multilineTextAlignment(.center)
        }
    }
    
    // MARK: - Amount Section
    
    private var amountSection: some View {
        VStack(alignment: .leading, spacing: K.Spacing.sm) {
            Text("Amount")
                .font(.subheadline.bold())
                .foregroundColor(.appTextPrimary)
            
            HStack {
                Text("₺")
                    .font(.title.bold())
                    .foregroundColor(.appTextPrimary)
                
                TextField("0.00", text: $amount)
                    .font(.system(size: 42, weight: .bold))
                    .keyboardType(.decimalPad)
                    .foregroundColor(.appPrimary)
            }
            .padding()
            .background(Color.appCardBackground)
            .cornerRadius(K.CornerRadius.medium)
        }
    }
    
    // MARK: - Description Section
    
    private var descriptionSection: some View {
        VStack(alignment: .leading, spacing: K.Spacing.sm) {
            Text("Description")
                .font(.subheadline.bold())
                .foregroundColor(.appTextPrimary)
            
            TextField("e.g., Dinner at restaurant", text: $description)
                .textFieldStyle(.plain)
                .padding()
                .background(Color.appCardBackground)
                .cornerRadius(K.CornerRadius.medium)
        }
    }
    
    // MARK: - Category Section
    
    private var categorySection: some View {
        VStack(alignment: .leading, spacing: K.Spacing.sm) {
            Text("Category")
                .font(.subheadline.bold())
                .foregroundColor(.appTextPrimary)
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: K.Spacing.sm) {
                    ForEach(ExpenseCategory.allCases, id: \.self) { category in
                        CategoryButton(
                            category: category,
                            isSelected: selectedCategory == category,
                            action: {
                                selectedCategory = category
                                HapticFeedback.light.generate()
                            }
                        )
                    }
                }
            }
        }
    }
    
    // MARK: - Date Section
    
    private var dateSection: some View {
        VStack(alignment: .leading, spacing: K.Spacing.sm) {
            Text("Date")
                .font(.subheadline.bold())
                .foregroundColor(.appTextPrimary)
            
            DatePicker("", selection: $selectedDate, displayedComponents: .date)
                .datePickerStyle(.compact)
                .labelsHidden()
                .padding()
                .background(Color.appCardBackground)
                .cornerRadius(K.CornerRadius.medium)
        }
    }
    
    // MARK: - Split Info Section
    
    private var splitInfoSection: some View {
        VStack(spacing: K.Spacing.sm) {
            if let amountValue = Decimal(string: amount), amountValue > 0 {
                // Note: This will show 1 member initially, but backend will split correctly
                let memberCount = max(group.members?.count ?? 1, 1)
                let splitAmount = amountValue / Decimal(memberCount)
                
                HStack {
                    Image(systemName: "person.2.fill")
                        .foregroundColor(.appPrimary)
                    
                    Text("\(memberCount) members × \(splitAmount.formatAsCurrency(code: "TRY")) each")
                        .font(.subheadline)
                        .foregroundColor(.appTextSecondary)
                }
                .padding()
                .frame(maxWidth: .infinity)
                .background(Color.appPrimary.opacity(0.1))
                .cornerRadius(K.CornerRadius.medium)
            }
        }
    }
    
    // MARK: - Add Button
    
    private var addButton: some View {
        Button {
            addExpense()
        } label: {
            if viewModel.isAdding {
                ProgressView()
                    .tint(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.appPrimary.opacity(0.7))
                    .cornerRadius(K.CornerRadius.medium)
            } else {
                Text("Add Expense")
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(canAdd ? Color.appPrimary : Color.gray)
                    .cornerRadius(K.CornerRadius.medium)
            }
        }
        .disabled(!canAdd || viewModel.isAdding)
    }
    
    // MARK: - Helper Properties
    
    private var canAdd: Bool {
        guard let amountValue = Decimal(string: amount), amountValue > 0 else {
            return false
        }
        return !description.isEmpty
    }
    
    // MARK: - Helper Functions
    
    private func addExpense() {
        guard let userId = authViewModel.currentUser?.id,
              let amountValue = Decimal(string: amount) else {
            return
        }
        
        HapticFeedback.light.generate()
        
        Task {
            let success = await viewModel.addExpense(
                groupId: group.id,
                paidBy: userId,
                amount: Double(truncating: amountValue as NSDecimalNumber),
                currency: "TRY",
                description: description,
                category: selectedCategory,
                expenseDate: selectedDate
            )
            
            if success {
                HapticFeedback.success.generate()
            }
        }
    }
}

// MARK: - Category Button

struct CategoryButton: View {
    let category: ExpenseCategory
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 6) {
                Text(category.emoji)
                    .font(.title2)
                
                Text(category.displayName)
                    .font(.caption2)
                    .foregroundColor(isSelected ? .white : .appTextSecondary)
            }
            .frame(width: 70, height: 70)
            .background(isSelected ? Color.appPrimary : Color.appCardBackground)
            .cornerRadius(12)
        }
    }
}

// MARK: - AddExpenseViewModel

@MainActor
final class AddExpenseViewModel: ObservableObject {
    @Published var isAdding = false
    @Published var showSuccess = false
    @Published var showError = false
    @Published var errorMessage = ""
    
    private let supabaseService = SupabaseService.shared
    
    func addExpense(
        groupId: UUID,
        paidBy: UUID,
        amount: Double,
        currency: String,
        description: String,
        category: ExpenseCategory,
        expenseDate: Date
    ) async -> Bool {
        isAdding = true
        
        do {
            // Add expense
            let expense = try await supabaseService.addGroupExpense(
                groupId: groupId,
                paidBy: paidBy,
                amount: amount,
                currency: currency,
                description: description,
                category: category,
                expenseDate: expenseDate
            )
            
            print("✅ Expense added: \(expense.id)")
            
            showSuccess = true
            isAdding = false
            return true
        } catch {
            errorMessage = error.localizedDescription
            showError = true
            isAdding = false
            return false
        }
    }
}
