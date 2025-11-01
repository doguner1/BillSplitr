//
//  SupabaseService.swift
//  BillSplitr
//
//  Created on 2025
//

import Foundation
import Supabase
import UIKit

enum SupabaseError: Error, LocalizedError {
    case notAuthenticated
    case invalidData
    case networkError(String)
    case serverError(String)
    case userNotFound
    case alreadyMember
    
    var errorDescription: String? {
        switch self {
        case .notAuthenticated:
            return "You must be logged in to perform this action"
        case .invalidData:
            return "Invalid data received from server"
        case .networkError(let message):
            return "Network error: \(message)"
        case .serverError(let message):
            return "Server error: \(message)"
        case .userNotFound:
            return "Bu e-posta adresi ile kayıtlı kullanıcı bulunamadı"
        case .alreadyMember:
            return "Bu kullanıcı zaten grup üyesi"
        }
    }
}

@MainActor
class SupabaseService {
    static let shared = SupabaseService()
    
    let client: SupabaseClient
    
    private init() {
        client = SupabaseClient(
            supabaseURL: URL(string: K.Supabase.url)!,
            supabaseKey: K.Supabase.anonKey
        )
    }
    
    // MARK: - Authentication Methods
    
    func signUp(email: String, password: String, fullName: String) async throws -> User {
        let authResponse = try await client.auth.signUp(
            email: email,
            password: password
        )
        
        // Create user profile
        let user = User(
            id: authResponse.user.id,
            email: email,
            fullName: fullName,
            preferredCurrency: "TRY"
        )
        
        try await client
            .from("users")
            .insert(user.databasePayload)
            .execute()
        
        return user
    }
    
    func signIn(email: String, password: String) async throws -> User {
        let authResponse = try await client.auth.signIn(
            email: email,
            password: password
        )
        
        return try await fetchUser(id: authResponse.user.id)
    }
    
    func signOut() async throws {
        try await client.auth.signOut()
    }
    
    func getCurrentUser() async throws -> User? {
        do {
            let session = try await client.auth.session
            return try await fetchUser(id: session.user.id)
        } catch {
            return nil
        }
    }
    
    func fetchUser(id: UUID) async throws -> User {
        let response: [User] = try await client
            .from("users")
            .select("id, email, full_name, preferred_currency")
            .eq("id", value: id.uuidString)
            .limit(1)
            .execute()
            .value
        
        if let existing = response.first {
            return existing
        }
        
        // If no profile exists yet, create a default one using auth session data
        let session = try await client.auth.session
        guard session.user.id == id else {
            throw SupabaseError.invalidData
        }
        
        let email = session.user.email ?? ""
        let metadataName = session.user.userMetadata["full_name"]?.stringValue?.trimmingCharacters(in: .whitespacesAndNewlines)
        let fallbackName = email.split(separator: "@").first.map { String($0).capitalized } ?? "BillSplitr User"
        let fullName = (metadataName?.isEmpty == false) ? metadataName! : fallbackName
        
        let newUser = User(
            id: id,
            email: email,
            fullName: fullName,
            preferredCurrency: "TRY"
        )
        
        try await client
            .from("users")
            .insert(newUser.databasePayload)
            .execute()
        
        return newUser
    }
    
    func updateProfile(user: User) async throws -> User {
        let response: User = try await client
            .from("users")
            .update(user.databasePayload)
            .eq("id", value: user.id.uuidString)
            .select("id, email, full_name, preferred_currency")
            .single()
            .execute()
            .value
        
        return response
    }
    
    func fetchUserBalanceSummary() async throws -> BalanceSummary {
        let session = try await client.auth.session
        let rpc = try client.rpc("get_user_total_balance", params: ["target_user_id": session.user.id.uuidString])
        let response: [BalanceSummary] = try await rpc.execute().value
        guard let summary = response.first else {
            throw SupabaseError.invalidData
        }
        return summary
    }
    
    func fetchHomeQuickStats() async throws -> HomeQuickStats {
        let session = try await client.auth.session
        let rpc = try client.rpc("get_home_quick_stats", params: ["target_user_id": session.user.id.uuidString])
        let response: [HomeQuickStats] = try await rpc.execute().value
        guard let stats = response.first else {
            throw SupabaseError.invalidData
        }
        return stats
    }
    
