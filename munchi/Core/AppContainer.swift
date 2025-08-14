//
//  AppContainer.swift
//  munchi
//
//  Container for app services and dependencies
//

import Foundation

@MainActor
class AppContainer: ObservableObject {
    // Services
    let sessionService: SessionServiceProtocol
    let itemService: ItemServiceProtocol
    let voteService: VoteServiceProtocol
    let selectionService: SelectionServiceProtocol
    
    // App state
    @Published var currentSession: Session?
    @Published var currentParticipant: Participant?
    
    init() {
        // Initialize with in-memory implementations
        self.sessionService = InMemorySessionService()
        self.itemService = InMemoryItemService()
        self.voteService = InMemoryVoteService()
        self.selectionService = InMemorySelectionService()
    }
    
    // MARK: - Convenience Methods
    
    func createSession(restaurant: String, budgetCents: Int, dietaryTags: [String]) async throws {
        let session = try await sessionService.createSession(
            restaurant: restaurant,
            budgetCents: budgetCents,
            dietaryTags: dietaryTags
        )
        self.currentSession = session
        
        // Host automatically joins as first participant
        let host = Participant(displayName: "Host")
        self.currentParticipant = host
    }
    
    func joinSession(code: String, displayName: String) async throws {
        let (session, participant) = try await sessionService.joinSession(
            code: code,
            displayName: displayName
        )
        self.currentSession = session
        self.currentParticipant = participant
    }
    
    func leaveSession() {
        self.currentSession = nil
        self.currentParticipant = nil
    }
    
    var isInSession: Bool {
        return currentSession != nil && currentParticipant != nil
    }
}
