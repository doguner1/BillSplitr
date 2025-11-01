import Foundation

struct BalanceSummary: Decodable {
    let totalYouOwe: Double
    let totalYouAreOwed: Double
    let netBalance: Double
    
    enum CodingKeys: String, CodingKey {
        case totalYouOwe = "total_you_owe"
        case totalYouAreOwed = "total_you_are_owed"
        case netBalance = "net_balance"
    }
}
