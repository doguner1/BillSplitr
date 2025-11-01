//
//  QRScannerView.swift
//  BillSplitr
//
//  Created on 2025
//

import SwiftUI
import AVFoundation
import Combine

struct QRScannerView: View {
    @Environment(\.dismiss) var dismiss
    @StateObject private var viewModel = QRScannerViewModel()
    @State private var showPaymentSheet = false
    @State private var scannedPayment: QRPayment?
    
    var body: some View {
        NavigationStack {
            ZStack {
                // Camera Preview
                CameraPreview(session: viewModel.session)
                    .ignoresSafeArea()
                
                // Overlay
                VStack {
                    Spacer()
                    
                    // Scanning Frame
                    scanningFrame
                    
                    Spacer()
                    
                    // Instructions
                    instructionsCard
                    
                    // Demo QR Button
                    demoButton
                }
            }
            .navigationTitle("QR Kod Tara")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("İptal") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        viewModel.toggleTorch()
                    } label: {
                        Image(systemName: viewModel.isTorchOn ? "flashlight.on.fill" : "flashlight.off.fill")
                    }
                }
            }
            .sheet(isPresented: $showPaymentSheet) {
                if let payment = scannedPayment {
                    QRPaymentSheet(qrPayment: payment)
                }
            }
            .onAppear {
                viewModel.startScanning()
            }
            .onDisappear {
                viewModel.stopScanning()
            }
            .onChange(of: viewModel.scannedCode) { _, newCode in
                if let code = newCode {
                    handleScannedCode(code)
                }
            }
            .alert("Hata", isPresented: $viewModel.showError) {
                Button("Tamam") { }
            } message: {
                Text(viewModel.errorMessage)
            }
        }
    }
    
    // MARK: - Scanning Frame
    
    private var scanningFrame: some View {
        ZStack {
            // Corner borders
            RoundedRectangle(cornerRadius: 20)
                .stroke(Color.white, lineWidth: 3)
                .frame(width: 250, height: 250)
            
            // Corner accents
            VStack {
                HStack {
                    cornerAccent
                    Spacer()
                    cornerAccent.rotationEffect(.degrees(90))
                }
                Spacer()
                HStack {
                    cornerAccent.rotationEffect(.degrees(-90))
                    Spacer()
                    cornerAccent.rotationEffect(.degrees(180))
                }
            }
            .frame(width: 250, height: 250)
            
            // Scanning line animation
            if viewModel.isScanning {
                Rectangle()
                    .fill(Color.appPrimary.opacity(0.5))
                    .frame(height: 2)
                    .offset(y: viewModel.scanLineOffset)
            }
        }
    }
    
    private var cornerAccent: some View {
        Path { path in
            path.move(to: CGPoint(x: 0, y: 30))
            path.addLine(to: CGPoint(x: 0, y: 0))
            path.addLine(to: CGPoint(x: 30, y: 0))
        }
        .stroke(Color.appPrimary, lineWidth: 4)
    }
    
    // MARK: - Instructions Card
    
    private var instructionsCard: some View {
        VStack(spacing: K.Spacing.md) {
            Image(systemName: "qrcode.viewfinder")
                .font(.system(size: 48))
                .foregroundColor(.white)
            
            Text("QR Kodu Çerçeveye Hizalayın")
                .font(.headline)
                .foregroundColor(.white)
            
            Text("Ödeme bilgileri otomatik olarak okunacak")
                .font(.subheadline)
                .foregroundColor(.white.opacity(0.8))
                .multilineTextAlignment(.center)
        }
        .padding()
        .background(Color.black.opacity(0.6))
        .cornerRadius(K.CornerRadius.large)
        .padding()
    }
    
    // MARK: - Demo Button
    
    private var demoButton: some View {
        Button {
            // Generate demo QR
            Task {
                await viewModel.generateDemoQR()
                if let demoCode = viewModel.demoQRCode {
                    handleScannedCode(demoCode)
                }
            }
        } label: {
            Text("Demo QR Kullan")
                .font(.subheadline.bold())
                .foregroundColor(.appPrimary)
                .padding()
                .frame(maxWidth: .infinity)
                .background(Color.white)
                .cornerRadius(K.CornerRadius.medium)
        }
        .padding()
    }
    
    // MARK: - Helper Functions
    
    private func handleScannedCode(_ code: String) {
        viewModel.stopScanning()
        HapticFeedback.success.generate()
        
        Task {
            if let payment = await viewModel.fetchQRPayment(code: code) {
                scannedPayment = payment
                showPaymentSheet = true
            }
        }
    }
}

