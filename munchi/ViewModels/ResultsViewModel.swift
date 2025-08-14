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
            // Get items and scores (use real-time data if available)
            let items = await container.getCurrentItems()
            let scores = await container.getCurrentItemScores()
            
            // Get participant count
            let participants = await container.getCurrentParticipants()
            
            // Compute selection
            let result = try await container.selectionService.computeSelection(
                items: items,
                scores: scores,
                budgetCents: session.budgetCents,
                dietaryTags: session.dietaryTags,
                participantCount: participants.count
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
