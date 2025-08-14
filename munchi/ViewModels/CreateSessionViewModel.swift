//
//  CreateSessionViewModel.swift
//  munchi
//
//  ViewModel for creating a new session
//

import Foundation

@MainActor
class CreateSessionViewModel: ObservableObject {
    @Published var restaurant: String = ""
    @Published var budgetText: String = ""
    @Published var selectedDietaryTags: Set<String> = []
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?
    
    private let container: AppContainer
    
    init(container: AppContainer) {
        self.container = container
    }
    
    var budgetCents: Int {
        guard let budget = Double(budgetText) else { return 0 }
        return Int(budget * 100)
    }
    
    var isValid: Bool {
        return !restaurant.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
               budgetCents > 0
    }
    
    func createSession() async {
        guard isValid else {
            errorMessage = "Please fill in all required fields with valid values."
            return
        }
        
        isLoading = true
        errorMessage = nil
        
        do {
            try await container.createSession(
                restaurant: restaurant.trimmingCharacters(in: .whitespacesAndNewlines),
                budgetCents: budgetCents,
                dietaryTags: Array(selectedDietaryTags)
            )
        } catch {
            errorMessage = error.localizedDescription
        }
        
        isLoading = false
    }
    
    func toggleDietaryTag(_ tag: String) {
        if selectedDietaryTags.contains(tag) {
            selectedDietaryTags.remove(tag)
        } else {
            selectedDietaryTags.insert(tag)
        }
    }
}
