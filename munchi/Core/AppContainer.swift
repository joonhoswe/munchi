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
    
    // Note: Real-time services will be implemented in future versions
    
    // App state
    @Published var currentSession: Session?
    @Published var currentParticipant: Participant?
    
    // Real-time state (when using Supabase)
    @Published var liveParticipants: [Participant] = []
    @Published var liveItems: [Item] = []
    @Published var liveItemScores: [UUID: Int] = [:]
    
    init() {
        switch AppConfiguration.currentMode {
        case .local:
            // Initialize with in-memory implementations
            self.sessionService = InMemorySessionService()
            self.itemService = InMemoryItemService()
            self.voteService = InMemoryVoteService()
            self.selectionService = InMemorySelectionService()
            
            // Local mode uses in-memory services
            
        case .supabase:
            // Initialize with simple Supabase implementations (no real-time for now)
            self.sessionService = SupabaseSessionServiceSimple()
            self.itemService = SupabaseItemServiceSimple()
            self.voteService = SupabaseVoteServiceSimple()
            self.selectionService = InMemorySelectionService() // Selection logic stays local
            
            // Simple Supabase mode (real-time to be added later)
        }
    }
    
    // Real-time features will be implemented in future versions
    
    // MARK: - Convenience Methods
    
    func createSession(restaurant: String, budgetCents: Int, dietaryTags: [String]) async throws {
        let session = try await sessionService.createSession(
            restaurant: restaurant,
            budgetCents: budgetCents,
            dietaryTags: dietaryTags
        )
        self.currentSession = session
        
        // Host automatically joins as first participant - create in database too!
        let (_, host) = try await sessionService.joinSession(
            code: session.code,
            displayName: "Host"
        )
        self.currentParticipant = host
        
        print("✅ Host participant created with ID: \(host.id)")
        
        // Real-time subscriptions will be added in future versions
    }
    
    func joinSession(code: String, displayName: String) async throws {
        let (session, participant) = try await sessionService.joinSession(
            code: code,
            displayName: displayName
        )
        self.currentSession = session
        self.currentParticipant = participant
        
        // Real-time subscriptions will be added in future versions
    }
    
    func leaveSession() {
        self.currentSession = nil
        self.currentParticipant = nil
        
        // Clear state
        liveParticipants = []
        liveItems = []
        liveItemScores = [:]
    }
    
    var isInSession: Bool {
        return currentSession != nil && currentParticipant != nil
    }
    
    // MARK: - Real-time features will be implemented in future versions
    
    // MARK: - Real-time Data Access
    
    /// Get current participants (real-time if available, otherwise fetch)
    func getCurrentParticipants() async -> [Participant] {
        if AppConfiguration.currentMode == .supabase && !liveParticipants.isEmpty {
            return liveParticipants
        } else if let sessionCode = currentSession?.code {
            do {
                return try await sessionService.getParticipants(sessionCode: sessionCode)
            } catch {
                return []
            }
        }
        return []
    }
    
    /// Get current items (real-time if available, otherwise fetch)
    func getCurrentItems() async -> [Item] {
        if AppConfiguration.currentMode == .supabase && !liveItems.isEmpty {
            return liveItems
        } else if let sessionCode = currentSession?.code {
            do {
                return try await itemService.getItems(sessionCode: sessionCode)
            } catch {
                return []
            }
        }
        return []
    }
    
    /// Get current item scores (real-time if available, otherwise fetch)
    func getCurrentItemScores() async -> [UUID: Int] {
        if AppConfiguration.currentMode == .supabase && !liveItemScores.isEmpty {
            return liveItemScores
        } else if let sessionCode = currentSession?.code {
            do {
                return try await voteService.getItemScores(sessionCode: sessionCode)
            } catch {
                return [:]
            }
        }
        return [:]
    }
}