    func fetchHomeRecentExpenses(limit: Int = 5) async throws -> [HomeRecentExpense] {
        let session = try await client.auth.session
        
        // Convert Int to String for params to avoid type conflicts
        let rpc = try client.rpc("get_home_recent_expenses", params: [
            "target_user_id": session.user.id.uuidString,
            "limit_count": String(limit)
        ])
        let response: [HomeRecentExpense] = try await rpc.execute().value
        return response
    }
    
    func fetchSpendingInsights(daysBack: Int = 30) async throws -> SpendingInsights {
        let session = try await client.auth.session
        let rpc = try client.rpc("get_spending_insights", params: [
            "target_user_id": session.user.id.uuidString,
            "days_back": String(daysBack)
        ])
        
        // RPC returns JSON, we need to decode it
        let jsonData = try await rpc.execute().data
        let insights = try JSONDecoder().decode(SpendingInsights.self, from: jsonData)
        return insights
    }
    
    func fetchUpcomingBills(limit: Int = 5) async throws -> [UpcomingBill] {
        let session = try await client.auth.session
        let rpc = try client.rpc("get_upcoming_bills", params: [
            "target_user_id": session.user.id.uuidString,
            "limit_count": String(limit)
        ])
        let response: [UpcomingBill] = try await rpc.execute().value
        return response
    }
    
    func fetchMonthlySpending(monthsBack: Int = 6) async throws -> [MonthlySpending] {
        let session = try await client.auth.session
        let rpc = try client.rpc("get_monthly_spending", params: [
            "target_user_id": session.user.id.uuidString,
            "months_back": String(monthsBack)
        ])
        let response: [MonthlySpending] = try await rpc.execute().value
        return response
    }
    
    func fetchUnreadNotificationsCount() async throws -> Int {
        let session = try await client.auth.session
        let rpc = try client.rpc("get_unread_notifications_count", params: [
            "target_user_id": session.user.id.uuidString
        ])
        
        // RPC returns integer directly
        let response: Int = try await rpc.execute().value
        return response
    }
    
    // MARK: - Group Methods
    
    func createGroup(name: String, description: String?, icon: String, color: String, createdBy: UUID) async throws -> Group {
        print("🔵 SupabaseService.createGroup called")
        print("🔵 Name: \(name)")
        print("🔵 Icon: \(icon)")
        print("🔵 Color: \(color)")
        print("🔵 Created by: \(createdBy)")
        
        // Manual data dictionary to avoid encoding issues
        let groupData: [String: AnyJSON] = [
            "name": AnyJSON.string(name),
            "description": description != nil ? AnyJSON.string(description!) : AnyJSON.null,
            "icon": AnyJSON.string(icon),
            "color": AnyJSON.string(color),
            "created_by": AnyJSON.string(createdBy.uuidString)
        ]
        
        print("🔵 Group data: \(groupData)")
        
        let createdGroup: Group = try await client
            .from("groups")
            .insert(groupData)
            .select("id, name, description, icon, color, created_by, created_at, updated_at")
            .single()
            .execute()
            .value
        
        print("✅ Group created: \(createdGroup.id)")
        
        // Add creator as admin
        let memberData: [String: AnyJSON] = [
            "group_id": AnyJSON.string(createdGroup.id.uuidString),
            "user_id": AnyJSON.string(createdBy.uuidString),
            "role": AnyJSON.string("admin")
        ]
        
        print("🔵 Adding member: \(memberData)")
        
        try await client
            .from("group_members")
            .insert(memberData)
            .execute()
        
        print("✅ Member added successfully")
        
        return createdGroup
    }
    
    func fetchUserGroups() async throws -> [Group] {
        let session = try await client.auth.session
        
        let response: [Group] = try await client
            .from("groups")
            .select("""
                *,
                group_members!inner(user_id)
            """)
            .eq("group_members.user_id", value: session.user.id.uuidString)
            .execute()
            .value
        
        return response
    }
    
    func fetchGroupDetails(id: UUID) async throws -> Group {
        let response: Group = try await client
            .from("groups")
            .select()
            .eq("id", value: id.uuidString)
            .single()
            .execute()
            .value
        
        return response
    }
    
