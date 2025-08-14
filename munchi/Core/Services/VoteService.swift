//
//  VoteService.swift
//  munchi
//
//  Service for managing votes and scoring
//

import Foundation

// MARK: - Protocol
protocol VoteServiceProtocol {
    func castVote(sessionCode: String, itemId: UUID, participantId: UUID, value: VoteValue) async throws
    func getVote(sessionCode: String, itemId: UUID, participantId: UUID) async throws -> Vote?
    func getItemScores(sessionCode: String) async throws -> [UUID: Int]
    func getVoteCount(sessionCode: String, itemId: UUID) async throws -> (love: Int, fine: Int, no: Int)
}

// MARK: - In-Memory Implementation
@MainActor
class InMemoryVoteService: VoteServiceProtocol, ObservableObject {
    private var sessionVotes: [String: [Vote]] = [:]
    
    func castVote(sessionCode: String, itemId: UUID, participantId: UUID, value: VoteValue) async throws {
        var votes = sessionVotes[sessionCode] ?? []
        
        // Remove existing vote from this participant for this item
        votes.removeAll { $0.itemId == itemId && $0.participantId == participantId }
        
        // Add new vote
        let vote = Vote(itemId: itemId, participantId: participantId, value: value)
        votes.append(vote)
        
        sessionVotes[sessionCode] = votes
    }
    
    func getVote(sessionCode: String, itemId: UUID, participantId: UUID) async throws -> Vote? {
        let votes = sessionVotes[sessionCode] ?? []
        return votes.first { $0.itemId == itemId && $0.participantId == participantId }
    }
    
    func getItemScores(sessionCode: String) async throws -> [UUID: Int] {
        let votes = sessionVotes[sessionCode] ?? []
        var scores: [UUID: Int] = [:]
        
        for vote in votes {
            scores[vote.itemId, default: 0] += vote.value.rawValue
        }
        
        return scores
    }
    
    func getVoteCount(sessionCode: String, itemId: UUID) async throws -> (love: Int, fine: Int, no: Int) {
        let votes = sessionVotes[sessionCode] ?? []
        let itemVotes = votes.filter { $0.itemId == itemId }
        
        let love = itemVotes.filter { $0.value == .love }.count
        let fine = itemVotes.filter { $0.value == .fine }.count
        let no = itemVotes.filter { $0.value == .no }.count
        
        return (love: love, fine: fine, no: no)
    }
}

// MARK: - Errors
enum VoteError: LocalizedError {
    case voteNotFound
    case invalidVoteValue
    
    var errorDescription: String? {
        switch self {
        case .voteNotFound:
            return "Vote not found."
        case .invalidVoteValue:
            return "Invalid vote value."
        }
    }
}
