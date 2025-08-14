//
//  ItemService.swift
//  munchi
//
//  Service for managing menu items
//

import Foundation

// MARK: - Protocol
protocol ItemServiceProtocol {
    func addItem(sessionCode: String, name: String, priceCents: Int, tags: [String], nominatedBy: UUID) async throws -> Item
    func getItems(sessionCode: String) async throws -> [Item]
    func deleteItem(sessionCode: String, itemId: UUID) async throws
}

// MARK: - In-Memory Implementation
@MainActor
class InMemoryItemService: ItemServiceProtocol, ObservableObject {
    private var sessionItems: [String: [Item]] = [:]
    
    func addItem(sessionCode: String, name: String, priceCents: Int, tags: [String], nominatedBy: UUID) async throws -> Item {
        let item = Item(name: name, priceCents: priceCents, tags: tags, nominatedBy: nominatedBy)
        sessionItems[sessionCode, default: []].append(item)
        return item
    }
    
    func getItems(sessionCode: String) async throws -> [Item] {
        return sessionItems[sessionCode] ?? []
    }
    
    func deleteItem(sessionCode: String, itemId: UUID) async throws {
        sessionItems[sessionCode]?.removeAll { $0.id == itemId }
    }
}

// MARK: - Errors
enum ItemError: LocalizedError {
    case itemNotFound
    case invalidPrice
    case emptyName
    
    var errorDescription: String? {
        switch self {
        case .itemNotFound:
            return "Item not found."
        case .invalidPrice:
            return "Please enter a valid price."
        case .emptyName:
            return "Item name cannot be empty."
        }
    }
}
