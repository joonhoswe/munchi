//
//  ResultsViewModel.swift
//  munchi
//
//  ViewModel for displaying final selection results
//

import Foundation

@MainActor
class ResultsViewModel: ObservableObject {
    @Published var selection: Selection?
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?
    
    private let container: AppContainer
    
    init(container: AppContainer) {
        self.container = container
    }
    
    func computeResults() async {
        guard let session = container.currentSession else {
            errorMessage = "No active session found."
            return
        }
        
        let sessionCode = session.code
        
        isLoading = true
        errorMessage = nil
        
        do {
            // Get items and scores
            let items = try await container.itemService.getItems(sessionCode: sessionCode)
            let scores = try await container.voteService.getItemScores(sessionCode: sessionCode)
            
            // Compute selection
            let result = try await container.selectionService.computeSelection(
                items: items,
                scores: scores,
                budgetCents: session.budgetCents,
                dietaryTags: session.dietaryTags
            )
            
            self.selection = result
            
        } catch {
            errorMessage = error.localizedDescription
        }
        
        isLoading = false
    }
    
    var budgetRemaining: Int {
        guard let session = container.currentSession,
              let selection = selection else {
            return 0
        }
        
        return session.budgetCents - selection.totalCents
    }
    
    var budgetRemainingFormatted: String {
        return budgetRemaining.formattedAsCurrency
    }
    
    var totalBudgetFormatted: String {
        return container.currentSession?.budgetCents.formattedAsCurrency ?? "$0.00"
    }
}
