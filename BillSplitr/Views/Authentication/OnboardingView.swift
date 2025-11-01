//
//  OnboardingView.swift
//  BillSplitr
//
//  Created on 2025
//

import SwiftUI

struct OnboardingView: View {
    @AppStorage("hasSeenOnboarding") private var hasSeenOnboarding = false
    @State private var currentPage = 0
    
    private let pages: [OnboardingPage] = [
        OnboardingPage(
            icon: "dollarsign.circle.fill",
            title: "Split Expenses Easily",
            description: "Share costs with roommates, friends, or family. Track who owes what in real-time.",
            color: .appPrimary
        ),
        OnboardingPage(
            icon: "chart.bar.fill",
            title: "Automatic Balance Calculation",
            description: "Smart algorithms calculate debts and simplify settlements with minimal transactions.",
            color: .appSecondary
        ),
        OnboardingPage(
            icon: "camera.fill",
            title: "Scan Receipts Instantly",
            description: "Use your camera to scan receipts and automatically extract amounts with OCR technology.",
            color: .appSuccess
        )
    ]
    
    var body: some View {
        ZStack {
            // Background gradient
            LinearGradient(
                colors: [
                    Color.appBackground,
                    Color.appPrimary.opacity(0.18),
                    Color.appSecondary.opacity(0.12)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            .overlay(backgroundOrbs)
            
            VStack(spacing: 0) {
                // Skip button
                HStack {
                    Spacer()
                    Button("Skip") {
                        completeOnboarding()
                    }

                    .foregroundColor(.appTextSecondary)
                    .padding()
                }
                
                // Page content
                TabView(selection: $currentPage) {
                    ForEach(0..<pages.count, id: \.self) { index in
                        OnboardingPageView(page: pages[index])
                            .tag(index)
                            .padding(.horizontal, K.Spacing.xl)
                            .padding(.bottom, K.Spacing.xl)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                .indexViewStyle(.page(backgroundDisplayMode: .never))
                
                // Bottom section
                VStack(spacing: K.Spacing.lg) {
                    // Page indicator (custom)
                    HStack(spacing: K.Spacing.sm) {
                        ForEach(0..<pages.count, id: \.self) { index in
                            Circle()
                                .fill(currentPage == index ? Color.appPrimary : Color.gray.opacity(0.3))
                                .frame(width: currentPage == index ? 24 : 8, height: 8)
                                .animation(.spring(response: K.Animations.springResponse, dampingFraction: K.Animations.springDamping), value: currentPage)
                        }
                    }
                    .padding(.bottom, K.Spacing.md)
                    
                    // Action button
                    if currentPage == pages.count - 1 {
                        CustomButton(
                            title: "Get Started",
                            icon: "arrow.right",
                            style: .primary,
                            action: completeOnboarding
                        )
                        .padding(.horizontal, K.Spacing.xl)
                        .transition(.move(edge: .trailing).combined(with: .opacity))
                    } else {
                        CustomButton(
                            title: "Next",
                            icon: "arrow.right",
                            style: .primary,
                            action: {
                                withAnimation {
                                    currentPage += 1
                                }
                            }
                        )
                        .padding(.horizontal, K.Spacing.xl)
                        .transition(.move(edge: .trailing).combined(with: .opacity))
                    }
                }
                .padding(.bottom, K.Spacing.xl)
            }
        }
    }
    
    private func completeOnboarding() {
        HapticFeedback.success.generate()
        withAnimation {
            hasSeenOnboarding = true
        }
    }
    
    private var backgroundOrbs: some View {
        ZStack {
            Circle()
                .fill(Color.appSecondary.opacity(0.18))
                .frame(width: 320, height: 320)
                .offset(x: -140, y: -220)
                .blur(radius: 40)
            
            Circle()
                .fill(Color.appPrimary.opacity(0.16))
                .frame(width: 280, height: 280)
                .offset(x: 160, y: -100)
                .blur(radius: 35)
            
            Circle()
                .fill(Color.appSuccess.opacity(0.18))
                .frame(width: 340, height: 340)
                .offset(x: 0, y: 240)
                .blur(radius: 45)
        }
    }
}

// MARK: - Onboarding Page View

struct OnboardingPageView: View {
    let page: OnboardingPage
    
    var body: some View {
        VStack(spacing: K.Spacing.xl) {
            Spacer(minLength: K.Spacing.lg)
            
            // Icon
            ZStack {
                RoundedRectangle(cornerRadius: 40, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [page.color.opacity(0.55), page.color.opacity(0.28)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 220, height: 180)
                    .blur(radius: 0.5)
                    .shadow(color: page.color.opacity(0.35), radius: 25, x: 0, y: 15)
                    .overlay(
                        RoundedRectangle(cornerRadius: 40, style: .continuous)
                            .stroke(page.color.opacity(0.35), lineWidth: 1)
                    )
                
                Image(systemName: page.icon)
                    .font(.system(size: 90, weight: .bold))
                    .foregroundStyle(.white)
            }
            .padding(.bottom, K.Spacing.xl)
            
            // Title
            Text(page.title)
                .font(.system(size: 32, weight: .bold))
                .foregroundColor(.appTextPrimary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, K.Spacing.xl)
                .lineSpacing(4)
            
            // Description
            Text(page.description)
                .font(.system(size: 17, weight: .medium))
                .foregroundColor(.appTextSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, K.Spacing.xl)
                .fixedSize(horizontal: false, vertical: true)
                .lineSpacing(3)
            
            Spacer(minLength: K.Spacing.xl)
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: K.CornerRadius.extraLarge, style: .continuous)
                .fill(Color.appCardBackground.opacity(0.9))
                .shadow(color: Color.black.opacity(0.08), radius: 20, x: 0, y: 15)
        )
    }
}

// MARK: - Onboarding Page Model

struct OnboardingPage {
    let icon: String
    let title: String
    let description: String
    let color: Color
}

// MARK: - Preview

struct OnboardingView_Previews: PreviewProvider {
    static var previews: some View {
        OnboardingView()
    }
}
