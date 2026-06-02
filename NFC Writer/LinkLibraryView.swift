//
//  LinkLibraryView.swift
//  NFC Writer
//
//  Created by Sanath B S on 20/01/26.
//

import SwiftUI
import UIKit

struct LinkLibraryView: View {
    @StateObject var linkStore = LinkStore()
    @State private var showingAddSheet = false
    
    // Grid layout definition
    private let columns = [
        GridItem(.adaptive(minimum: 160), spacing: 16)
    ]
    
    var body: some View {
        NavigationView {
            ZStack {
                // Background
                Color(UIColor.systemGroupedBackground)
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(alignment: .leading, spacing: 20) {
                        // Custom Large Title
                        VStack(alignment: .leading, spacing: 4) {
                            Text("library.header.section")
                                .font(.footnote)
                                .fontWeight(.semibold)
                                .foregroundColor(.secondary)
                                .textCase(.uppercase)
                            
                            Text("library.header.title")
                                .font(.system(.largeTitle, design: .rounded).weight(.bold))
                                .foregroundColor(.primary)
                        }
                        .padding(.horizontal)
                        .padding(.top, 20)
                        
                        if linkStore.links.isEmpty {
                            EmptyStateView(showingAddSheet: $showingAddSheet)
                        } else {
                            LazyVGrid(columns: columns, spacing: 16) {
                                ForEach(linkStore.links) { link in
                                    NavigationLink(destination: WritePreviewView(link: link)) {
                                        LinkCard(link: link)
                                    }
                                    .buttonStyle(ScaleButtonStyle())
                                    .contextMenu {
                                        Button(role: .destructive) {
                                            if let index = linkStore.links.firstIndex(where: { $0.id == link.id }) {
                                                linkStore.remove(at: IndexSet(integer: index))
                                            }
                                        } label: {
                                            Label("common.delete", systemImage: "trash")
                                        }
                                    }
                                }
                            }
                            .padding(.horizontal)
                            .padding(.bottom, 100)
                        }
                    }
                }
            }
            .navigationBarHidden(true) // Using custom header
            .overlay(
                // Floating Action Button
                Button(action: { showingAddSheet = true }) {
                    Image(systemName: "plus")
                        .font(.title2.weight(.semibold))
                        .foregroundColor(.white)
                        .frame(width: 56, height: 56)
                        .background(Color.blue)
                        .clipShape(Circle())
                        .shadow(color: .blue.opacity(0.3), radius: 10, x: 0, y: 5)
                }
                .accessibilityLabel(Text("library.addButton.label"))
                .accessibilityHint(Text("library.addButton.hint"))
                .padding()
                , alignment: .bottomTrailing
            )
            .sheet(isPresented: $showingAddSheet) {
                AddLinkView(linkStore: linkStore)
            }
        }
    }
}

// MARK: - Link Card Component

struct LinkCard: View {
    let link: LinkItem
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: link.icon)
                    .font(.title2)
                    .foregroundColor(.white)
                    .frame(width: 44, height: 44)
                    .background(.ultraThinMaterial)
                    .clipShape(Circle())
                
                Spacer()
                
                Image(systemName: "wave.3.right")
                    .font(.caption)
                    .foregroundColor(.white.opacity(0.6))
            }
            
            Spacer()
            
            VStack(alignment: .leading, spacing: 4) {
                Text(link.title)
                    .font(.headline)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                    .lineLimit(2)
                
                Text(link.url)
                    .font(.caption)
                    .foregroundColor(.white.opacity(0.8))
                    .lineLimit(1)
            }
        }
        .padding(16)
        .frame(height: 180)
        .background(
            ZStack {
                // Dynamic Gradient Background
                LinearGradient(
                    colors: getColors(for: link.color),
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                
                // Subtle texture/shine
                GeometryReader { geo in
                    Circle()
                        .fill(.white.opacity(0.1))
                        .frame(width: 200, height: 200)
                        .offset(x: 80, y: -80)
                        .blur(radius: 20)
                }
            }
        )
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        .shadow(color: Color.black.opacity(0.1), radius: 10, x: 0, y: 5)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(link.title))
        .accessibilityValue(Text(link.url))
        .accessibilityHint(Text("library.linkCard.hint"))
    }
    
    // Helper to get colors based on string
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

// MARK: - Empty State

struct EmptyStateView: View {
    @Binding var showingAddSheet: Bool
    
