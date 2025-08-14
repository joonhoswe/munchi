//
//  VoteViewModel.swift
//  munchi
//
//  ViewModel for voting on items
//

import Foundation

@MainActor
class VoteViewModel: ObservableObject {
    @Published var items: [Item] = []
    @Published var itemScores: [UUID: Int] = [:]
    @Published var userVotes: [UUID: VoteValue] = [:]
    @Published var voteCounts: [UUID: (love: Int, fine: Int, no: Int)] = [:]
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?
    
    private let container: AppContainer
    
    init(container: AppContainer) {
        self.container = container
    }
    
    func loadData() async {
        guard let sessionCode = container.currentSession?.code,
              let participantId = container.currentParticipant?.id else {
            return
        }
        
        isLoading = true
        errorMessage = nil
        
        do {
            // Load items
            items = try await container.itemService.getItems(sessionCode: sessionCode)
            
            // Load scores
            itemScores = try await container.voteService.getItemScores(sessionCode: sessionCode)
            
            // Load user's votes
            var votes: [UUID: VoteValue] = [:]
            for item in items {
                if let vote = try await container.voteService.getVote(
                    sessionCode: sessionCode,
                    itemId: item.id,
                    participantId: participantId
                ) {
                    votes[item.id] = vote.value
                }
            }
            userVotes = votes
            
            // Load vote counts
            var counts: [UUID: (love: Int, fine: Int, no: Int)] = [:]
            for item in items {
                counts[item.id] = try await container.voteService.getVoteCount(
                    sessionCode: sessionCode,
                    itemId: item.id
                )
            }
            voteCounts = counts
            
        } catch {
            errorMessage = error.localizedDescription
        }
        
        isLoading = false
    }
    
    func castVote(for item: Item, value: VoteValue) async {
        guard let sessionCode = container.currentSession?.code,
              let participantId = container.currentParticipant?.id else {
            return
        }
        
        do {
            try await container.voteService.castVote(
                sessionCode: sessionCode,
                itemId: item.id,
                participantId: participantId,
                value: value
            )
            
            // Update local state
            userVotes[item.id] = value
            
            // Refresh scores and counts
            itemScores = try await container.voteService.getItemScores(sessionCode: sessionCode)
            voteCounts[item.id] = try await container.voteService.getVoteCount(
                sessionCode: sessionCode,
                itemId: item.id
            )
            
        } catch {
            errorMessage = error.localizedDescription
        }
    }
    
    func getScore(for item: Item) -> Int {
        return itemScores[item.id] ?? 0
    }
    
    func getUserVote(for item: Item) -> VoteValue? {
        return userVotes[item.id]
    }
    
    func getVoteBreakdown(for item: Item) -> String {
        guard let counts = voteCounts[item.id] else {
            return "No votes yet"
        }
        
        let total = counts.love + counts.fine + counts.no
        if total == 0 {
            return "No votes yet"
        }
        
        return "❤️ \(counts.love) · 👍 \(counts.fine) · 👎 \(counts.no)"
    }
}
