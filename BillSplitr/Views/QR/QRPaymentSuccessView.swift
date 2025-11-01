//
//  QRPaymentSuccessView.swift
//  BillSplitr
//
//  Created on 2025
//

import SwiftUI

struct QRPaymentSuccessView: View {
    let amount: Decimal
    let merchantName: String
    
    @State private var showCheckmark = false
    @State private var showConfetti = false
    
    var body: some View {
        ZStack {
            Color.appBackground.ignoresSafeArea()
            
            VStack(spacing: K.Spacing.xl) {
                Spacer()
                
                // Success Animation
                successAnimation
                
                // Success Message
                VStack(spacing: K.Spacing.md) {
                    Text("Ödeme Başarılı!")
                        .font(.title.bold())
                        .foregroundColor(.appTextPrimary)
                    
                    Text("₺\(amount.formatted()) ödendi")
                        .font(.title2)
                        .foregroundColor(.appSuccess)
                    
                    Text(merchantName)
                        .font(.subheadline)
                        .foregroundColor(.appTextSecondary)
                }
                
                Spacer()
                
                // Receipt Info
                receiptInfo
            }
            .padding()
            
            // Confetti Effect
            if showConfetti {
                ConfettiView()
            }
        }
        .onAppear {
            withAnimation(.spring(response: 0.6, dampingFraction: 0.7)) {
                showCheckmark = true
            }
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                showConfetti = true
            }
        }
    }
    
    // MARK: - Success Animation
    
    private var successAnimation: some View {
        ZStack {
            // Background Circle
            Circle()
                .fill(Color.appSuccess.opacity(0.2))
                .frame(width: 120, height: 120)
                .scaleEffect(showCheckmark ? 1.0 : 0.5)
            
            // Checkmark
            Image(systemName: "checkmark")
                .font(.system(size: 60, weight: .bold))
                .foregroundColor(.appSuccess)
                .scaleEffect(showCheckmark ? 1.0 : 0.5)
                .opacity(showCheckmark ? 1.0 : 0.0)
        }
    }
    
    // MARK: - Receipt Info
    
    private var receiptInfo: some View {
        VStack(spacing: K.Spacing.sm) {
            HStack {
                Image(systemName: "doc.text.fill")
                    .foregroundColor(.appPrimary)
                
                Text("Makbuz e-posta adresinize gönderildi")
                    .font(.caption)
                    .foregroundColor(.appTextSecondary)
            }
            
            Text("İşlem geçmişinizden detayları görüntüleyebilirsiniz")
                .font(.caption)
                .foregroundColor(.appTextSecondary)
                .multilineTextAlignment(.center)
        }
        .padding()
        .background(Color.appCardBackground)
        .cornerRadius(K.CornerRadius.medium)
    }
}

// MARK: - Confetti View

struct ConfettiView: View {
    @State private var confettiPieces: [ConfettiPiece] = []
    
    var body: some View {
        ZStack {
            ForEach(confettiPieces) { piece in
                ConfettiPieceView(piece: piece)
            }
        }
        .onAppear {
            generateConfetti()
        }
    }
    
    private func generateConfetti() {
        let colors: [Color] = [.appPrimary, .appSecondary, .appSuccess, .yellow, .pink, .purple]
        
        for i in 0..<50 {
            let piece = ConfettiPiece(
                id: i,
                color: colors.randomElement() ?? .appPrimary,
                x: CGFloat.random(in: 0...UIScreen.main.bounds.width),
                y: -50,
                rotation: Double.random(in: 0...360),
                scale: CGFloat.random(in: 0.5...1.5)
            )
            confettiPieces.append(piece)
        }
    }
}

struct ConfettiPiece: Identifiable {
    let id: Int
    let color: Color
    var x: CGFloat
    var y: CGFloat
    var rotation: Double
    var scale: CGFloat
}

struct ConfettiPieceView: View {
    let piece: ConfettiPiece
    @State private var yOffset: CGFloat = 0
    @State private var rotation: Double = 0
    
    var body: some View {
        Circle()
            .fill(piece.color)
            .frame(width: 10, height: 10)
            .scaleEffect(piece.scale)
            .rotationEffect(.degrees(rotation))
            .position(x: piece.x, y: piece.y + yOffset)
            .onAppear {
                withAnimation(.linear(duration: 3)) {
                    yOffset = UIScreen.main.bounds.height + 100
                    rotation = Double.random(in: 360...720)
                }
            }
    }
}
