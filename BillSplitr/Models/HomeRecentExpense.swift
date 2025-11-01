import Foundation

struct HomeRecentExpense: Decodable, Identifiable {
    let id: UUID
    let description: String
    let amount: Double
    let currency: String
    let category: ExpenseCategory
    let expenseDate: Date
    let groupName: String
    let groupColor: String?
    let paidByName: String
    let createdAt: Date
    
    enum CodingKeys: String, CodingKey {
        case id
        case description
        case amount
        case currency
        case category
        case expenseDate = "expense_date"
        case groupName = "group_name"
        case groupColor = "group_color"
        case paidByName = "paid_by_name"
        case createdAt = "created_at"
    }
}
