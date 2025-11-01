//
//  AddMemberSheet.swift
//  BillSplitr
//
//  Created on 2025
//

import SwiftUI
import Combine

struct AddMemberSheet: View {
    @Environment(\.dismiss) var dismiss
    @StateObject private var viewModel = AddMemberViewModel()
    
    let group: Group
    
    @State private var memberEmail = ""
    
    var body: some View {
        NavigationStack {
            VStack(spacing: K.Spacing.xl) {
                // Header
                VStack(spacing: K.Spacing.md) {
                    ZStack {
                        Circle()
                            .fill(Color.appPrimary.opacity(0.2))
                            .frame(width: 80, height: 80)
                        
                        Image(systemName: "person.badge.plus.fill")
                            .font(.system(size: 36))
                            .foregroundColor(.appPrimary)
                    }
                    
                    Text("Üye Davet Et")
                        .font(.title2.bold())
                        .foregroundColor(.appTextPrimary)
                    
                    Text("E-posta adresi ile arkadaşlarınızı gruba davet edin")
                        .font(.subheadline)
                        .foregroundColor(.appTextSecondary)
                        .multilineTextAlignment(.center)
                }
                .padding()
                
                // Email Input
                VStack(alignment: .leading, spacing: K.Spacing.sm) {
                    Text("E-posta Adresi")
                        .font(.subheadline.bold())
                        .foregroundColor(.appTextPrimary)
                    
                    TextField("ornek@email.com", text: $memberEmail)
                        .textFieldStyle(.plain)
                        .keyboardType(.emailAddress)
                        .autocapitalization(.none)
                        .padding()
                        .background(Color.appCardBackground)
                        .cornerRadius(K.CornerRadius.medium)
                }
                .padding(.horizontal)
                
                // Info Card
                HStack(spacing: K.Spacing.sm) {
                    Image(systemName: "info.circle.fill")
                        .foregroundColor(.appPrimary)
                    
                    Text("Kullanıcı kayıtlıysa direkt gruba eklenecek.")
                        .font(.caption)
                        .foregroundColor(.appTextSecondary)
                }
                .padding()
                .background(Color.appPrimary.opacity(0.1))
                .cornerRadius(K.CornerRadius.medium)
                .padding(.horizontal)
                
                Spacer()
                
                // Invite Button
                Button {
                    inviteMember()
                } label: {
                    if viewModel.isInviting {
                        ProgressView()
                            .tint(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.appPrimary.opacity(0.7))
                            .cornerRadius(K.CornerRadius.medium)
                    } else {
                        Text("Davet Gönder")
                            .font(.headline)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(memberEmail.isEmpty ? Color.gray : Color.appPrimary)
                            .cornerRadius(K.CornerRadius.medium)
                    }
                }
                .disabled(memberEmail.isEmpty || viewModel.isInviting)
                .padding(.horizontal)
                .padding(.bottom)
            }
            .background(Color.appBackground.ignoresSafeArea())
            .navigationTitle("Üye Ekle")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("İptal") {
                        dismiss()
                    }
                }
            }
            .alert("Başarılı", isPresented: $viewModel.showSuccess) {
                Button("Tamam") {
                    dismiss()
                }
            } message: {
                Text(viewModel.successMessage)
            }
            .alert("Hata", isPresented: $viewModel.showError) {
                Button("Tamam") { }
            } message: {
                Text(viewModel.errorMessage)
            }
        }
    }
    
    private func inviteMember() {
        HapticFeedback.light.generate()
        
        Task {
            let success = await viewModel.inviteMember(
                email: memberEmail,
                groupId: group.id
            )
            
            if success {
                HapticFeedback.success.generate()
            }
        }
    }
}

// MARK: - AddMemberViewModel

@MainActor
final class AddMemberViewModel: ObservableObject {
    @Published var isInviting = false
    @Published var showSuccess = false
    @Published var showError = false
    @Published var successMessage = ""
    @Published var errorMessage = ""
    
    private let supabaseService = SupabaseService.shared
    
    func inviteMember(email: String, groupId: UUID) async -> Bool {
        isInviting = true
        
        do {
            let success = try await supabaseService.inviteGroupMember(
                email: email,
                groupId: groupId
            )
            
            if success {
                successMessage = "Üye başarıyla gruba eklendi!"
                showSuccess = true
            }
            
            isInviting = false
            return success
        } catch {
            errorMessage = error.localizedDescription
            showError = true
            isInviting = false
            return false
        }
    }
}