    var body: some View {
        VStack(spacing: 20) {
            Spacer()
            
            Image(systemName: "wallet.pass")
                .font(.system(size: 60))
                .foregroundColor(.secondary.opacity(0.5))
                .accessibilityHidden(true)
            
            Text("library.empty.title")
                .font(.title2)
                .fontWeight(.semibold)
                .foregroundColor(.secondary)
            
            Text("library.empty.message")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
            
            Button("library.empty.addFirst") {
                showingAddSheet = true
            }
            .padding(.top, 10)
            
            Spacer()
        }
        .frame(height: 400)
    }
}

// MARK: - Button Style (Scale on Press)

struct ScaleButtonStyle: ButtonStyle {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(reduceMotion ? 1 : (configuration.isPressed ? 0.96 : 1))
            .animation(reduceMotion ? nil : .spring(response: 0.3, dampingFraction: 0.6), value: configuration.isPressed)
    }
}

// Reuse the AddLinkView from before, just ensure it's still available or redefine if needed.
// (Assuming AddLinkView is either in this file or another project file. 
// Since I wrote it in LinkLibraryView.swift previously, I should include it here to be safe, 
// or if I'm overwriting the file, I MUST include it)

struct AddLinkView: View {
    @ObservedObject var linkStore: LinkStore
    @Environment(\.presentationMode) var presentationMode
    
    @State private var title = ""
    @State private var url = ""
    @State private var selectedIcon = "link"
    @State private var selectedColor = "blue"
    @State private var validationError: String?
    
    let icons = ["link", "globe", "wifi", "person.fill", "envelope.fill", "phone.fill", "mappin.and.ellipse"]
    let colors = ["blue", "purple", "orange", "green", "pink"]
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("addLink.section.details")) {
                    TextField("addLink.field.title.placeholder", text: $title)
                    TextField("addLink.field.url.placeholder", text: $url)
                        .keyboardType(.URL)
                        .autocapitalization(.none)
                }
                
                Section(header: Text("addLink.section.appearance")) {
                    // Icon Picker
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 16) {
                            ForEach(icons, id: \.self) { icon in
                                Button(action: { selectedIcon = icon }) {
                                    Image(systemName: icon)
                                        .font(.title3)
                                        .padding(10)
                                        .background(selectedIcon == icon ? Color.primary : Color.gray.opacity(0.1))
                                        .foregroundColor(selectedIcon == icon ? Color(.systemBackground) : .primary)
                                        .clipShape(Circle())
                                }
                            }
                        }
                        .padding(.vertical, 8)
                    }
                    
                    // Color Picker
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 16) {
                            ForEach(colors, id: \.self) { color in
                                Button(action: { selectedColor = color }) {
                                    Circle()
                                        .fill(getColor(color))
                                        .frame(width: 30, height: 30)
                                        .overlay(
                                            Circle()
                                                .stroke(Color.primary, lineWidth: selectedColor == color ? 2 : 0)
                                                .padding(-4)
                                        )
                                }
                            }
                        }
                        .padding(.vertical, 8)
                    }
                }
            }
            .navigationTitle("addLink.navigation.title")
            .navigationBarItems(
                leading: Button("common.cancel") { presentationMode.wrappedValue.dismiss() },
                trailing: Button("common.save") {
                    switch NFCInputValidator.validateLink(title: title, url: url) {
                    case .success(let validatedInput):
                        let newLink = LinkItem(
                            title: validatedInput.title,
                            url: validatedInput.normalizedURL,
                            icon: selectedIcon,
                            color: selectedColor
                        )
                        linkStore.add(newLink)
                        presentationMode.wrappedValue.dismiss()
                    case .failure(let error):
                        validationError = error.message
                    }
                }
                .disabled(title.isEmpty || url.isEmpty)
            )
            .alert(String(localized: "addLink.alert.validation.title"), isPresented: Binding(
                get: { validationError != nil },
                set: { isPresented in
                    if !isPresented {
                        validationError = nil
                    }
                }
            )) {
                Button(String(localized: "common.ok"), role: .cancel) {
                    validationError = nil
                }
            } message: {
                Text(validationError ?? "")
            }
        }
    }
    
    func getColor(_ name: String) -> Color {
        switch name {
        case "purple": return .purple
        case "blue": return .blue
        case "orange": return .orange
        case "green": return .green
        case "pink": return .pink
        default: return .blue
        }
    }
}