    func addMemberToGroup(groupId: UUID, userId: UUID) async throws {
        let member = GroupMember(
            id: UUID(),
            groupId: groupId,
            userId: userId,
            role: .member,
            joinedAt: Date()
        )
        
        try await client
            .from("group_members")
            .insert(member)
            .execute()
    }
    
    func removeMemberFromGroup(groupId: UUID, userId: UUID) async throws {
        try await client
            .from("group_members")
            .delete()
            .eq("group_id", value: groupId.uuidString)
            .eq("user_id", value: userId.uuidString)
            .execute()
    }
    
    func updateGroup(groupId: UUID, name: String, description: String?, icon: String, color: String) async throws {
        let updateData: [String: AnyJSON] = [
            "name": AnyJSON.string(name),
            "description": description != nil ? AnyJSON.string(description!) : AnyJSON.null,
            "icon": AnyJSON.string(icon),
            "color": AnyJSON.string(color),
            "updated_at": AnyJSON.string(ISO8601DateFormatter().string(from: Date()))
        ]
        
        try await client
            .from("groups")
            .update(updateData)
            .eq("id", value: groupId.uuidString)
            .execute()
    }
    
    func deleteGroup(id: UUID) async throws {
        try await client
            .from("groups")
            .delete()
            .eq("id", value: id.uuidString)
            .execute()
    }
    
    // MARK: - Expense Methods
    
    func createExpense(expense: Expense, splits: [ExpenseSplit]) async throws -> Expense {
        // Insert expense
        let createdExpense: Expense = try await client
            .from("expenses")
            .insert(expense)
            .single()
            .execute()
            .value
        
        // Insert splits
        try await client
            .from("expense_splits")
            .insert(splits)
            .execute()
        
        return createdExpense
    }
    
    func fetchGroupExpenses(groupId: UUID) async throws -> [Expense] {
        let response: [Expense] = try await client
            .from("expenses")
            .select()
            .eq("group_id", value: groupId.uuidString)
            .order("expense_date", ascending: false)
            .execute()
            .value
        
        return response
    }
    
    func updateExpense(expense: Expense) async throws -> Expense {
        let response: Expense = try await client
            .from("expenses")
            .update(expense)
            .eq("id", value: expense.id.uuidString)
            .single()
            .execute()
            .value
        
        return response
    }
    
    func deleteExpense(id: UUID) async throws {
        try await client
            .from("expenses")
            .delete()
            .eq("id", value: id.uuidString)
            .execute()
    }
    
    func fetchExpenseDetails(id: UUID) async throws -> Expense {
        let response: Expense = try await client
            .from("expenses")
            .select()
            .eq("id", value: id.uuidString)
            .single()
            .execute()
            .value
        
        return response
    }
    
    // MARK: - Settlement Methods
    
    func createSettlement(settlement: Settlement) async throws -> Settlement {
        let response: Settlement = try await client
            .from("settlements")
            .insert(settlement)
            .single()
            .execute()
            .value
        
        return response
    }
    
    func fetchGroupSettlements(groupId: UUID) async throws -> [Settlement] {
        let response: [Settlement] = try await client
            .from("settlements")
            .select()
            .eq("group_id", value: groupId.uuidString)
            .order("settlement_date", ascending: false)
            .execute()
            .value
        
        return response
    }
    
    func calculateBalances(groupId: UUID) async throws -> [UUID: Double] {
        print("🔵 calculateBalances called for group: \(groupId)")
        
        // Fetch all expenses and splits for the group
        let expenses = try await fetchGroupExpenses(groupId: groupId)
        print("🔵 Found \(expenses.count) expenses")
        
        var balances: [UUID: Double] = [:]
        
        for expense in expenses {
            print("🔵 Processing expense: \(expense.id), amount: \(expense.amount), paid by: \(expense.paidBy)")
            
            // Fetch splits for this expense
            let splits: [ExpenseSplit] = try await client
                .from("expense_splits")
                .select()
                .eq("expense_id", value: expense.id.uuidString)
                .execute()
                .value
            
            print("🔵 Found \(splits.count) splits for this expense")
            
            // Person who paid gets credit (positive)
            balances[expense.paidBy, default: 0] += expense.amount
            print("🔵 Payer \(expense.paidBy) credited: +\(expense.amount)")
            
            // Everyone who has a split owes their share (negative)
            for split in splits {
                balances[split.userId, default: 0] -= split.shareAmount
                print("🔵 User \(split.userId) owes: -\(split.shareAmount)")
            }
        }
        
        print("✅ Final balances: \(balances)")
        return balances
    }
    
