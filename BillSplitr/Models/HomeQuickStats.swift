import Foundation

struct HomeQuickStats: Decodable {
    let groupsCount: Int
    let totalExpensesCount: Int
    let totalExpensesAmount: Double
    let thisMonthShare: Double
    let previousMonthShare: Double?
    
    enum CodingKeys: String, CodingKey {
        case groupsCount = "groups_count"
        case totalExpensesCount = "total_expenses_count"
        case totalExpensesAmount = "total_expenses_amount"
        case thisMonthShare = "this_month_share"
        case previousMonthShare = "previous_month_share"
    }
}
