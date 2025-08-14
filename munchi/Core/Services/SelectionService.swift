//
//  SelectionService.swift
//  munchi
//
//  Service for computing optimal item selection
//

import Foundation

// MARK: - Protocol
protocol SelectionServiceProtocol {
    func computeSelection(items: [Item], scores: [UUID: Int], budgetCents: Int, dietaryTags: [String], participantCount: Int) async throws -> Selection
}

// MARK: - In-Memory Implementation
@MainActor
class InMemorySelectionService: SelectionServiceProtocol, ObservableObject {
    
    func computeSelection(items: [Item], scores: [UUID: Int], budgetCents: Int, dietaryTags: [String], participantCount: Int) async throws -> Selection {
        // Create scored items
        let scoredItems = items.compactMap { item -> (item: Item, score: Int)? in
            let score = scores[item.id] ?? 0
            return (item: item, score: score)
        }
        
        // Sort by score (desc), then price (asc)
        let sortedItems = scoredItems.sorted { first, second in
            if first.score != second.score {
                return first.score > second.score
            }
            return first.item.priceCents < second.item.priceCents
        }
        
        // Greedy selection under budget
        var selectedItems: [ItemSelection] = []
        var remainingBudget = budgetCents
        
        for (item, score) in sortedItems {
            if item.priceCents <= remainingBudget {
                let selection = ItemSelection(
                    item: item,
                    score: score,
                    reasonSelected: "Score: \(score), Price: \(item.priceCents.formattedAsCurrency)"
                )
                selectedItems.append(selection)
                remainingBudget -= item.priceCents
            }
        }
        
        // Vegetarian consideration
        let hasVegetarianConstraint = dietaryTags.contains { tag in
            tag.lowercased().contains("vegetarian") || tag.lowercased().contains("vegan")
        }
        
        if hasVegetarianConstraint {
            let hasVegetarianItem = selectedItems.contains { selection in
                selection.item.tags.contains { tag in
                    tag.lowercased().contains("vegetarian") || tag.lowercased().contains("vegan")
                }
            }
            
            if !hasVegetarianItem {
                // Find highest-scoring vegetarian item that fits budget
                let vegetarianItems = scoredItems.filter { (item, _) in
                    item.tags.contains { tag in
                        tag.lowercased().contains("vegetarian") || tag.lowercased().contains("vegan")
                    }
                }
                
                if let bestVegItem = vegetarianItems.first(where: { $0.item.priceCents <= budgetCents }) {
                    // Try to swap in the vegetarian item
                    let totalWithoutLowest = selectedItems.dropLast().reduce(0) { $0 + $1.item.priceCents }
                    if totalWithoutLowest + bestVegItem.item.priceCents <= budgetCents {
                        selectedItems = Array(selectedItems.dropLast())
                        let vegSelection = ItemSelection(
                            item: bestVegItem.item,
                            score: bestVegItem.score,
                            reasonSelected: "Vegetarian option (Score: \(bestVegItem.score))"
                        )
                        selectedItems.append(vegSelection)
                    }
                }
            }
        }
        
        let totalCents = selectedItems.reduce(0) { $0 + $1.item.priceCents }
        let rationale = generateRationale(
            selectedItems: selectedItems,
            totalCents: totalCents,
            budgetCents: budgetCents,
            hasVegetarianConstraint: hasVegetarianConstraint
        )
        
        return Selection(items: selectedItems, totalCents: totalCents, rationale: rationale, participantCount: participantCount)
    }
    
    private func generateRationale(selectedItems: [ItemSelection], totalCents: Int, budgetCents: Int, hasVegetarianConstraint: Bool) -> String {
        var rationale = "Selected \(selectedItems.count) item(s) totaling \(totalCents.formattedAsCurrency) of \(budgetCents.formattedAsCurrency) budget. "
        
        if selectedItems.isEmpty {
            rationale += "No items fit within the budget constraints."
        } else {
            rationale += "Items chosen based on highest group preference scores. "
            
            if hasVegetarianConstraint {
                let hasVegItem = selectedItems.contains { selection in
                    selection.item.tags.contains { tag in
                        tag.lowercased().contains("vegetarian") || tag.lowercased().contains("vegan")
                    }
                }
                
                if hasVegItem {
                    rationale += "Vegetarian options included per group dietary preferences."
                } else {
                    rationale += "No vegetarian options available within budget."
                }
            }
        }
        
        return rationale
    }
}

// MARK: - Errors
enum SelectionError: LocalizedError {
    case insufficientBudget
    case noItemsAvailable
    
    var errorDescription: String? {
        switch self {
        case .insufficientBudget:
            return "Budget is too low for any items."
        case .noItemsAvailable:
            return "No items available for selection."
        }
    }
}