    // MARK: - Storage Methods
    
    func uploadReceipt(image: UIImage) async throws -> String {
        guard let imageData = image.compressed(quality: 0.7) else {
            throw SupabaseError.invalidData
        }
        
        let fileName = "\(UUID().uuidString).jpg"
        
        // Upload to Supabase Storage
        let bucket = client.storage.from("receipts")
        _ = try await bucket.upload(
            path: fileName,
            file: imageData,
            options: FileOptions(contentType: "image/jpeg")
        )
        
        // Get public URL
        let publicURL = try bucket.getPublicURL(path: fileName)
        
        return publicURL.absoluteString
    }
    
    func deleteReceipt(url: String) async throws {
        // Extract file path from URL
        guard let fileName = url.components(separatedBy: "/").last else {
            throw SupabaseError.invalidData
        }
        
        try await client.storage
            .from("receipts")
            .remove(paths: [fileName])
    }
    
    func uploadAvatar(image: UIImage) async throws -> String {
        guard let imageData = image.compressed(quality: 0.8) else {
            throw SupabaseError.invalidData
        }
        
        let fileName = "\(UUID().uuidString).jpg"
        
        // Upload to Supabase Storage
        let bucket = client.storage.from("avatars")
        _ = try await bucket.upload(
            path: fileName,
            file: imageData,
            options: FileOptions(contentType: "image/jpeg")
        )
        
        // Get public URL
        let publicURL = try bucket.getPublicURL(path: fileName)
        
        return publicURL.absoluteString
    }
    
    // MARK: - Settings Methods
    
    func fetchNotificationSettings() async throws -> NotificationSettings {
        let session = try await client.auth.session
        
        let response: NotificationSettings = try await client
            .from("user_settings")
            .select()
            .eq("user_id", value: session.user.id.uuidString)
            .single()
            .execute()
            .value
        
        return response
    }
    
    func updateNotificationSettings(
        pushEnabled: Bool,
        emailEnabled: Bool,
        smsEnabled: Bool,
        notifyExpenseAdded: Bool,
        notifyPaymentReceived: Bool,
        notifyGroupInvite: Bool,
        notifySettlement: Bool,
        notifyComment: Bool,
        reminderFrequency: String,
        reminderTime: String,
        quietHoursEnabled: Bool,
        quietHoursStart: String,
        quietHoursEnd: String
    ) async throws {
        let session = try await client.auth.session
        
        let updateData: [String: AnyJSON] = [
            "push_enabled": AnyJSON.bool(pushEnabled),
            "email_enabled": AnyJSON.bool(emailEnabled),
            "sms_enabled": AnyJSON.bool(smsEnabled),
            "notify_expense_added": AnyJSON.bool(notifyExpenseAdded),
            "notify_payment_received": AnyJSON.bool(notifyPaymentReceived),
            "notify_group_invite": AnyJSON.bool(notifyGroupInvite),
            "notify_settlement": AnyJSON.bool(notifySettlement),
            "notify_comment": AnyJSON.bool(notifyComment),
            "reminder_frequency": AnyJSON.string(reminderFrequency),
            "reminder_time": AnyJSON.string(reminderTime),
            "quiet_hours_enabled": AnyJSON.bool(quietHoursEnabled),
            "quiet_hours_start": AnyJSON.string(quietHoursStart),
            "quiet_hours_end": AnyJSON.string(quietHoursEnd)
        ]
        
        try await client
            .from("user_settings")
            .update(updateData)
            .eq("user_id", value: session.user.id.uuidString)
            .execute()
    }
    
    func fetchAppearanceSettings() async throws -> AppearanceSettings {
        let session = try await client.auth.session
        
        let response: AppearanceSettings = try await client
            .from("user_settings")
            .select()
            .eq("user_id", value: session.user.id.uuidString)
            .single()
            .execute()
            .value
        
        return response
    }
    
