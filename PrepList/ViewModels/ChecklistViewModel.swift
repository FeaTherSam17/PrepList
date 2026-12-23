//
//  ChecklistViewModel.swift
//  PrepList
//
//  Created by Sam on 22/12/26.
//

import Foundation
import Observation

enum ItemFilter: String, CaseIterable, Identifiable{
    case all = "Todos"
    case pending = "Pendientes"
    case completed = "Listos"
    
    var id:String {rawValue}
}

@Observable
final class ChecklistViewModel{
    var searchText = ""
    var selectedFilter: ItemFilter = .all
    
    func completedCount(in items: [ChecklistItem]) -> Int{
        items.filter{$0.isCompleted}.count
    }
    
    func progress(in items: [ChecklistItem])  -> Double{
        guard !items.isEmpty else {return 0}
        return Double(completedCount(in: items))/Double(items.count)
    }
    
    func filteredItems(form items: [ChecklistItem]) ->[ChecklistItem]{
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        
        return items.filter{item in
            let matchesStatus: Bool
            switch selectedFilter {
            case .all:
                matchesStatus = true
            case .pending:
                matchesStatus = !item.isCompleted
            case .completed:
                matchesStatus = item.isCompleted
            }
            
            let matchesSearch = query.isEmpty ||
            item.title.localizedStandardContains(query) ||
            (item.note?.localizedStandardContains(query) ?? false)
            
            return matchesStatus && matchesSearch
            
        }
    }
    
    func groupedItems(from items: [ChecklistItem]) -> [(category: ItemCategory, items: [ChecklistItem])] {
        let filtered = filteredItems(form: items)
        let grouped = Dictionary(grouping: filtered, by: \.category)

        return ItemCategory.allCases.compactMap { category in
            guard let categoryItems = grouped[category], !categoryItems.isEmpty else {
                return nil
            }

            let sorted = categoryItems.sorted { first, second in
                if first.isCompleted != second.isCompleted {
                    return !first.isCompleted
                }
                return first.createdAt < second.createdAt
            }

            return (category: category, items: sorted)
        }
    }
}
