//
//  TransactionHistoryView.swift
//  BillSplitr
//
//  Created on 2025
//

import SwiftUI
import Combine

struct TransactionHistoryView: View {
    @Environment(\.dismiss) var dismiss
    @StateObject private var viewModel = TransactionHistoryViewModel()
    @State private var selectedTransaction: Transaction?
    @State private var showFilterSheet = false
    @State private var showExportOptions = false
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.appBackground.ignoresSafeArea()
                
                VStack(spacing: 0) {
                    // Statistics Card
                    statisticsCard
                    
                    // Filter Bar
                    filterBar
                    
                    // Transactions List
                    transactionsList
                }
            }
            .navigationTitle("İşlem Geçmişi")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Kapat") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showExportOptions = true
                    } label: {
                        Image(systemName: "square.and.arrow.up")
                    }
                }
            }
            .sheet(isPresented: $showFilterSheet) {
                FilterSheet(viewModel: viewModel)
            }
            .sheet(item: $selectedTransaction) { transaction in
                TransactionDetailSheet(transaction: transaction)
            }
            .confirmationDialog("Dışa Aktar", isPresented: $showExportOptions) {
                Button("CSV Olarak Dışa Aktar") {
                    viewModel.exportAsCSV()
                }
                Button("PDF Olarak Dışa Aktar") {
                    viewModel.exportAsPDF()
                }
                Button("İptal", role: .cancel) { }
            }
            .task {
                await viewModel.loadTransactions()
            }
            .refreshable {
                await viewModel.loadTransactions()
            }
        }
    }
    
    // MARK: - Statistics Card
    
    private var statisticsCard: some View {
        VStack(spacing: K.Spacing.md) {
            HStack(spacing: K.Spacing.lg) {
                TransactionStatBox(
                    title: "Bu Ay",
                    value: viewModel.thisMonthTotal.formatAsCurrency(code: "TRY"),
                    color: .appPrimary
                )
                
                TransactionStatBox(
                    title: "Toplam",
                    value: "\(viewModel.totalCount)",
                    color: .appSecondary
                )
                
                TransactionStatBox(
                    title: "Ortalama",
                    value: viewModel.averageAmount.formatAsCurrency(code: "TRY"),
                    color: .appSuccess
                )
            }
        }
        .padding()
        .background(Color.appCardBackground)
    }
    
    // MARK: - Filter Bar
    
    private var filterBar: some View {
        HStack(spacing: K.Spacing.md) {
            // Filter Button
            Button {
                showFilterSheet = true
            } label: {
                HStack(spacing: K.Spacing.xs) {
                    Image(systemName: "line.3.horizontal.decrease.circle")
                    Text(viewModel.activeFilterText)
                        .font(.subheadline)
                }
                .foregroundColor(.appPrimary)
                .padding(.horizontal, K.Spacing.md)
                .padding(.vertical, K.Spacing.sm)
                .background(Color.appPrimary.opacity(0.1))
                .cornerRadius(K.CornerRadius.medium)
            }
            
            Spacer()
            
            // Sort Button
            Menu {
                Button {
                    viewModel.sortBy = .date
                    viewModel.sortAscending.toggle()
                } label: {
                    Label("Tarihe Göre", systemImage: viewModel.sortBy == .date ? "checkmark" : "")
                }
                
                Button {
                    viewModel.sortBy = .amount
                    viewModel.sortAscending.toggle()
                } label: {
                    Label("Tutara Göre", systemImage: viewModel.sortBy == .amount ? "checkmark" : "")
                }
            } label: {
                HStack(spacing: K.Spacing.xs) {
                    Image(systemName: "arrow.up.arrow.down")
                    Text("Sırala")
                        .font(.subheadline)
                }
                .foregroundColor(.appTextPrimary)
                .padding(.horizontal, K.Spacing.md)
                .padding(.vertical, K.Spacing.sm)
                .background(Color.appCardBackground)
                .cornerRadius(K.CornerRadius.medium)
            }
        }
        .padding(.horizontal)
        .padding(.vertical, K.Spacing.sm)
        .background(Color.appBackground)
    }
    
    // MARK: - Transactions List
    
    private var transactionsList: some View {
        ScrollView {
            LazyVStack(spacing: K.Spacing.md, pinnedViews: [.sectionHeaders]) {
                ForEach(viewModel.groupedTransactions.keys.sorted(by: >), id: \.self) { date in
                    Section {
                        ForEach(viewModel.groupedTransactions[date] ?? []) { transaction in
                            TransactionRow(transaction: transaction)
                                .onTapGesture {
                                    selectedTransaction = transaction
                                }
                                .contextMenu {
                                    Button {
                                        viewModel.shareTransaction(transaction)
                                    } label: {
                                        Label("Paylaş", systemImage: "square.and.arrow.up")
                                    }
                                }
                        }
                    } header: {
                        Text(formatSectionDate(date))
                            .font(.subheadline.bold())
                            .foregroundColor(.appTextSecondary)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.horizontal)
                            .padding(.vertical, K.Spacing.sm)
                            .background(Color.appBackground)
                    }
                }
            }
            .padding()
        }
    }
    
    // MARK: - Helper Functions
    
    private func formatSectionDate(_ date: Date) -> String {
        let calendar = Calendar.current
        if calendar.isDateInToday(date) {
            return "Bugün"
        } else if calendar.isDateInYesterday(date) {
            return "Dün"
        } else if calendar.isDate(date, equalTo: Date(), toGranularity: .weekOfYear) {
            return "Bu Hafta"
        } else if calendar.isDate(date, equalTo: Date(), toGranularity: .month) {
            return "Bu Ay"
        } else {
            let formatter = DateFormatter()
            formatter.dateFormat = "MMMM yyyy"
            formatter.locale = Locale(identifier: "tr_TR")
            return formatter.string(from: date)
        }
    }
}

