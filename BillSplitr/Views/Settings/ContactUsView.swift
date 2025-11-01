//
//  ContactUsView.swift
//  BillSplitr
//
//  Created on 2025
//

import SwiftUI
import Combine

struct ContactUsView: View {
    @Environment(\.dismiss) var dismiss
    @StateObject private var viewModel = ContactUsViewModel()
    @State private var subject = ""
    @State private var message = ""
    @State private var attachScreenshot = false
    @State private var expandedFAQ: String?
    
    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Subject", text: $subject)
                    
                    ZStack(alignment: .topLeading) {
                        if message.isEmpty {
                            Text("Describe your issue or feedback...")
                                .foregroundColor(.appTextSecondary)
                                .padding(.top, 8)
                                .padding(.leading, 4)
                        }
                        TextEditor(text: $message)
                            .frame(minHeight: 120)
                    }
                    
                    Toggle("Attach Screenshot", isOn: $attachScreenshot)
                } header: {
                    Text("Your Message")
                }
                
                Section {
                    Button {
                        Task {
                            await viewModel.sendMessage(
                                subject: subject,
                                message: message,
                                attachScreenshot: attachScreenshot
                            )
                            if viewModel.messageSent {
                                dismiss()
                            }
                        }
                    } label: {
                        if viewModel.isSending {
                            HStack {
                                Spacer()
                                ProgressView()
                                Text("Sending...")
                                    .padding(.leading, 8)
                                Spacer()
                            }
                        } else {
                            HStack {
                                Spacer()
                                Text("Send Message")
                                Spacer()
                            }
                        }
                    }
                    .disabled(subject.isEmpty || message.isEmpty || viewModel.isSending)
                }
                
                Section {
                    ForEach(FAQItem.allFAQs) { faq in
                        DisclosureGroup(
                            isExpanded: Binding(
                                get: { expandedFAQ == faq.id.uuidString },
                                set: { isExpanded in
                                    expandedFAQ = isExpanded ? faq.id.uuidString : nil
                                }
                            )
                        ) {
                            Text(faq.answer)
                                .font(.subheadline)
                                .foregroundColor(.appTextSecondary)
                                .padding(.vertical, 8)
                        } label: {
                            Text(faq.question)
                                .font(.subheadline.weight(.semibold))
                                .foregroundColor(.appTextPrimary)
                        }
                    }
                } header: {
                    Text("Frequently Asked Questions")
                }
            }
            .navigationTitle("Contact Us")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
            .alert("Message Sent", isPresented: $viewModel.messageSent) {
                Button("OK") {
                    dismiss()
                }
            } message: {
                Text("Thank you for contacting us. We'll get back to you soon!")
            }
        }
    }
}

struct FAQItem: Identifiable {
    let id = UUID()
    let question: String
    let answer: String
    
    static let allFAQs = [
        FAQItem(
            question: "How do I split expenses?",
            answer: "When adding an expense, you can choose to split it equally, by percentage, custom amounts, or have one person pay the full amount."
        ),
        FAQItem(
            question: "How do I settle debts?",
            answer: "Go to the group's Balances tab and tap 'Settle All' or swipe on individual expenses to settle them."
        ),
        FAQItem(
            question: "Can I use multiple currencies?",
            answer: "Yes! Each expense can be in a different currency. The app will automatically convert amounts based on current exchange rates."
        ),
        FAQItem(
            question: "How do I scan receipts?",
            answer: "Tap the camera icon on the home screen or when adding an expense. The app will automatically extract the amount and description."
        ),
        FAQItem(
            question: "Is my data secure?",
            answer: "Yes! All data is encrypted and stored securely. You can also enable Face ID/Touch ID for additional security."
        ),
    ]
}

@MainActor
final class ContactUsViewModel: ObservableObject {
    @Published var isSending = false
    @Published var messageSent = false
    
    private let supabaseService = SupabaseService.shared
    
    func sendMessage(subject: String, message: String, attachScreenshot: Bool) async {
        isSending = true
        
        do {
            try await supabaseService.sendSupportMessage(
                subject: subject,
                message: message,
                attachScreenshot: attachScreenshot
            )
            messageSent = true
        } catch {
            print("Error sending message: \(error)")
        }
        
        isSending = false
    }
}