// MARK: - Camera Preview

struct CameraPreview: UIViewRepresentable {
    let session: AVCaptureSession
    
    func makeUIView(context: Context) -> UIView {
        let view = UIView(frame: .zero)
        let previewLayer = AVCaptureVideoPreviewLayer(session: session)
        previewLayer.videoGravity = .resizeAspectFill
        view.layer.addSublayer(previewLayer)
        
        DispatchQueue.main.async {
            previewLayer.frame = view.bounds
        }
        
        return view
    }
    
    func updateUIView(_ uiView: UIView, context: Context) {
        if let previewLayer = uiView.layer.sublayers?.first as? AVCaptureVideoPreviewLayer {
            DispatchQueue.main.async {
                previewLayer.frame = uiView.bounds
            }
        }
    }
}

// MARK: - QRScannerViewModel

@MainActor
final class QRScannerViewModel: NSObject, ObservableObject {
    @Published var scannedCode: String?
    @Published var isScanning = false
    @Published var isTorchOn = false
    @Published var scanLineOffset: CGFloat = -125
    @Published var showError = false
    @Published var errorMessage = ""
    @Published var demoQRCode: String?
    
    let session = AVCaptureSession()
    private var videoDevice: AVCaptureDevice?
    
    private let supabaseService = SupabaseService.shared
    
    override init() {
        super.init()
        setupCamera()
    }
    
    private func setupCamera() {
        guard let device = AVCaptureDevice.default(for: .video) else {
            errorMessage = "Kamera bulunamadı"
            showError = true
            return
        }
        
        videoDevice = device
        
        do {
            let input = try AVCaptureDeviceInput(device: device)
            
            if session.canAddInput(input) {
                session.addInput(input)
            }
            
            let output = AVCaptureMetadataOutput()
            
            if session.canAddOutput(output) {
                session.addOutput(output)
                output.setMetadataObjectsDelegate(self, queue: DispatchQueue.main)
                output.metadataObjectTypes = [.qr]
            }
        } catch {
            errorMessage = "Kamera başlatılamadı: \(error.localizedDescription)"
            showError = true
        }
    }
    
    func startScanning() {
        guard !session.isRunning else { return }
        
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            self?.session.startRunning()
            
            DispatchQueue.main.async {
                self?.isScanning = true
                self?.animateScanLine()
            }
        }
    }
    
    func stopScanning() {
        guard session.isRunning else { return }
        
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            self?.session.stopRunning()
            
            DispatchQueue.main.async {
                self?.isScanning = false
            }
        }
    }
    
    func toggleTorch() {
        guard let device = videoDevice, device.hasTorch else { return }
        
        do {
            try device.lockForConfiguration()
            device.torchMode = isTorchOn ? .off : .on
            isTorchOn.toggle()
            device.unlockForConfiguration()
            HapticFeedback.light.generate()
        } catch {
            print("Torch error: \(error)")
        }
    }
    
    private func animateScanLine() {
        guard isScanning else { return }
        
        withAnimation(.linear(duration: 2).repeatForever(autoreverses: true)) {
            scanLineOffset = 125
        }
    }
    
    func fetchQRPayment(code: String) async -> QRPayment? {
        do {
            let payment = try await supabaseService.fetchQRPayment(qrCode: code)
            return payment
        } catch {
            errorMessage = "QR kod okunamadı: \(error.localizedDescription)"
            showError = true
            return nil
        }
    }
    
    func generateDemoQR() async {
        do {
            let qrCode = try await supabaseService.generateDemoQR(
                merchantName: "Demo Market",
                amount: 125.50
            )
            demoQRCode = qrCode
        } catch {
            errorMessage = "Demo QR oluşturulamadı"
            showError = true
        }
    }
}

// MARK: - AVCaptureMetadataOutputObjectsDelegate

extension QRScannerViewModel: AVCaptureMetadataOutputObjectsDelegate {
    nonisolated func metadataOutput(
        _ output: AVCaptureMetadataOutput,
        didOutput metadataObjects: [AVMetadataObject],
        from connection: AVCaptureConnection
    ) {
        guard let metadataObject = metadataObjects.first,
              let readableObject = metadataObject as? AVMetadataMachineReadableCodeObject,
              let stringValue = readableObject.stringValue else {
            return
        }
        
        Task { @MainActor in
            scannedCode = stringValue
        }
    }
}
