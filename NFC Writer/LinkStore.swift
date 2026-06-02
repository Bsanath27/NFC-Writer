//
//  LinkStore.swift
//  NFC Writer
//
//  Created by Sanath B S on 20/01/26.
//

import Foundation
import SwiftUI
import Combine

class LinkStore: ObservableObject {
    @Published var links: [LinkItem] = [] {
        didSet {
            save()
        }
    }
    
    private let userDefaults: UserDefaults
    private let saveKey: String
    
    init(userDefaults: UserDefaults = .standard, saveKey: String = "SavedNFCLinks") {
        self.userDefaults = userDefaults
        self.saveKey = saveKey
        load()
    }
    
    func add(_ link: LinkItem) {
        links.insert(link, at: 0)
    }
    
    func remove(at offsets: IndexSet) {
        links.remove(atOffsets: offsets)
    }
    
    private func save() {
        if let encoded = try? JSONEncoder().encode(links) {
            userDefaults.set(encoded, forKey: saveKey)
        }
    }
    
    private func load() {
        if let data = userDefaults.data(forKey: saveKey),
           let decoded = try? JSONDecoder().decode([LinkItem].self, from: data) {
            links = decoded
        }
    }
}
