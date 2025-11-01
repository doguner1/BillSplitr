//
//  GroupViewModel.swift
//  BillSplitr
//
//  Created on 2025
//

import Foundation
import Combine

@MainActor
class GroupViewModel: ObservableObject {
    @Published var groups: [Group] = []
    @Published var selectedGroup: Group?
    @Published var groupExpenses: [Expense] = []
    @Published var groupBalances: [UUID: Double] = [:]
    @Published var groupMembers: [MemberData] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    private let supabaseService = SupabaseService.shared
    
    // MARK: - Fetch Groups
    
    func fetchGroups() async {
        isLoading = true
        errorMessage = nil
        
        do {
            let fetchedGroups = try await supabaseService.fetchUserGroups()
            self.groups = fetchedGroups
        } catch {
            self.errorMessage = error.localizedDescription
            HapticFeedback.error.generate()
        }
        
        isLoading = false
    }
    
    // MARK: - Create Group
    
    func createGroup(name: String, description: String?, icon: String, color: String, createdBy: UUID, memberIds: [UUID] = []) async {
        isLoading = true
        errorMessage = nil
        
        do {
            let group = try await supabaseService.createGroup(
                name: name,
                description: description,
                icon: icon,
                color: color,
                createdBy: createdBy
            )
            
            // Add additional members
            for memberId in memberIds {
                try await supabaseService.addMemberToGroup(groupId: group.id, userId: memberId)
            }
            
            self.groups.append(group)
            HapticFeedback.success.generate()
        } catch {
            self.errorMessage = error.localizedDescription
            HapticFeedback.error.generate()
        }
        
        isLoading = false
    }
    
    // MARK: - Fetch Group Details
    
    func fetchGroupDetails(id: UUID) async {
        print("🔵 fetchGroupDetails called for: \(id)")
        isLoading = true
        errorMessage = nil
        
        do {
            print("🔵 Fetching group details...")
            let group = try await supabaseService.fetchGroupDetails(id: id)
            self.selectedGroup = group
            print("✅ Group fetched: \(group.name)")
            
            // Fetch expenses for this group
            print("🔵 Fetching expenses...")
            let expenses = try await supabaseService.fetchGroupExpenses(groupId: id)
            self.groupExpenses = expenses
            print("✅ Expenses fetched: \(expenses.count)")
            
            // Calculate balances FIRST
            print("🔵 Calculating balances...")
            await calculateGroupBalances(groupId: id)
            print("✅ Balances calculated: \(groupBalances.count)")
            
            // Then fetch members with updated balances
            print("🔵 Fetching members...")
            await fetchGroupMembers(groupId: id)
            print("✅ Members fetched: \(groupMembers.count)")
        } catch {
            print("❌ Error in fetchGroupDetails: \(error)")
            print("❌ Error details: \(error.localizedDescription)")
            self.errorMessage = error.localizedDescription
            HapticFeedback.error.generate()
        }
        
        isLoading = false
        print("✅ fetchGroupDetails completed")
    }
    
    // MARK: - Fetch Group Members
    
    func fetchGroupMembers(groupId: UUID) async {
        do {
            print("🔵 Fetching group members for group: \(groupId)")
            
            // Fetch group members
            let members = try await supabaseService.fetchGroupMembers(groupId: groupId)
            print("🔵 Found \(members.count) members")
            
            // Fetch user details for each member
            var memberDataList: [MemberData] = []
            
            for member in members {
                print("🔵 Fetching user: \(member.userId)")
                if let user = try? await supabaseService.fetchUser(id: member.userId) {
                    // Calculate balance for this member
                    let balance = groupBalances[member.userId] ?? 0
                    print("✅ User found: \(user.fullName), Balance: \(balance)")
                    
                    let memberData = MemberData(
                        id: member.id,
                        member: member,
                        user: user,
                        balance: Decimal(balance)
                    )
                    memberDataList.append(memberData)
                } else {
                    print("❌ User not found: \(member.userId)")
                }
            }
            
            print("✅ Total member data: \(memberDataList.count)")
            self.groupMembers = memberDataList
        } catch {
            print("❌ Error fetching group members: \(error)")
            print("❌ Error details: \(error.localizedDescription)")
        }
    }
    
    // MARK: - Calculate Balances
    
    func calculateGroupBalances(groupId: UUID) async {
        do {
            let balances = try await supabaseService.calculateBalances(groupId: groupId)
            self.groupBalances = balances
            
            // Update member balances
            for i in 0..<groupMembers.count {
                let userId = groupMembers[i].user.id
                if let balance = balances[userId] {
                    groupMembers[i] = MemberData(
                        id: groupMembers[i].id,
                        member: groupMembers[i].member,
                        user: groupMembers[i].user,
                        balance: Decimal(balance)
                    )
                }
            }
        } catch {
            self.errorMessage = error.localizedDescription
        }
    }
    
    // MARK: - Settle Balance
    
    func settleBalance(groupId: UUID, payerId: UUID, payeeId: UUID, amount: Double, currency: String = "USD", note: String? = nil) async {
        isLoading = true
        errorMessage = nil
        
        do {
            let settlement = Settlement(
                groupId: groupId,
                payerId: payerId,
                payeeId: payeeId,
                amount: amount,
                currency: currency,
                note: note
            )
            
            _ = try await supabaseService.createSettlement(settlement: settlement)
            
            // Recalculate balances
            await calculateGroupBalances(groupId: groupId)
            
            HapticFeedback.success.generate()
        } catch {
            self.errorMessage = error.localizedDescription
            HapticFeedback.error.generate()
        }
        
        isLoading = false
    }
    
    // MARK: - Delete Group
    
    func deleteGroup(groupId: UUID) async {
        isLoading = true
        errorMessage = nil
        
        do {
            try await supabaseService.deleteGroup(id: groupId)
            self.groups.removeAll { $0.id == groupId }
            HapticFeedback.success.generate()
        } catch {
            self.errorMessage = error.localizedDescription
            HapticFeedback.error.generate()
        }
        
        isLoading = false
    }
    
    // MARK: - Leave Group
    
    func leaveGroup(groupId: UUID, userId: UUID) async {
        isLoading = true
        errorMessage = nil
        
        do {
            try await supabaseService.removeMemberFromGroup(groupId: groupId, userId: userId)
            self.groups.removeAll { $0.id == groupId }
            HapticFeedback.success.generate()
        } catch {
            self.errorMessage = error.localizedDescription
            HapticFeedback.error.generate()
        }
        
        isLoading = false
    }
    
    // MARK: - Get Optimized Settlements
    
    func getOptimizedSettlements(for groupId: UUID) -> [SettlementTransaction] {
        return SettlementAlgorithm.optimizeSettlements(balances: groupBalances)
    }
}
