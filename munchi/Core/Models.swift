//
//  Models.swift
//  munchi
//
//  Core data models for the Munchi app
//

import Foundation

// MARK: - Session
struct Session: Identifiable, Codable {
    let id: UUID
    let code: String
    let restaurant: String
    let budgetCents: Int
    let dietaryTags: [String]
    let createdAt: Date
    
    init(id: UUID = UUID(), code: String, restaurant: String, budgetCents: Int, dietaryTags: [String] = []) {
        self.id = id
        self.code = code
        self.restaurant = restaurant
        self.budgetCents = budgetCents
        self.dietaryTags = dietaryTags
        self.createdAt = Date()
    }
}

// MARK: - Participant
struct Participant: Identifiable, Codable {
    let id: UUID
    let displayName: String
    let joinedAt: Date
    
    init(id: UUID = UUID(), displayName: String) {
        self.id = id
        self.displayName = displayName
        self.joinedAt = Date()
    }
}

// MARK: - Item
struct Item: Identifiable, Codable {
    let id: UUID
    let name: String
    let priceCents: Int
    let tags: [String]
    let nominatedBy: UUID // participant ID
    let createdAt: Date
    
    init(id: UUID = UUID(), name: String, priceCents: Int, tags: [String] = [], nominatedBy: UUID) {
        self.id = id
        self.name = name
        self.priceCents = priceCents
        self.tags = tags
        self.nominatedBy = nominatedBy
        self.createdAt = Date()
    }
}

// MARK: - Vote
struct Vote: Codable {
    let itemId: UUID
    let participantId: UUID
    let value: VoteValue
    let timestamp: Date
    
    init(itemId: UUID, participantId: UUID, value: VoteValue) {
        self.itemId = itemId
        self.participantId = participantId
        self.value = value
        self.timestamp = Date()
    }
}

enum VoteValue: Int, CaseIterable, Codable {
    case no = 0
    case fine = 1
    case love = 2
    
    var displayName: String {
        switch self {
        case .no: return "No"
        case .fine: return "Fine"
        case .love: return "Love"
        }
    }
    
    var sfSymbol: String {
        switch self {
        case .no: return "hand.thumbsdown"
        case .fine: return "hand.thumbsup"
        case .love: return "heart.fill"
        }
    }
    
    var points: Int {
        return self.rawValue
    }
}

// MARK: - Selection
struct ItemSelection: Identifiable {
    let id = UUID()
    let item: Item
    let score: Int
    let reasonSelected: String
}

struct Selection {
    let items: [ItemSelection]
    let totalCents: Int
    let rationale: String
    let participantCount: Int
    
    var perPersonCents: Int {
        guard participantCount > 0 else { return 0 }
        return Int(ceil(Double(totalCents) / Double(participantCount)))
    }
    
    var perPersonAmount: String {
        return perPersonCents.formattedAsCurrency
    }
    
    var totalAmount: String {
        return totalCents.formattedAsCurrency
    }
}

// MARK: - Common Dietary Tags
enum DietaryTag: String, CaseIterable {
    case vegetarian = "Vegetarian"
    case vegan = "Vegan"
    case glutenFree = "Gluten-Free"
    case spicy = "Spicy"
    case dairy = "Has Dairy"
    case nuts = "Has Nuts"
    
    var sfSymbol: String {
        switch self {
        case .vegetarian: return "leaf"
        case .vegan: return "leaf.circle"
        case .glutenFree: return "g.circle"
        case .spicy: return "flame"
        case .dairy: return "drop"
        case .nuts: return "n.circle"
        }
    }
}

// MARK: - Extensions
extension Int {
    var formattedAsCurrency: String {
        let dollars = Double(self) / 100.0
        return String(format: "$%.2f", dollars)
    }
}
