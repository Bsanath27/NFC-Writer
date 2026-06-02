//
//  LinkItem.swift
//  NFC Writer
//
//  Created by Sanath B S on 20/01/26.
//

import Foundation

struct LinkItem: Identifiable, Codable, Equatable {
    var id = UUID()
    var title: String
    var url: String
    var icon: String // SF Symbol name
    var color: String // Hex string or identifier
    var dateAdded: Date
    
    init(title: String, url: String, icon: String = "link", color: String = "blue") {
        self.title = title
        self.url = url
        self.icon = icon
        self.color = color
        self.dateAdded = Date()
    }
}
