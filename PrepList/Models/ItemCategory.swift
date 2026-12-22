//
//  ItemCategory.swift
//  PrepList
//
//  Created by Sam on 22/12/26.
//

import Foundation

enum ItemCategory: String, Codable, CaseIterable, Identifiable{
    case hygiene = "Baño e higiene"
        case firstAid = "Botiquín y extras"
        case kitchen = "Cocina"
        case cleaning = "Limpieza"

        var id: String { rawValue }
}
