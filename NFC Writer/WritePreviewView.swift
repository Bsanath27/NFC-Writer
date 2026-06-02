//
//  WritePreviewView.swift
//  NFC Writer
//
//  Created by Sanath B S on 20/01/26.
//

import SwiftUI
import UIKit

struct WritePreviewView: View {
    let link: LinkItem
    @StateObject private var nfcManager = NFCManager()
    @Environment(\.presentationMode) var presentationMode
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    
    // Animation states
    @State private var isHolding = false
    @State private var navigateBack = false
    
    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            
            VStack {
                // Drag Indicator
                Capsule()
                    .fill(Color.white.opacity(0.2))
                    .frame(width: 40, height: 5)
                    .padding(.top, 10)
                
                Spacer()
                
                // Digital Pass Card
                VStack(spacing: 0) {
                    // Top Section (Gradient)
                    VStack(alignment: .leading) {
                        HStack {
                            Image(systemName: "wave.3.right.circle.fill")
                                .font(.title)
                                .foregroundColor(.white.opacity(0.8))
                                .accessibilityHidden(true)
                            Spacer()
                            Image(systemName: link.icon)
                                .font(.title)
                                .foregroundColor(.white)
                                .frame(width: 50, height: 50)
                                .background(.ultraThinMaterial)
                                .clipShape(Circle())
                                .accessibilityHidden(true)
                        }
                        .padding(.bottom, 20)
                        
                        Text("preview.pass.title")
                            .font(.caption)
                            .fontWeight(.bold)
                            .foregroundColor(.white.opacity(0.6))
                            .kerning(2)
                        
                        Text(link.title)
                            .font(.system(.largeTitle, design: .rounded).weight(.bold))
                            .foregroundColor(.white)
                            .lineLimit(2)
                            .minimumScaleFactor(0.8)
                    }
                    .padding(24)
                    .background(
                        LinearGradient(
                            colors: getColors(for: link.color),
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    
                    // Bottom Section (Info)
                    VStack(spacing: 16) {
                        HStack {
                            VStack(alignment: .leading) {
                                Text("preview.dataType.label")
                                    .font(.caption2)
                                    .foregroundColor(.secondary)
                                Text("preview.dataType.value")
                                    .font(.system(.body, design: .monospaced))
                                    .fontWeight(.semibold)
                            }
                            Spacer()
                            VStack(alignment: .trailing) {
                                Text("preview.added.label")
                                    .font(.caption2)
                                    .foregroundColor(.secondary)
                                Text(link.dateAdded, style: .date)
                                    .font(.system(.caption, design: .monospaced))
                            }
                        }
                        
                        Divider()
                        
                        VStack(alignment: .leading, spacing: 6) {
                            Text("preview.payload.label")
                                .font(.caption2)
                                .foregroundColor(.secondary)
                            Text(link.url)
                                .font(.system(.callout, design: .monospaced))
                                .breakMode()
                                .foregroundColor(.primary)
                        }
                    }
                    .padding(24)
                    .background(Color(.systemBackground))
                }
                .mask(
                    RoundedRectangle(cornerRadius: 20, style: .continuous)
                )
                .shadow(color: .white.opacity(0.1), radius: 20, x: 0, y: 0)
                .padding(.horizontal)
                .accessibilityElement(children: .contain)
                .accessibilityLabel(Text("preview.card.label"))
                
                Spacer()
                
                if nfcManager.isScanning {
                    VStack(spacing: 16) {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: .white))
                            .scaleEffect(1.5)
                        Text("preview.scanning.message")
                            .font(.headline)
                            .foregroundColor(.white)
                    }
                    .transition(reduceMotion ? .identity : .opacity)
                } else if !nfcManager.scannedMessage.isEmpty {
                    VStack(spacing: 16) {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 50))
                            .foregroundColor(.green)
                        Text("preview.success.title")
                            .font(.headline)
                            .foregroundColor(.white)
                    }
                    .onAppear {
                        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                            presentationMode.wrappedValue.dismiss()
                        }
                    }
                } else {
                    // Hold to Write Button
                    HoldToButton(text: String(localized: "preview.holdToWrite.button"), isHolding: $isHolding) {
                        // Action triggered
                        let generator = UINotificationFeedbackGenerator()
                        generator.notificationOccurred(.success)
                        nfcManager.writeLink(link)
                    }
                    .padding(.bottom, 30)
                }
            }
        }
        .navigationBarHidden(true)
        .alert(String(localized: "preview.alert.nfcError.title"), isPresented: Binding(
            get: { nfcManager.errorMessage != nil },
            set: { isPresented in
                if !isPresented {
                    nfcManager.errorMessage = nil
                }
            }
        )) {
            Button(String(localized: "common.ok"), role: .cancel) {
                nfcManager.errorMessage = nil
            }
        } message: {
            Text(nfcManager.errorMessage ?? String(localized: "preview.alert.nfcError.message"))
        }
    }
    
    // Copy helper
    func getColors(for colorName: String) -> [Color] {
        switch colorName {
        case "purple": return [.purple, .blue]
        case "blue": return [.blue, .cyan]
        case "orange": return [.orange, .red]
        case "green": return [.green, .mint]
        case "pink": return [.pink, .purple]
        default: return [.blue, .purple]
        }
    }
}

// Custom View Modifier for breaking text
extension View {
    func breakMode() -> some View {
        self.modifier(TextBreakModifier())
    }
}

struct TextBreakModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .lineLimit(3)
            .multilineTextAlignment(.leading)
    }
}

// MARK: - Hold To Button Component

struct HoldToButton: View {
    let text: String
    @Binding var isHolding: Bool
    let action: () -> Void
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    
    @State private var progress: CGFloat = 0.0
    private let duration: Double = 0.5
    
    var body: some View {
        ZStack {
            // Background capsule
            Capsule()
                .fill(Color.white.opacity(0.15))
                .frame(width: 280, height: 60)
            
            // Progress fill
            HStack {
                Capsule()
                    .fill(Color.white)
                    .frame(width: 280 * progress, height: 60)
                Spacer(minLength: 0)
            }
            .frame(width: 280)
            .mask(Capsule())
            
            // Text
            Text(text)
                .font(.headline)
                .fontWeight(.bold)
                .foregroundColor(progress > 0.5 ? .black : .white)
                .colorInvert() // Simple way to contrast text
                .blendMode(.difference) // Or difference blend mode
        }
        .scaleEffect(reduceMotion ? 1.0 : (isHolding ? 0.95 : 1.0))
        .animation(reduceMotion ? nil : .spring(response: 0.3), value: isHolding)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text("preview.holdToWrite.accessibilityLabel"))
        .accessibilityHint(Text("preview.holdToWrite.accessibilityHint"))
        .accessibilityAddTraits(.isButton)
        .accessibilityAction {
            action()
        }
        .gesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in
                    if !isHolding {
                        isHolding = true
                        startProgress()
                    }
                }
                .onEnded { _ in
                    isHolding = false
                    resetProgress()
                }
        )
    }
    
    private func startProgress() {
        // Simple timer logic
        progress = 0
        Timer.scheduledTimer(withTimeInterval: 0.02, repeats: true) { t in
            if !isHolding {
                t.invalidate()
                resetProgress()
                return
            }
            
            progress += 0.02 / duration
            
            if progress >= 1.0 {
                progress = 1.0
                t.invalidate()
                action()
                isHolding = false
                resetProgress() // optional, or keep filled
            }
        }
    }
    
    private func resetProgress() {
        withAnimation(reduceMotion ? nil : .easeOut(duration: 0.2)) {
            progress = 0.0
        }
    }
}
