//
//  AboutView.swift
//  BillSplitr
//
//  Created on 2025
//

import SwiftUI

struct AboutView: View {
    @Environment(\.dismiss) var dismiss
    
    private let appVersion = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0.0"
    private let buildNumber = Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "1"
    
    var body: some View {
        NavigationStack {
            List {
                Section {
                    HStack {
                        Spacer()
                        VStack(spacing: K.Spacing.md) {
                            // App Icon
                            RoundedRectangle(cornerRadius: 20)
                                .fill(
                                    LinearGradient(
                                        colors: [Color.appPrimary, Color.appSecondary],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .frame(width: 100, height: 100)
                                .overlay(
                                    Image(systemName: "dollarsign.circle.fill")
                                        .font(.system(size: 50))
                                        .foregroundColor(.white)
                                )
                            
                            Text("BillSplitr")
                                .font(.title2.bold())
                                .foregroundColor(.appTextPrimary)
                            
                            Text("Version \(appVersion) (\(buildNumber))")
                                .font(.subheadline)
                                .foregroundColor(.appTextSecondary)
                        }
                        .padding(.vertical, K.Spacing.lg)
                        Spacer()
                    }
                }
                .listRowBackground(Color.clear)
                
                Section {
                    Button {
                        // TODO: Show release notes
                    } label: {
                        HStack {
                            Image(systemName: "doc.text")
                                .foregroundColor(.appPrimary)
                            Text("Release Notes")
                                .foregroundColor(.appTextPrimary)
                            Spacer()
                            Image(systemName: "chevron.right")
                                .font(.caption)
                                .foregroundColor(.appTextSecondary)
                        }
                    }
                } header: {
                    Text("What's New")
                }
                
                Section {
                    Link(destination: URL(string: "https://billsplitr.com/terms")!) {
                        HStack {
                            Image(systemName: "doc.plaintext")
                                .foregroundColor(.appPrimary)
                            Text("Terms of Service")
                                .foregroundColor(.appTextPrimary)
                            Spacer()
                            Image(systemName: "arrow.up.right")
                                .font(.caption)
                                .foregroundColor(.appTextSecondary)
                        }
                    }
                    
                    Link(destination: URL(string: "https://billsplitr.com/privacy")!) {
                        HStack {
                            Image(systemName: "hand.raised")
                                .foregroundColor(.appPrimary)
                            Text("Privacy Policy")
                                .foregroundColor(.appTextPrimary)
                            Spacer()
                            Image(systemName: "arrow.up.right")
                                .font(.caption)
                                .foregroundColor(.appTextSecondary)
                        }
                    }
                    
                    Button {
                        // TODO: Show licenses
                    } label: {
                        HStack {
                            Image(systemName: "doc.on.doc")
                                .foregroundColor(.appPrimary)
                            Text("Open Source Licenses")
                                .foregroundColor(.appTextPrimary)
                            Spacer()
                            Image(systemName: "chevron.right")
                                .font(.caption)
                                .foregroundColor(.appTextSecondary)
                        }
                    }
                } header: {
                    Text("Legal")
                }
                
                Section {
                    Button {
                        rateApp()
                    } label: {
                        HStack {
                            Image(systemName: "star.fill")
                                .foregroundColor(.appWarning)
                            Text("Rate on App Store")
                                .foregroundColor(.appTextPrimary)
                            Spacer()
                            Image(systemName: "arrow.up.right")
                                .font(.caption)
                                .foregroundColor(.appTextSecondary)
                        }
                    }
                    
                    Button {
                        shareApp()
                    } label: {
                        HStack {
                            Image(systemName: "square.and.arrow.up")
                                .foregroundColor(.appPrimary)
                            Text("Share App")
                                .foregroundColor(.appTextPrimary)
                            Spacer()
                            Image(systemName: "chevron.right")
                                .font(.caption)
                                .foregroundColor(.appTextSecondary)
                        }
                    }
                } header: {
                    Text("Support Us")
                }
                
                Section {
                    SocialMediaLink(
                        icon: "globe",
                        title: "Website",
                        url: "https://billsplitr.com",
                        color: .appPrimary
                    )
                    
                    SocialMediaLink(
                        icon: "envelope.fill",
                        title: "Email",
                        url: "mailto:support@billsplitr.com",
                        color: .appSecondary
                    )
                    
                    SocialMediaLink(
                        icon: "message.fill",
                        title: "Twitter",
                        url: "https://twitter.com/billsplitr",
                        color: .blue
                    )
                    
                    SocialMediaLink(
                        icon: "camera.fill",
                        title: "Instagram",
                        url: "https://instagram.com/billsplitr",
                        color: .pink
                    )
                } header: {
                    Text("Connect With Us")
                }
                
                Section {
                    HStack {
                        Spacer()
                        VStack(spacing: 4) {
                            Text("Made with ❤️")
                                .font(.caption)
                                .foregroundColor(.appTextSecondary)
                            Text("© 2025 BillSplitr")
                                .font(.caption2)
                                .foregroundColor(.appTextSecondary)
                        }
                        Spacer()
                    }
                }
                .listRowBackground(Color.clear)
            }
            .navigationTitle("About")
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
    
    private func rateApp() {
        if let url = URL(string: "https://apps.apple.com/app/idXXXXXXXXXX?action=write-review") {
            UIApplication.shared.open(url)
        }
    }
    
    private func shareApp() {
        let activityVC = UIActivityViewController(
            activityItems: ["Check out BillSplitr - The best way to split expenses with friends!", URL(string: "https://billsplitr.com")!],
            applicationActivities: nil
        )
        
        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
           let window = windowScene.windows.first,
           let rootVC = window.rootViewController {
            rootVC.present(activityVC, animated: true)
        }
    }
}

struct SocialMediaLink: View {
    let icon: String
    let title: String
    let url: String
    let color: Color
    
    var body: some View {
        Link(destination: URL(string: url)!) {
            HStack {
                Image(systemName: icon)
                    .foregroundColor(color)
                Text(title)
                    .foregroundColor(.appTextPrimary)
                Spacer()
                Image(systemName: "arrow.up.right")
                    .font(.caption)
                    .foregroundColor(.appTextSecondary)
            }
        }
    }
}