    func updateAppearanceSettings(
        themeMode: String,
        reduceMotion: Bool,
        reduceTransparency: Bool,
        fontSize: String
    ) async throws {
        let session = try await client.auth.session
        
        let updateData: [String: AnyJSON] = [
            "theme_mode": AnyJSON.string(themeMode),
            "reduce_motion": AnyJSON.bool(reduceMotion),
            "reduce_transparency": AnyJSON.bool(reduceTransparency),
            "font_size": AnyJSON.string(fontSize)
        ]
        
        try await client
            .from("user_settings")
            .update(updateData)
            .eq("user_id", value: session.user.id.uuidString)
            .execute()
    }
    
    func fetchPrivacySettings() async throws -> PrivacySettings {
        let session = try await client.auth.session
        
        let response: PrivacySettings = try await client
            .from("user_settings")
            .select()
            .eq("user_id", value: session.user.id.uuidString)
            .single()
            .execute()
            .value
        
        return response
    }
    
    func updatePrivacySettings(
        biometricEnabled: Bool,
        requireBiometricOnLaunch: Bool,
        autoLockTimer: Int,
        hideBalance: Bool,
        hideAmounts: Bool,
        blurScreenshots: Bool
    ) async throws {
        let session = try await client.auth.session
        
        let updateData: [String: AnyJSON] = [
            "biometric_enabled": AnyJSON.bool(biometricEnabled),
            "require_biometric_on_launch": AnyJSON.bool(requireBiometricOnLaunch),
            "auto_lock_timer": AnyJSON.integer(autoLockTimer),
            "hide_balance": AnyJSON.bool(hideBalance),
            "hide_amounts": AnyJSON.bool(hideAmounts),
            "blur_screenshots": AnyJSON.bool(blurScreenshots)
        ]
        
        try await client
            .from("user_settings")
            .update(updateData)
            .eq("user_id", value: session.user.id.uuidString)
            .execute()
    }
    
    func sendSupportMessage(subject: String, message: String, attachScreenshot: Bool) async throws {
        let session = try await client.auth.session
        
        let insertData: [String: AnyJSON] = [
            "user_id": AnyJSON.string(session.user.id.uuidString),
            "subject": AnyJSON.string(subject),
            "message": AnyJSON.string(message),
            "attach_screenshot": AnyJSON.bool(attachScreenshot),
            "created_at": AnyJSON.string(ISO8601DateFormatter().string(from: Date()))
        ]
        
        try await client
            .from("support_messages")
            .insert(insertData)
            .execute()
    }
    
    func deleteUserAccount() async throws {
        let session = try await client.auth.session
        
        // Call RPC function to delete user account
        let rpcParams: [String: AnyJSON] = [
            "target_user_id": AnyJSON.string(session.user.id.uuidString)
        ]
        
        try await client.rpc("delete_user_account", params: rpcParams).execute()
        
        // Sign out
        try await client.auth.signOut()
    }
    
    // MARK: - Wallet Methods
    
    func fetchWallet() async throws -> Wallet {
        let session = try await client.auth.session
        
        let response: Wallet = try await client
            .from("wallets")
            .select()
            .eq("user_id", value: session.user.id.uuidString)
            .single()
            .execute()
            .value
        
        return response
    }
    
    func fetchTransactions(limit: Int = 10) async throws -> [Transaction] {
        let session = try await client.auth.session
        
        // Get wallet first
        let wallet = try await fetchWallet()
        
        let response: [Transaction] = try await client
            .from("transactions")
            .select()
            .eq("wallet_id", value: wallet.id.uuidString)
            .order("created_at", ascending: false)
            .limit(limit)
            .execute()
            .value
        
        return response
    }
    
    func fetchPaymentCards() async throws -> [PaymentCard] {
        let session = try await client.auth.session
        
        let response: [PaymentCard] = try await client
            .from("payment_cards")
            .select()
            .eq("user_id", value: session.user.id.uuidString)
            .order("is_default", ascending: false)
            .execute()
            .value
        
        return response
    }
    
