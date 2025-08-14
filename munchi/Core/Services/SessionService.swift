//
//  SessionService.swift
//  munchi
//
//  Service for managing sessions
//

import Foundation

// MARK: - Protocol
protocol SessionServiceProtocol {
    func createSession(restaurant: String, budgetCents: Int, dietaryTags: [String]) async throws -> Session
    func joinSession(code: String, displayName: String) async throws -> (Session, Participant)
    func getSession(code: String) async throws -> Session?
    func getParticipants(sessionCode: String) async throws -> [Participant]
}

// MARK: - In-Memory Implementation
@MainActor
class InMemorySessionService: SessionServiceProtocol, ObservableObject {
    private var sessions: [String: Session] = [:]
    private var participants: [String: [Participant]] = [:]
    
    func createSession(restaurant: String, budgetCents: Int, dietaryTags: [String]) async throws -> Session {
        let code = generateJoinCode()
        let session = Session(code: code, restaurant: restaurant, budgetCents: budgetCents, dietaryTags: dietaryTags)
        
        sessions[code] = session
        participants[code] = []
        
        return session
    }
    
    func joinSession(code: String, displayName: String) async throws -> (Session, Participant) {
        guard let session = sessions[code] else {
            throw SessionError.sessionNotFound
        }
        
        // Check if name already exists
        let existingParticipants = participants[code] ?? []
        if existingParticipants.contains(where: { $0.displayName.lowercased() == displayName.lowercased() }) {
            throw SessionError.nameAlreadyTaken
        }
        
        let participant = Participant(displayName: displayName)
        participants[code, default: []].append(participant)
        
        return (session, participant)
    }
    
    func getSession(code: String) async throws -> Session? {
        return sessions[code]
    }
    
    func getParticipants(sessionCode: String) async throws -> [Participant] {
        return participants[sessionCode] ?? []
    }
    
    private func generateJoinCode() -> String {
        let characters = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789" // Avoiding confusing chars
        return String((0..<8).map { _ in characters.randomElement()! })
    }
}

// MARK: - Errors
enum SessionError: LocalizedError {
    case sessionNotFound
    case nameAlreadyTaken
    case invalidCode
    
    var errorDescription: String? {
        switch self {
        case .sessionNotFound:
            return "Session not found. Please check the join code."
        case .nameAlreadyTaken:
            return "This name is already taken. Please choose a different name."
        case .invalidCode:
            return "Invalid join code format."
        }
    }
}
