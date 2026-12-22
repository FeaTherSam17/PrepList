//
//  ChecklistItem.swift
//  PrepList
//
//  Created by Sam on 22/12/26.
//

import Foundation
import SwiftData

//Modelo de datos que permite el almacenamiento de Items

@Model
final class ChecklistItem{
    var title: String
    var note: String?
    var isCompleted: Bool
    var category: ItemCategory
    var createdAt: Date
    
    init(title: String,
         note: String? = nil,
         isCompleted: Bool,
         category: ItemCategory,
         createdAt: Date = .now
    ) {
        self.title = title
        self.note = note
        self.isCompleted = isCompleted
        self.category = category
        self.createdAt = createdAt
    }
}