    func addWalletBalance(
        amount: Decimal,
        paymentMethod: String = "card",
        cardId: UUID? = nil,
        description: String = "Bakiye yükleme"
    ) async throws -> (success: Bool, message: String, transactionId: UUID?, newBalance: Decimal) {
        let session = try await client.auth.session
        
        let rpcParams: [String: AnyJSON] = [
            "p_user_id": AnyJSON.string(session.user.id.uuidString),
            "p_amount": AnyJSON.string(String(describing: amount)),
            "p_payment_method": AnyJSON.string(paymentMethod),
            "p_card_id": cardId != nil ? AnyJSON.string(cardId!.uuidString) : AnyJSON.null,
            "p_description": AnyJSON.string(description)
        ]
        
        struct AddBalanceResult: Codable {
            let success: Bool
            let message: String
            let transactionId: UUID?
            let newBalance: Decimal
            
            enum CodingKeys: String, CodingKey {
                case success
                case message
                case transactionId = "transaction_id"
                case newBalance = "new_balance"
            }
        }
        
        let response: [AddBalanceResult] = try await client
            .rpc("add_wallet_balance", params: rpcParams)
            .execute()
            .value
        
        guard let result = response.first else {
            throw SupabaseError.invalidData
        }
        
        return (result.success, result.message, result.transactionId, result.newBalance)
    }
    
    func deletePaymentCard(cardId: UUID) async throws {
        try await client
            .from("payment_cards")
            .delete()
            .eq("id", value: cardId.uuidString)
            .execute()
    }
    
    func setDefaultCard(cardId: UUID) async throws {
        let session = try await client.auth.session
        
        // First, set all cards to non-default
        let updateData1: [String: AnyJSON] = [
            "is_default": AnyJSON.bool(false)
        ]
        
        try await client
            .from("payment_cards")
            .update(updateData1)
            .eq("user_id", value: session.user.id.uuidString)
            .execute()
        
        // Then set the selected card as default
        let updateData2: [String: AnyJSON] = [
            "is_default": AnyJSON.bool(true)
        ]
        
        try await client
            .from("payment_cards")
            .update(updateData2)
            .eq("id", value: cardId.uuidString)
            .execute()
    }
    
    func addPaymentCard(
        cardHolderName: String,
        cardNumberMasked: String,
        cardType: String?,
        expiryMonth: Int,
        expiryYear: Int,
        isDefault: Bool,
        cardColor: String,
        nickname: String?
    ) async throws {
        let session = try await client.auth.session
        
        let insertData: [String: AnyJSON] = [
            "user_id": AnyJSON.string(session.user.id.uuidString),
            "card_holder_name": AnyJSON.string(cardHolderName),
            "card_number_masked": AnyJSON.string(cardNumberMasked),
            "card_type": cardType != nil ? AnyJSON.string(cardType!) : AnyJSON.null,
            "expiry_month": AnyJSON.integer(expiryMonth),
            "expiry_year": AnyJSON.integer(expiryYear),
            "is_default": AnyJSON.bool(isDefault),
            "card_color": AnyJSON.string(cardColor),
            "nickname": nickname != nil ? AnyJSON.string(nickname!) : AnyJSON.null
        ]
        
        try await client
            .from("payment_cards")
            .insert(insertData)
            .execute()
    }
    
    // MARK: - QR Payment Methods
    
    func fetchQRPayment(qrCode: String) async throws -> QRPayment {
        let response: QRPayment = try await client
            .from("qr_payments")
            .select()
            .eq("qr_code", value: qrCode)
            .single()
            .execute()
            .value
        
        return response
    }
    
    func generateDemoQR(merchantName: String, amount: Decimal) async throws -> String {
        let qrCode = "QR\(Date().timeIntervalSince1970)\(Int.random(in: 1000...9999))"
        
        let insertData: [String: AnyJSON] = [
            "qr_code": AnyJSON.string(qrCode),
            "merchant_name": AnyJSON.string(merchantName),
            "merchant_id": AnyJSON.string("DEMO_\(Int.random(in: 100000...999999))"),
            "amount": AnyJSON.string(String(describing: amount)),
            "currency": AnyJSON.string("TRY"),
            "description": AnyJSON.string("Demo ödeme"),
            "status": AnyJSON.string("pending"),
            "expires_at": AnyJSON.string(Date().addingTimeInterval(900).ISO8601Format())
        ]
        
        try await client
            .from("qr_payments")
            .insert(insertData)
            .execute()
        
        return qrCode
    }
    
