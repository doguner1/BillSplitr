//
//  AppearanceSettingsView.swift
//  BillSplitr
//
//  Created on 2025
//

import SwiftUI
import Combine

struct AppearanceSettingsView: View {
    @Environment(\.dismiss) var dismiss
    @StateObject private var viewModel = AppearanceSettingsViewModel()
    @Environment(\.colorScheme) var systemColorScheme
    
    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Picker("Theme Mode", selection: $viewModel.themeMode) {
                        Label("Light", systemImage: "sun.max.fill")
                            .tag("light")
                        Label("Dark", systemImage: "moon.fill")
                            .tag("dark")
                        Label("System", systemImage: "circle.lefthalf.filled")
                            .tag("system")
                    }
                    .pickerStyle(.inline)
                } header: {
                    Text("Theme")
                } footer: {
                    Text("Choose your preferred theme mode")
                }
                
                Section {
                    HStack {
                        Text("Current Theme")
                        Spacer()
                        Text(currentThemeText)
                            .foregroundColor(.appTextSecondary)
                    }
                    
                    // Theme Preview
                    VStack(spacing: K.Spacing.md) {
                        HStack(spacing: K.Spacing.md) {
                            ThemePreviewCard(
                                title: "Light",
                                isSelected: viewModel.themeMode == "light",
                                backgroundColor: .white,
                                textColor: .black
                            ) {
                                viewModel.themeMode = "light"
                            }
                            
                            ThemePreviewCard(
                                title: "Dark",
                                isSelected: viewModel.themeMode == "dark",
                                backgroundColor: Color(hex: "#1C1C1E"),
                                textColor: .white
                            ) {
                                viewModel.themeMode = "dark"
                            }
                        }
                        
                        ThemePreviewCard(
                            title: "System",
                            isSelected: viewModel.themeMode == "system",
                            backgroundColor: systemColorScheme == .dark ? Color(hex: "#1C1C1E") : .white,
                            textColor: systemColorScheme == .dark ? .white : .black
                        ) {
                            viewModel.themeMode = "system"
                        }
                    }
                    .padding(.vertical, K.Spacing.sm)
                } header: {
                    Text("Preview")
                }
                
                Section {
                    Toggle("Reduce Motion", isOn: $viewModel.reduceMotion)
                    Toggle("Reduce Transparency", isOn: $viewModel.reduceTransparency)
                } header: {
                    Text("Accessibility")
                } footer: {
                    Text("Reduce animations and transparency effects")
                }
                
                Section {
                    Picker("Font Size", selection: $viewModel.fontSize) {
                        Text("Small").tag("small")
                        Text("Medium").tag("medium")
                        Text("Large").tag("large")
                        Text("Extra Large").tag("xlarge")
                    }
                    
                    HStack {
                        Text("Preview")
                        Spacer()
                        Text("Sample Text")
                            .font(fontForSize(viewModel.fontSize))
                            .foregroundColor(.appTextSecondary)
                    }
                } header: {
                    Text("Text Size")
                }
            }
            .navigationTitle("Appearance")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        Task {
                            await viewModel.saveSettings()
                            dismiss()
                        }
                    }
                    .bold()
                    .disabled(viewModel.isSaving)
                }
            }
            .task {
                await viewModel.loadSettings()
            }
        }
        .preferredColorScheme(viewModel.preferredColorScheme)
    }
    
    private var currentThemeText: String {
        switch viewModel.themeMode {
        case "light": return "Light Mode"
        case "dark": return "Dark Mode"
        default: return "System (\(systemColorScheme == .dark ? "Dark" : "Light"))"
        }
    }
    
    private func fontForSize(_ size: String) -> Font {
        switch size {
        case "small": return .caption
        case "large": return .title3
        case "xlarge": return .title2
        default: return .body
        }
    }
}

struct ThemePreviewCard: View {
    let title: String
    let isSelected: Bool
    let backgroundColor: Color
    let textColor: Color
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: K.Spacing.sm) {
                RoundedRectangle(cornerRadius: K.CornerRadius.medium)
                    .fill(backgroundColor)
                    .frame(height: 80)
                    .overlay(
                        VStack(spacing: 4) {
                            Circle()
                                .fill(textColor.opacity(0.3))
                                .frame(width: 30, height: 30)
                            Rectangle()
                                .fill(textColor.opacity(0.2))
                                .frame(width: 40, height: 8)
                                .cornerRadius(4)
                        }
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: K.CornerRadius.medium)
                            .stroke(isSelected ? Color.appPrimary : Color.clear, lineWidth: 3)
                    )
                
                Text(title)
                    .font(.caption.weight(.semibold))
                    .foregroundColor(isSelected ? .appPrimary : .appTextSecondary)
            }
        }
        .buttonStyle(.plain)
    }
}

@MainActor
final class AppearanceSettingsViewModel: ObservableObject {
    @Published var themeMode = "system"
    @Published var reduceMotion = false
    @Published var reduceTransparency = false
    @Published var fontSize = "medium"
    @Published var isSaving = false
    
    private let supabaseService = SupabaseService.shared
    
    var preferredColorScheme: ColorScheme? {
        switch themeMode {
        case "light": return .light
        case "dark": return .dark
        default: return nil
        }
    }
    
    func loadSettings() async {
        do {
            let settings = try await supabaseService.fetchAppearanceSettings()
            themeMode = settings.themeMode
            reduceMotion = settings.reduceMotion
            reduceTransparency = settings.reduceTransparency
            fontSize = settings.fontSize
        } catch {
            print("Error loading appearance settings: \(error)")
        }
    }
    
    func saveSettings() async {
        isSaving = true
        
        do {
            try await supabaseService.updateAppearanceSettings(
                themeMode: themeMode,
                reduceMotion: reduceMotion,
                reduceTransparency: reduceTransparency,
                fontSize: fontSize
            )
        } catch {
            print("Error saving appearance settings: \(error)")
        }
        
        isSaving = false
    }
}
