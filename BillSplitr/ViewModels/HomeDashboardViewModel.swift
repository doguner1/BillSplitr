import Foundation
import Combine

@MainActor
final class HomeDashboardViewModel: ObservableObject {
    @Published var balanceSummary: BalanceSummary?
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var quickStats: HomeQuickStats?
    @Published var isLoadingQuickStats = false
    @Published var quickStatsError: String?
    @Published var recentExpenses: [HomeRecentExpense] = []
    @Published var isLoadingRecentExpenses = false
    @Published var recentExpensesError: String?
    @Published var spendingInsights: SpendingInsights?
    @Published var isLoadingInsights = false
    @Published var insightsError: String?
    @Published var upcomingBills: [UpcomingBill] = []
    @Published var isLoadingBills = false
    @Published var billsError: String?
    @Published var monthlySpending: [MonthlySpending] = []
    @Published var isLoadingMonthly = false
    @Published var monthlyError: String?
    @Published var unreadNotificationsCount = 0
    
    private let supabaseService = SupabaseService.shared
    
    func loadBalanceSummary() async {
        isLoading = true
        errorMessage = nil
        
        do {
            let summary = try await supabaseService.fetchUserBalanceSummary()
            balanceSummary = summary
        } catch {
            errorMessage = error.localizedDescription
        }
        
        isLoading = false
    }
    
    func loadQuickStats() async {
        isLoadingQuickStats = true
        quickStatsError = nil
        
        do {
            let stats = try await supabaseService.fetchHomeQuickStats()
            quickStats = stats
        } catch {
            quickStatsError = error.localizedDescription
        }
        
        isLoadingQuickStats = false
    }
    
    func loadRecentExpenses(limit: Int = 5) async {
        isLoadingRecentExpenses = true
        recentExpensesError = nil
        
        do {
            let items = try await supabaseService.fetchHomeRecentExpenses(limit: limit)
            recentExpenses = items
        } catch {
            recentExpensesError = error.localizedDescription
        }
        
        isLoadingRecentExpenses = false
    }
    
    func loadSpendingInsights(daysBack: Int = 30) async {
        isLoadingInsights = true
        insightsError = nil
        
        do {
            let insights = try await supabaseService.fetchSpendingInsights(daysBack: daysBack)
            spendingInsights = insights
        } catch {
            insightsError = error.localizedDescription
        }
        
        isLoadingInsights = false
    }
    
    func loadUpcomingBills(limit: Int = 3) async {
        isLoadingBills = true
        billsError = nil
        
        do {
            let bills = try await supabaseService.fetchUpcomingBills(limit: limit)
            upcomingBills = bills
        } catch {
            billsError = error.localizedDescription
        }
        
        isLoadingBills = false
    }
    
    func loadMonthlySpending(monthsBack: Int = 6) async {
        isLoadingMonthly = true
        monthlyError = nil
        
        do {
            let spending = try await supabaseService.fetchMonthlySpending(monthsBack: monthsBack)
            monthlySpending = spending
        } catch {
            monthlyError = error.localizedDescription
        }
        
        isLoadingMonthly = false
    }
    
    func loadUnreadNotificationsCount() async {
        do {
            let count = try await supabaseService.fetchUnreadNotificationsCount()
            unreadNotificationsCount = count
        } catch {
            unreadNotificationsCount = 0
        }
    }
}