    func processQRPayment(
        qrCode: String,
        paymentMethod: String,
        cardId: UUID?
    ) async throws -> Bool {
        let session = try await client.auth.session
        
        let rpcParams: [String: AnyJSON] = [
            "p_qr_code": AnyJSON.string(qrCode),
            "p_user_id": AnyJSON.string(session.user.id.uuidString),
            "p_payment_method": AnyJSON.string(paymentMethod),
            "p_card_id": cardId != nil ? AnyJSON.string(cardId!.uuidString) : AnyJSON.null
        ]
        
        struct ProcessQRResult: Codable {
            let success: Bool
            let message: String
        }
        
        let response: [ProcessQRResult] = try await client
            .rpc("process_qr_payment", params: rpcParams)
            .execute()
            .value
        
        guard let result = response.first else {
            throw SupabaseError.invalidData
        }
        
        return result.success
    }
    
    // MARK: - Group Expense Methods
    
    func payGroupShare(
        shareId: UUID,
        paymentMethod: String,
        cardId: UUID?
    ) async throws -> Bool {
        let rpcParams: [String: AnyJSON] = [
            "p_share_id": AnyJSON.string(shareId.uuidString),
            "p_payment_method": AnyJSON.string(paymentMethod),
            "p_card_id": cardId != nil ? AnyJSON.string(cardId!.uuidString) : AnyJSON.null
        ]
        
        struct PayShareResult: Codable {
            let success: Bool
            let message: String
            let transactionId: UUID?
            let newBalance: Decimal?
            
            enum CodingKeys: String, CodingKey {
                case success
                case message
                case transactionId = "transaction_id"
                case newBalance = "new_balance"
            }
        }
        
        let response: [PayShareResult] = try await client
            .rpc("pay_group_share", params: rpcParams)
            .execute()
            .value
        
        guard let result = response.first else {
            throw SupabaseError.invalidData
        }
        
        return result.success
    }
    
    func fetchGroupExpenseShares(expenseId: UUID) async throws -> [GroupExpenseShare] {
        let response: [GroupExpenseShare] = try await client
            .from("group_expense_shares")
            .select()
            .eq("expense_id", value: expenseId.uuidString)
            .execute()
            .value
        
        return response
    }
    
    func fetchGroupMembers(groupId: UUID) async throws -> [GroupMember] {
        let response: [GroupMember] = try await client
            .from("group_members")
            .select()
            .eq("group_id", value: groupId.uuidString)
            .order("joined_at", ascending: true)
            .execute()
            .value
        
        return response
    }
    
    func addGroupExpense(
        groupId: UUID,
        paidBy: UUID,
        amount: Double,
        currency: String,
        description: String,
        category: ExpenseCategory,
        expenseDate: Date
    ) async throws -> Expense {
        print("🔵 addGroupExpense called")
        print("🔵 Group: \(groupId), Amount: \(amount)")
        
        // Create expense
        let expenseData: [String: AnyJSON] = [
            "group_id": AnyJSON.string(groupId.uuidString),
            "paid_by": AnyJSON.string(paidBy.uuidString),
            "amount": AnyJSON.double(amount),
            "currency": AnyJSON.string(currency),
            "description": AnyJSON.string(description),
            "category": AnyJSON.string(category.rawValue),
            "expense_date": AnyJSON.string(ISO8601DateFormatter().string(from: expenseDate))
        ]
        
        print("🔵 Creating expense...")
        let expense: Expense = try await client
            .from("expenses")
            .insert(expenseData)
            .select()
            .single()
            .execute()
            .value
        
        print("✅ Expense created: \(expense.id)")
        
        // Auto-split among members
        print("🔵 Fetching members for split...")
        let members = try await fetchGroupMembers(groupId: groupId)
        print("🔵 Found \(members.count) members")
        
        let splitAmount = amount / Double(members.count)
        print("🔵 Split amount per member: \(splitAmount)")
        
        for member in members {
            print("🔵 Creating split for user: \(member.userId)")
            
            let splitData: [String: AnyJSON] = [
                "expense_id": AnyJSON.string(expense.id.uuidString),
                "user_id": AnyJSON.string(member.userId.uuidString),
                "share_amount": AnyJSON.double(splitAmount)
            ]
            
            do {
                try await client
                    .from("expense_splits")
                    .insert(splitData)
                    .execute()
                print("✅ Split created for user: \(member.userId)")
            } catch {
                print("❌ Error creating split: \(error)")
                throw error
            }
        }
        
        print("✅ All splits created successfully")
        return expense
    }
    
