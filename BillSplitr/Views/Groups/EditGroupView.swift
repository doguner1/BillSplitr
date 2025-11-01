//
//  EditGroupView.swift
//  BillSplitr
//
//  Created on 2025
//

import SwiftUI
import Combine

struct EditGroupView: View {
    @Environment(\.dismiss) var dismiss
    @StateObject private var viewModel: EditGroupViewModel
    
    @State private var groupName: String
    @State private var groupDescription: String
    @State private var selectedIcon: String
    @State private var selectedColor: String
    @State private var showIconPicker = false
    
    private let availableIcons = ["🏠", "✈️", "🍕", "🎉", "💼", "🎓", "🏖️", "🎮", "🍔", "🎬", "⚽️", "🎵", "📚", "🚗", "🏋️", "🎨"]
    
    private let availableColors = [
        "#5B7FFF", "#7C3AED", "#10B981", "#F59E0B", 
        "#EF4444", "#EC4899", "#8B5CF6", "#06B6D4",
        "#14B8A6", "#F97316", "#84CC16", "#6366F1"
    ]
    
    init(group: Group) {
        _viewModel = StateObject(wrappedValue: EditGroupViewModel(group: group))
        _groupName = State(initialValue: group.name)
        _groupDescription = State(initialValue: group.description ?? "")
        _selectedIcon = State(initialValue: group.icon)
        _selectedColor = State(initialValue: group.color)
    }
    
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
                        updateGroup()
                    } label: {
                        if viewModel.isUpdating {
                            HStack {
                                Spacer()
                                ProgressView()
                                Text("Updating...")
                                    .padding(.leading, 8)
                                Spacer()
                            }
                        } else {
                            HStack {
                                Spacer()
                                Text("Save Changes")
                                Spacer()
                            }
                        }
                    }
                    .disabled(groupName.isEmpty || viewModel.isUpdating)
                }
            }
            .navigationTitle("Edit Group")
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
    
    private func updateGroup() {
        Task {
            let success = await viewModel.updateGroup(
                name: groupName,
                description: groupDescription.isEmpty ? nil : groupDescription,
                icon: selectedIcon,
                color: selectedColor
            )
            
            if success {
                dismiss()
            }
        }
    }
}

@MainActor
final class EditGroupViewModel: ObservableObject {
    @Published var isUpdating = false
    @Published var showError = false
    @Published var errorMessage = ""
    
    private let group: Group
    private let supabaseService = SupabaseService.shared
    
    init(group: Group) {
        self.group = group
    }
    
    func updateGroup(name: String, description: String?, icon: String, color: String) async -> Bool {
        isUpdating = true
        
        do {
            try await supabaseService.updateGroup(
                groupId: group.id,
                name: name,
                description: description,
                icon: icon,
                color: color
            )
            isUpdating = false
            return true
        } catch {
            errorMessage = error.localizedDescription
            showError = true
            isUpdating = false
            return false
        }
    }
}
