//
//  ContentView.swift
//  NFC Writer
//
//  Created by Sanath B S on 20/01/26.
//

import SwiftUI
import UIKit

struct ContentView: View {
    @State private var selection = 0
    
    // Custom Tab Bar styling could go here, but standard is fine for now
    
    var body: some View {
        TabView(selection: $selection) {
            HomeView()
                .tabItem {
                    Label("tab.scan", systemImage: "wave.3.right")
                }
                .tag(0)
            
            LinkLibraryView()
                .tabItem {
                    Label("tab.wallet", systemImage: "wallet.pass")
                }
                .tag(1)
        }
        .accentColor(.purple) // Premium accent color
    }
}

struct HomeView: View {
    @StateObject private var nfcManager = NFCManager()
    @State private var writeText: String = ""
    @State private var isOrbPulsing = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    
    var body: some View {
        NavigationView {
            ZStack {
                // Background
                Color(UIColor.systemGroupedBackground)
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 40) {
                        // Title
                        VStack(spacing: 8) {
                            Text("home.title")
                                .font(.system(.largeTitle, design: .rounded).weight(.bold))
                            Text("home.subtitle")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                        }
                        .padding(.top, 40)
                        
                        // Hero Button (The Orb)
                        Button(action: {
                            nfcManager.scan()
                        }) {
                            ZStack {
                                // Outer Glow
                                Circle()
                                    .fill(
                                        AngularGradient(
                                            gradient: Gradient(colors: [.blue, .purple, .pink, .blue]),
                                            center: .center
                                        )
                                    )
                                    .frame(width: 220, height: 220)
                                    .blur(radius: 20)
                                    .opacity(isOrbPulsing || nfcManager.isScanning ? 0.6 : 0.3)
                                    .scaleEffect(reduceMotion ? 1.0 : (isOrbPulsing || nfcManager.isScanning ? 1.1 : 1.0))
                                
                                // Inner structure
                                Circle()
                                    .fill(
                                        LinearGradient(
                                            colors: [.blue, .purple],
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        )
                                    )
                                    .frame(width: 200, height: 200)
                                    .shadow(color: .purple.opacity(0.4), radius: 20, x: 0, y: 10)
                                    .overlay(
                                        Circle()
                                            .stroke(Color.white.opacity(0.2), lineWidth: 1)
                                    )
                                
                                // Icon / Status
                                if nfcManager.isScanning {
                                    ProgressView()
                                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                        .scaleEffect(2.0)
                                } else {
                                    Image(systemName: "wave.3.right")
                                        .font(.system(size: 70, weight: .thin))
                                        .foregroundColor(.white)
                                }
                            }
                        }
                        .accessibilityLabel(Text("home.scanButton.label"))
                        .accessibilityHint(Text("home.scanButton.hint"))
                        .accessibilityValue(Text(nfcManager.isScanning ? "home.scanButton.value.scanning" : "home.scanButton.value.idle"))
                        .buttonStyle(PlainButtonStyle()) // remove standard press effect
                        .onAppear {
                            if reduceMotion {
                                isOrbPulsing = false
                            } else {
                                withAnimation(Animation.easeInOut(duration: 2.0).repeatForever(autoreverses: true)) {
                                    isOrbPulsing = true
                                }
                            }
                        }
                        
                        // Manual Write Section (Collapsed/Clean)
                        VStack(alignment: .leading, spacing: 16) {
                            Text("home.quickWrite.title")
                                .font(.headline)
                                .foregroundColor(.secondary)
                                .padding(.leading, 4)
                            
                            HStack {
                                TextField("home.quickWrite.placeholder", text: $writeText)
                                    .padding()
                                    .background(Color(.secondarySystemGroupedBackground))
                                    .cornerRadius(12)
                                    .accessibilityLabel(Text("home.quickWrite.field.label"))
                                    .accessibilityHint(Text("home.quickWrite.field.hint"))
                                
                                Button(action: {
                                    nfcManager.write(message: writeText)
                                }) {
                                    Image(systemName: "arrow.up.circle.fill")
                                        .font(.system(size: 40))
                                        .foregroundColor(writeText.isEmpty ? .gray : .blue)
                                }
                                .disabled(writeText.isEmpty)
                                .accessibilityLabel(Text("home.quickWrite.send.label"))
                                .accessibilityHint(Text("home.quickWrite.send.hint"))
                            }
                        }
                        .padding(.horizontal)
                        
                        // Recent Scans Feed
                        if !nfcManager.lastScannedMessages.isEmpty {
                            VStack(alignment: .leading, spacing: 16) {
                                HStack {
                                    Text("home.recentScans.title")
                                        .font(.headline)
                                        .foregroundColor(.secondary)
                                    Spacer()
                                    Button("home.recentScans.clear") {
                                        withAnimation {
                                            nfcManager.lastScannedMessages.removeAll()
                                        }
                                    }
                                    .font(.caption)
                                    .foregroundColor(.blue)
                                    .accessibilityHint(Text("home.recentScans.clear.hint"))
                                }
                                .padding(.horizontal)
                                
                                LazyVStack(spacing: 12) {
                                    ForEach(Array(nfcManager.lastScannedMessages.enumerated()), id: \.element.id) { index, msg in
                                        ScanResultRow(message: msg)
                                    }
                                }
                                .padding(.horizontal)
                            }
                        }
                        
                        Spacer(minLength: 50)
                    }
                }
            }
            .navigationBarHidden(true)
            .alert(String(localized: "home.alert.nfcError.title"), isPresented: Binding(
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
                Text(nfcManager.errorMessage ?? String(localized: "home.alert.nfcError.message"))
            }
        }
    }
}

// MARK: - Components

struct ScanResultRow: View {
    let message: NFCManager.ScannedMessage
    
    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: "doc.text.fill")
                .font(.title2)
                .foregroundColor(.blue)
                .frame(width: 40, height: 40)
                .background(Color.blue.opacity(0.1))
                .clipShape(Circle())
                .accessibilityHidden(true)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(message.text)
                    .font(.body)
                    .foregroundColor(.primary)
                    .lineLimit(2)
                
                Text(message.timestamp, style: .time)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            Button(action: {
                UIPasteboard.general.string = message.text
                let generator = UINotificationFeedbackGenerator()
                generator.notificationOccurred(.success)
            }) {
                Image(systemName: "doc.on.doc")
                    .foregroundColor(.secondary)
            }
            .accessibilityLabel(Text("home.recentScans.copy.label"))
            .accessibilityHint(Text("home.recentScans.copy.hint"))
        }
        .padding()
        .background(Color(.secondarySystemGroupedBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.03), radius: 5, x: 0, y: 2)
        .accessibilityHint(Text("home.recentScans.row.hint"))
    }
}