    func inviteGroupMember(email: String, groupId: UUID) async throws -> Bool {
        print("🔵 inviteGroupMember called")
        print("🔵 Email: \(email)")
        print("🔵 Group ID: \(groupId)")
        
        // Check if user exists
        do {
            let users: [User] = try await client
                .from("users")
                .select("id, email, full_name, preferred_currency")
                .eq("email", value: email)
                .execute()
                .value
            
            print("🔵 Found users: \(users.count)")
            
            guard let invitedUser = users.first else {
                print("❌ User not found with email: \(email)")
                print("❌ Make sure the user is registered in the app")
                throw SupabaseError.userNotFound
            }
            
            print("✅ User found: \(invitedUser.id)")
            print("✅ User email: \(invitedUser.email)")
            print("✅ User name: \(invitedUser.fullName)")
            
            // Check if already a member
            let existingMembers: [GroupMember] = try await client
                .from("group_members")
                .select()
                .eq("group_id", value: groupId.uuidString)
                .eq("user_id", value: invitedUser.id.uuidString)
                .execute()
                .value
            
            print("🔵 Existing members: \(existingMembers.count)")
            
            if !existingMembers.isEmpty {
                print("❌ Already a member")
                throw SupabaseError.alreadyMember
            }
            
            // For now, directly add as member (skip invitation table)
            // TODO: Implement invitation system with notifications
            let memberData: [String: AnyJSON] = [
                "group_id": AnyJSON.string(groupId.uuidString),
                "user_id": AnyJSON.string(invitedUser.id.uuidString),
                "role": AnyJSON.string("member")
            ]
            
            print("🔵 Adding member directly: \(memberData)")
            
            try await client
                .from("group_members")
                .insert(memberData)
                .execute()
            
            print("✅ Member added successfully")
            
            return true
        } catch {
            print("❌ Error: \(error)")
            print("❌ Error details: \(error.localizedDescription)")
            throw error
        }
    }
    
    func settleGroupDebt(groupId: UUID, amount: Double) async throws -> Bool {
        let session = try await client.auth.session
        
        // Deduct from wallet
        let wallet = try await fetchWallet()
        let newBalance = (wallet.balance as NSDecimalNumber).doubleValue - amount
        
        try await client
            .from("wallets")
            .update(["balance": AnyJSON.double(newBalance)])
            .eq("user_id", value: session.user.id.uuidString)
            .execute()
        
        // Create transaction record
        let transactionData: [String: AnyJSON] = [
            "wallet_id": AnyJSON.string(wallet.id.uuidString),
            "transaction_type": AnyJSON.string("group_payment"),
            "amount": AnyJSON.double(amount),
            "currency": AnyJSON.string("TRY"),
            "description": AnyJSON.string("Group debt payment"),
            "status": AnyJSON.string("completed")
        ]
        
        try await client
            .from("transactions")
            .insert(transactionData)
            .execute()
        
        return true
    }
    
    func acceptGroupInvitation(invitationId: UUID) async throws -> Bool {
        // Update invitation status
        try await client
            .from("group_invitations")
            .update(["status": AnyJSON.string("accepted")])
            .eq("id", value: invitationId.uuidString)
            .execute()
        
        // Get invitation details
        struct Invitation: Codable {
            let groupId: UUID
            let userId: UUID
            
            enum CodingKeys: String, CodingKey {
                case groupId = "group_id"
                case userId = "user_id"
            }
        }
        
        let invitations: [Invitation] = try await client
            .from("group_invitations")
            .select("group_id, user_id")
            .eq("id", value: invitationId.uuidString)
            .execute()
            .value
        
        guard let invitation = invitations.first else {
            throw SupabaseError.invalidData
        }
        
        // Add user to group
        let memberData: [String: AnyJSON] = [
            "group_id": AnyJSON.string(invitation.groupId.uuidString),
            "user_id": AnyJSON.string(invitation.userId.uuidString),
            "role": AnyJSON.string("member")
        ]
        
        try await client
            .from("group_members")
            .insert(memberData)
            .execute()
        
        return true
    }
}
