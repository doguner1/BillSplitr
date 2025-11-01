//
//  CreateGroupView.swift
//  BillSplitr
//
//  Created on 2025
//

import SwiftUI
import Combine

struct CreateGroupView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var authViewModel: AuthViewModel
    @StateObject private var viewModel = CreateGroupViewModel()
    
    @State private var groupName = ""
    @State private var groupDescription = ""
    @State private var selectedIcon = "🏠"
    @State private var selectedColor = "#5B7FFF"
    @State private var showIconPicker = false
    
    private let availableIcons = ["🏠", "✈️", "🍕", "🎉", "💼", "🎓", "🏖️", "🎮", "🍔", "🎬", "⚽️", "🎵", "📚", "🚗", "🏋️", "🎨"]
    
    private let availableColors = [
        "#5B7FFF", "#7C3AED", "#10B981", "#F59E0B", 
        "#EF4444", "#EC4899", "#8B5CF6", "#06B6D4",
        "#14B8A6", "#F97316", "#84CC16", "#6366F1"
    ]
    
    var body: some View {
        NavigationStack {
            Form {
                Section {
                    // Icon & Color Picker
                    HStack {
                        Spacer()
                        VStack(spacing: K.Spacing.md) {
                            ZStack {
                                Circle()
                                    .fill(Color(hex: selectedColor).opacity(0.2))
                                    .frame(width: 100, height: 100)
                                
                                Text(selectedIcon)
                                    .font(.system(size: 50))
                            }
                            .onTapGesture {
                                showIconPicker = true
                            }
                            
                            Text("Tap to change")
                                .font(.caption)
                                .foregroundColor(.appTextSecondary)
                        }
                        Spacer()
                    }
                    .listRowBackground(Color.clear)
                } header: {
                    Text("Group Icon")
                }
                
                Section {
                    TextField("Group Name", text: $groupName)
                    
                    TextField("Description (Optional)", text: $groupDescription, axis: .vertical)
                        .lineLimit(3...5)
                } header: {
                    Text("Group Details")
                }
                
                Section {
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 60))], spacing: 12) {
                        ForEach(availableColors, id: \.self) { color in
                            Circle()
                                .fill(Color(hex: color))
                                .frame(width: 50, height: 50)
                                .overlay(
                                    Circle()
                                        .stroke(Color.white, lineWidth: selectedColor == color ? 3 : 0)
                                )
                                .onTapGesture {
                                    selectedColor = color
                                }
                        }
                    }
                    .padding(.vertical, 8)
                } header: {
                    Text("Color Theme")
                }
                
                Section {
                    Button {
                        createGroup()
                    } label: {
                        if viewModel.isCreating {
                            HStack {
                                Spacer()
                                ProgressView()
                                Text("Creating...")
                                    .padding(.leading, 8)
                                Spacer()
                            }
                        } else {
                            HStack {
                                Spacer()
                                Text("Create Group")
                                Spacer()
                            }
                        }
                    }
                    .disabled(groupName.isEmpty || viewModel.isCreating)
                }
            }
            .navigationTitle("New Group")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
            .sheet(isPresented: $showIconPicker) {
                IconPickerSheet(selectedIcon: $selectedIcon, icons: availableIcons)
            }
            .alert("Error", isPresented: $viewModel.showError) {
                Button("OK") { }
            } message: {
                Text(viewModel.errorMessage)
            }
        }
    }
    
    private func createGroup() {
        guard let userId = authViewModel.currentUser?.id else {
            print("❌ No user ID found!")
            return
        }
        
        print("✅ Creating group with user ID: \(userId)")
        print("✅ Group name: \(groupName)")
        print("✅ Icon: \(selectedIcon)")
        print("✅ Color: \(selectedColor)")
        
        Task {
            let success = await viewModel.createGroup(
                name: groupName,
                description: groupDescription.isEmpty ? nil : groupDescription,
                icon: selectedIcon,
                color: selectedColor,
                createdBy: userId
            )
            
            if success {
                print("✅ Group created successfully!")
                dismiss()
            } else {
                print("❌ Group creation failed: \(viewModel.errorMessage)")
            }
        }
    }
}

struct IconPickerSheet: View {
    @Environment(\.dismiss) var dismiss
    @Binding var selectedIcon: String
    let icons: [String]
    
    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 70))], spacing: 16) {
                    ForEach(icons, id: \.self) { icon in
                        Button {
                            selectedIcon = icon
                            dismiss()
                        } label: {
                            Text(icon)
                                .font(.system(size: 40))
                                .frame(width: 70, height: 70)
                                .background(
                                    RoundedRectangle(cornerRadius: 12)
                                        .fill(selectedIcon == icon ? Color.appPrimary.opacity(0.2) : Color.appCardBackground)
                                )
                        }
                    }
                }
                .padding()
            }
            .navigationTitle("Choose Icon")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
}

@MainActor
final class CreateGroupViewModel: ObservableObject {
    @Published var isCreating = false
    @Published var showError = false
    @Published var errorMessage = ""
    
    private let supabaseService = SupabaseService.shared
    
    func createGroup(name: String, description: String?, icon: String, color: String, createdBy: UUID) async -> Bool {
        isCreating = true
        
        do {
            try await supabaseService.createGroup(
                name: name,
                description: description,
                icon: icon,
                color: color,
                createdBy: createdBy
            )
            isCreating = false
            return true
        } catch {
            errorMessage = error.localizedDescription
            showError = true
            isCreating = false
            return false
        }
    }
}
