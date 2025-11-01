//
//  GroupsView.swift
//  BillSplitr
//
//  Created on 2025
//

import SwiftUI

struct GroupsView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @StateObject private var viewModel = GroupViewModel()
    @State private var showCreateGroup = false
    @State private var showEditGroup: Group?
    @State private var showDeleteAlert: Group?
    @State private var showLeaveAlert: Group?
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.appBackground.ignoresSafeArea()
                
                ScrollView {
                    LazyVStack(spacing: K.Spacing.md) {
                        ForEach(viewModel.groups) { group in
                            NavigationLink(destination: GroupDetailView(group: group)) {
                                GroupCard(group: group)
                            }
                            .contextMenu {
                                if group.createdBy == authViewModel.currentUser?.id {
                                    Button {
                                        showEditGroup = group
                                    } label: {
                                        Label("Edit Group", systemImage: "pencil")
                                    }
                                    
                                    Button(role: .destructive) {
                                        showDeleteAlert = group
                                    } label: {
                                        Label("Delete Group", systemImage: "trash")
                                    }
                                } else {
                                    Button(role: .destructive) {
                                        showLeaveAlert = group
                                    } label: {
                                        Label("Leave Group", systemImage: "rectangle.portrait.and.arrow.right")
                                    }
                                }
                            }
                        }
                    }
                    .padding()
                }
                
                if viewModel.groups.isEmpty {
                    EmptyStateView(
                        icon: "person.2.circle",
                        title: "No Groups Yet",
                        message: "Create your first group to start splitting expenses with friends",
                        actionTitle: "Create Group",
                        action: { showCreateGroup = true }
                    )
                }
            }
            .navigationTitle("Groups")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showCreateGroup = true }) {
                        Image(systemName: "plus.circle.fill")
                            .font(.title3)
                            .foregroundColor(.appPrimary)
                    }
                }
            }
            .sheet(isPresented: $showCreateGroup) {
                CreateGroupView()
                    .environmentObject(authViewModel)
                    .onDisappear {
                        Task {
                            await viewModel.fetchGroups()
                        }
                    }
            }
            .sheet(item: $showEditGroup) { group in
                EditGroupView(group: group)
                    .environmentObject(authViewModel)
            }
            .alert("Delete Group", isPresented: Binding(
                get: { showDeleteAlert != nil },
                set: { if !$0 { showDeleteAlert = nil } }
            )) {
                Button("Cancel", role: .cancel) {
                    showDeleteAlert = nil
                }
                Button("Delete", role: .destructive) {
                    if let group = showDeleteAlert {
                        Task {
                            await viewModel.deleteGroup(groupId: group.id)
                            showDeleteAlert = nil
                        }
                    }
                }
            } message: {
                Text("Are you sure you want to delete this group? All expenses and data will be permanently deleted.")
            }
            .alert("Leave Group", isPresented: Binding(
                get: { showLeaveAlert != nil },
                set: { if !$0 { showLeaveAlert = nil } }
            )) {
                Button("Cancel", role: .cancel) {
                    showLeaveAlert = nil
                }
                Button("Leave", role: .destructive) {
                    if let group = showLeaveAlert, let userId = authViewModel.currentUser?.id {
                        Task {
                            await viewModel.leaveGroup(groupId: group.id, userId: userId)
                            showLeaveAlert = nil
                        }
                    }
                }
            } message: {
                Text("Are you sure you want to leave this group? You will lose access to all group expenses.")
            }
            .task {
                await viewModel.fetchGroups()
            }
            .refreshable {
                await viewModel.fetchGroups()
            }
        }
    }
}

// MARK: - Group Card

struct GroupCard: View {
    let group: Group
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Icon & Name
            HStack(spacing: 12) {
                Text(group.icon)
                    .font(.system(size: 36))
                    .frame(width: 50, height: 50)
                    .background(Color(hex: group.color).opacity(0.15))
                    .cornerRadius(12)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(group.name)
                        .font(.headline)
                        .foregroundColor(.appTextPrimary)
                        .lineLimit(1)
                    
                    HStack(spacing: 4) {
                        Image(systemName: "person.2.fill")
                            .font(.caption2)
                        Text("\(group.members?.count ?? 0)")
                            .font(.caption)
                    }
                    .foregroundColor(.appTextSecondary)
                }
                
                Spacer()
            }
            
            Divider()
            
            // Stats
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Balance")
                        .font(.caption2)
                        .foregroundColor(.appTextSecondary)
                    
                    if let balance = group.totalBalance {
                        Text(balance.formatAsCurrency(code: "TRY"))
                            .font(.subheadline.bold())
                            .foregroundColor(balance >= 0 ? .appSuccess : .appError)
                    } else {
                        Text("₺0,00")
                            .font(.subheadline.bold())
                            .foregroundColor(.appTextSecondary)
                    }
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 4) {
                    Text("Expenses")
                        .font(.caption2)
                        .foregroundColor(.appTextSecondary)
                    
                    Text("\(group.totalExpensesCount ?? 0)")
                        .font(.subheadline.bold())
                        .foregroundColor(.appTextPrimary)
                }
            }
        }
        .padding()
        .background(Color.appCardBackground)
        .cornerRadius(16)
        .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 2)
    }
}

// MARK: - Preview

struct GroupsView_Previews: PreviewProvider {
    static var previews: some View {
        GroupsView()
    }
}