// MARK: - Transaction Stat Box

struct TransactionStatBox: View {
    let title: String
    let value: String
    let color: Color
    
    var body: some View {
        VStack(spacing: K.Spacing.xs) {
            Text(title)
                .font(.caption)
                .foregroundColor(.appTextSecondary)
            
            Text(value)
                .font(.subheadline.bold())
                .foregroundColor(color)
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Filter Sheet

struct FilterSheet: View {
    @Environment(\.dismiss) var dismiss
    @ObservedObject var viewModel: TransactionHistoryViewModel
    
    var body: some View {
        NavigationStack {
            Form {
                Section("İşlem Tipi") {
                    ForEach(TransactionType.allCases, id: \.self) { type in
                        Button {
                            if viewModel.selectedTypes.contains(type) {
                                viewModel.selectedTypes.remove(type)
                            } else {
                                viewModel.selectedTypes.insert(type)
                            }
                        } label: {
                            HStack {
                                Text(type.displayName)
                                    .foregroundColor(.appTextPrimary)
                                Spacer()
                                if viewModel.selectedTypes.contains(type) {
                                    Image(systemName: "checkmark")
                                        .foregroundColor(.appPrimary)
                                }
                            }
                        }
                    }
                }
                
                Section("Tarih Aralığı") {
                    DatePicker("Başlangıç", selection: $viewModel.startDate, displayedComponents: .date)
                    DatePicker("Bitiş", selection: $viewModel.endDate, displayedComponents: .date)
                }
                
                Section {
                    Button("Filtreleri Temizle") {
                        viewModel.clearFilters()
                    }
                    .foregroundColor(.appError)
                }
            }
            .navigationTitle("Filtrele")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Uygula") {
                        Task {
                            await viewModel.applyFilters()
                        }
                        dismiss()
                    }
                }
            }
        }
    }
}

// MARK: - TransactionHistoryViewModel

@MainActor
final class TransactionHistoryViewModel: ObservableObject {
    @Published var transactions: [Transaction] = []
    @Published var groupedTransactions: [Date: [Transaction]] = [:]
    @Published var selectedTypes: Set<TransactionType> = Set(TransactionType.allCases)
    @Published var startDate = Calendar.current.date(byAdding: .month, value: -1, to: Date()) ?? Date()
    @Published var endDate = Date()
    @Published var sortBy: SortOption = .date
    @Published var sortAscending = false
    
    @Published var thisMonthTotal: Decimal = 0
    @Published var totalCount = 0
    @Published var averageAmount: Decimal = 0
    
    private let supabaseService = SupabaseService.shared
    
    enum SortOption {
        case date, amount
    }
    
    var activeFilterText: String {
        if selectedTypes.count == TransactionType.allCases.count {
            return "Tümü"
        } else if selectedTypes.count == 1 {
            return selectedTypes.first?.displayName ?? "Filtre"
        } else {
            return "\(selectedTypes.count) Tip"
        }
    }
    
    func loadTransactions() async {
        do {
            let allTransactions = try await supabaseService.fetchTransactions(limit: 100)
            self.transactions = allTransactions
            applyFiltersAndSort()
            calculateStatistics()
        } catch {
            print("Error loading transactions: \(error)")
        }
    }
    
    func applyFilters() async {
        applyFiltersAndSort()
    }
    
    private func applyFiltersAndSort() {
        var filtered = transactions
        
        // Filter by type
        filtered = filtered.filter { selectedTypes.contains($0.transactionType) }
        
        // Filter by date
        filtered = filtered.filter { transaction in
            transaction.createdAt >= startDate && transaction.createdAt <= endDate
        }
        
        // Sort
        filtered.sort { t1, t2 in
            switch sortBy {
            case .date:
                return sortAscending ? t1.createdAt < t2.createdAt : t1.createdAt > t2.createdAt
            case .amount:
                return sortAscending ? t1.amount < t2.amount : t1.amount > t2.amount
            }
        }
        
        // Group by date
        groupedTransactions = Dictionary(grouping: filtered) { transaction in
            Calendar.current.startOfDay(for: transaction.createdAt)
        }
    }
    
    private func calculateStatistics() {
        let calendar = Calendar.current
        let thisMonth = transactions.filter {
            calendar.isDate($0.createdAt, equalTo: Date(), toGranularity: .month)
        }
        
        thisMonthTotal = thisMonth.reduce(0) { $0 + $1.amount }
        totalCount = transactions.count
        averageAmount = transactions.isEmpty ? 0 : transactions.reduce(0) { $0 + $1.amount } / Decimal(transactions.count)
    }
    
    func clearFilters() {
        selectedTypes = Set(TransactionType.allCases)
        startDate = Calendar.current.date(byAdding: .month, value: -1, to: Date()) ?? Date()
        endDate = Date()
    }
    
    func shareTransaction(_ transaction: Transaction) {
        // Share functionality
        print("Sharing transaction: \(transaction.id)")
    }
    
    func exportAsCSV() {
        // CSV export
        print("Exporting as CSV")
    }
    
    func exportAsPDF() {
        // PDF export
        print("Exporting as PDF")
    }
}
