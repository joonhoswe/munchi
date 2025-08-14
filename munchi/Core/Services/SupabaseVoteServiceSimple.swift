//
//  SupabaseVoteServiceSimple.swift
//  munchi
//
//  Simplified Supabase vote service
//

import Foundation
import Supabase

@MainActor
class SupabaseVoteServiceSimple: VoteServiceProtocol, ObservableObject {
    private let supabase = SupabaseManager.shared.client
    
    func castVote(sessionCode: String, itemId: UUID, participantId: UUID, value: VoteValue) async throws {
        let vote = Vote(itemId: itemId, participantId: participantId, value: value)
        let voteRow = vote.toInsertRow(sessionCode: sessionCode)
        
        do {
            // Use upsert to handle vote updates
            let _: VoteRow = try await supabase
                .from("votes")
                .upsert(voteRow)
                .select()
                .single()
                .execute()
                .value
        } catch {
            print("Failed to cast vote: \(error)")
            throw VoteError.invalidVoteValue
        }
    }
    
    func getVote(sessionCode: String, itemId: UUID, participantId: UUID) async throws -> Vote? {
        do {
            let voteRows: [VoteRow] = try await supabase
                .from("votes")
                .select()
                .eq("session_code", value: sessionCode)
                .eq("item_id", value: itemId)
                .eq("participant_id", value: participantId)
                .limit(1)
                .execute()
                .value
            
            return voteRows.first.map { Vote(from: $0) }
        } catch {
            print("Failed to get vote: \(error)")
            return nil
        }
    }
    
    func getItemScores(sessionCode: String) async throws -> [UUID: Int] {
        do {
            let voteRows: [VoteRow] = try await supabase
                .from("votes")
                .select()
                .eq("session_code", value: sessionCode)
                .execute()
                .value
            
            var scores: [UUID: Int] = [:]
            
            for voteRow in voteRows {
                let itemId = voteRow.item_id
                let points = VoteValue(rawValue: voteRow.vote_value)?.points ?? 0
                scores[itemId, default: 0] += points
            }
            
            return scores
        } catch {
            print("Failed to get item scores: \(error)")
            throw VoteError.voteNotFound
        }
    }
    
    func getVoteCount(sessionCode: String, itemId: UUID) async throws -> (love: Int, fine: Int, no: Int) {
        do {
            let voteRows: [VoteRow] = try await supabase
                .from("votes")
                .select()
                .eq("session_code", value: sessionCode)
                .eq("item_id", value: itemId)
                .execute()
                .value
            
            var love = 0, fine = 0, no = 0
            
            for voteRow in voteRows {
                switch VoteValue(rawValue: voteRow.vote_value) {
                case .love: love += 1
                case .fine: fine += 1
                case .no: no += 1
                case .none: break
                }
            }
            
            return (love: love, fine: fine, no: no)
        } catch {
            print("Failed to get vote count: \(error)")
            throw VoteError.voteNotFound
        }
    }
}
