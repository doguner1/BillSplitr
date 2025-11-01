//
//  OCRService.swift
//  BillSplitr
//
//  Created on 2025
//

import Foundation
import Vision
import UIKit

class OCRService {
    static let shared = OCRService()
    
    private init() {}
    
    // MARK: - Text Extraction
    
    /// Extract all text from an image using Vision framework
    func extractTextFromImage(_ image: UIImage) async throws -> String {
        guard let cgImage = image.cgImage else {
            throw OCRError.invalidImage
        }
        
        return try await withCheckedThrowingContinuation { continuation in
            let requestHandler = VNImageRequestHandler(cgImage: cgImage, options: [:])
            let request = VNRecognizeTextRequest { request, error in
                if let error = error {
                    continuation.resume(throwing: error)
                    return
                }
                
                guard let observations = request.results as? [VNRecognizedTextObservation] else {
                    continuation.resume(throwing: OCRError.noTextFound)
                    return
                }
                
                let recognizedText = observations.compactMap { observation in
                    observation.topCandidates(1).first?.string
                }.joined(separator: "\n")
                
                continuation.resume(returning: recognizedText)
            }
            
            // Configure for better accuracy
            request.recognitionLevel = .accurate
            request.usesLanguageCorrection = true
            
            do {
                try requestHandler.perform([request])
            } catch {
                continuation.resume(throwing: error)
            }
        }
    }
    
    // MARK: - Amount Extraction
    
    /// Extract monetary amount from text using regex patterns
    func extractAmountFromText(_ text: String) -> Double? {
        // Common patterns for amounts:
        // $45.99, 45.99, €45,99, 45,99 TL, TOTAL: 45.99, etc.
        
        let patterns = [
            // Pattern 1: Currency symbol followed by number (e.g., $45.99, €45,99)
            "[$€£¥₺]\\s*([0-9]{1,3}(?:[,.]?[0-9]{3})*(?:[.,][0-9]{2}))",
            
            // Pattern 2: Number followed by currency code (e.g., 45.99 USD, 45,99 TL)
            "([0-9]{1,3}(?:[,.]?[0-9]{3})*(?:[.,][0-9]{2}))\\s*(?:USD|EUR|GBP|TRY|TL)",
            
            // Pattern 3: TOTAL/AMOUNT keywords (e.g., TOTAL: 45.99, Amount: 45.99)
            "(?:TOTAL|AMOUNT|SUM|TOPLAM|TUTAR)[:\\s]*([0-9]{1,3}(?:[,.]?[0-9]{3})*(?:[.,][0-9]{2}))",
            
            // Pattern 4: Standalone number with decimal (e.g., 45.99, 45,99)
            "\\b([0-9]{1,3}(?:[,.]?[0-9]{3})*[.,][0-9]{2})\\b"
        ]
        
        for pattern in patterns {
            if let amount = findAmount(in: text, pattern: pattern) {
                return amount
            }
        }
        
        return nil
    }
    
    private func findAmount(in text: String, pattern: String) -> Double? {
        guard let regex = try? NSRegularExpression(pattern: pattern, options: [.caseInsensitive]) else {
            return nil
        }
        
        let range = NSRange(text.startIndex..., in: text)
        let matches = regex.matches(in: text, range: range)
        
        // Get all potential amounts
        var amounts: [Double] = []
        
        for match in matches {
            // Try to extract the number group (usually group 1)
            if match.numberOfRanges > 1 {
                let numberRange = match.range(at: 1)
                if let swiftRange = Range(numberRange, in: text) {
                    let numberString = String(text[swiftRange])
                    if let amount = parseAmount(numberString) {
                        amounts.append(amount)
                    }
                }
            }
        }
        
        // Return the largest amount found (usually the total)
        return amounts.max()
    }
    
    private func parseAmount(_ string: String) -> Double? {
        // Normalize the string: replace comma with dot for decimal
        var normalized = string.replacingOccurrences(of: " ", with: "")
        
        // Determine if comma is decimal separator or thousands separator
        let commaCount = normalized.components(separatedBy: ",").count - 1
        let dotCount = normalized.components(separatedBy: ".").count - 1
        
        if commaCount == 1 && dotCount == 0 {
            // Comma is decimal separator (e.g., 45,99)
            normalized = normalized.replacingOccurrences(of: ",", with: ".")
        } else if commaCount > 0 && dotCount > 0 {
            // Both present - comma is thousands separator (e.g., 1,234.56)
            normalized = normalized.replacingOccurrences(of: ",", with: "")
        } else if commaCount > 1 {
            // Multiple commas - thousands separator (e.g., 1,234,567)
            normalized = normalized.replacingOccurrences(of: ",", with: "")
        }
        
        return Double(normalized)
    }
    
    // MARK: - Smart Extraction
    
    /// Extract both amount and description from receipt image
    func smartExtractExpenseDetails(from image: UIImage) async throws -> (amount: Double?, description: String?) {
        let text = try await extractTextFromImage(image)
        let amount = extractAmountFromText(text)
        
        // Try to extract merchant/description from first few lines
        let lines = text.components(separatedBy: "\n").filter { !$0.isEmpty }
        let description = lines.first ?? "Receipt"
        
        return (amount, description)
    }
    
    /// Extract date from receipt text
    func extractDateFromText(_ text: String) -> Date? {
        let datePatterns = [
            "\\d{1,2}/\\d{1,2}/\\d{2,4}",  // MM/DD/YYYY or DD/MM/YYYY
            "\\d{1,2}-\\d{1,2}-\\d{2,4}",  // MM-DD-YYYY or DD-MM-YYYY
            "\\d{4}-\\d{1,2}-\\d{1,2}"     // YYYY-MM-DD
        ]
        
        for pattern in datePatterns {
            if let dateString = findPattern(in: text, pattern: pattern),
               let date = parseDate(dateString) {
                return date
            }
        }
        
        return nil
    }
    
    private func findPattern(in text: String, pattern: String) -> String? {
        guard let regex = try? NSRegularExpression(pattern: pattern) else {
            return nil
        }
        
        let range = NSRange(text.startIndex..., in: text)
        if let match = regex.firstMatch(in: text, range: range),
           let swiftRange = Range(match.range, in: text) {
            return String(text[swiftRange])
        }
        
        return nil
    }
    
    private func parseDate(_ string: String) -> Date? {
        let formatters = [
            "MM/dd/yyyy", "dd/MM/yyyy",
            "MM-dd-yyyy", "dd-MM-yyyy",
            "yyyy-MM-dd"
        ]
        
        for format in formatters {
            let formatter = DateFormatter()
            formatter.dateFormat = format
            if let date = formatter.date(from: string) {
                return date
            }
        }
        
        return nil
    }
}

// MARK: - OCR Error

enum OCRError: Error, LocalizedError {
    case invalidImage
    case noTextFound
    case processingFailed
    
    var errorDescription: String? {
        switch self {
        case .invalidImage:
            return "Invalid image format"
        case .noTextFound:
            return "No text found in image"
        case .processingFailed:
            return "Failed to process image"
        }
    }
}
