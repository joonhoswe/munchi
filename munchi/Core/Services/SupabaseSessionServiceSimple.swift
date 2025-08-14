//
//  SupabaseSessionServiceSimple.swift
//  munchi
//
//  Simplified Supabase session service (no real-time for now)
//

import Foundation
import Supabase

@MainActor
class SupabaseSessionServiceSimple: SessionServiceProtocol, ObservableObject {
    private let supabase = SupabaseManager.shared.client
    
    func createSession(restaurant: String, budgetCents: Int, dietaryTags: [String]) async throws -> Session {
        let code = generateJoinCode()
        let session = Session(code: code, restaurant: restaurant, budgetCents: budgetCents, dietaryTags: dietaryTags)
        
        do {
            // First create the session
            let _: SessionRow = try await supabase
                .from("sessions")
                .insert(session.toInsertRow())
                .select()
                .single()
                .execute()
                .value
            
            print("✅ Session created: \(code)")
            return session
        } catch {
            print("Failed to create session: \(error)")
            throw SessionError.sessionNotFound
        }
    }
    
    func joinSession(code: String, displayName: String) async throws -> (Session, Participant) {
        // First, verify session exists
        do {
            let sessionRow: SessionRow = try await supabase
                .from("sessions")
                .select()
                .eq("code", value: code)
                .single()
                .execute()
                .value
            
            let session = Session(from: sessionRow)
            
            // Check if name already exists
            let existingParticipants: [ParticipantRow] = try await supabase
                .from("participants")
                .select()
                .eq("session_code", value: code)
                .ilike("display_name", pattern: displayName)
                .execute()
                .value
            
            if !existingParticipants.isEmpty {
                throw SessionError.nameAlreadyTaken
            }
            
            // Create participant
            let participant = Participant(displayName: displayName)
            let participantRow = participant.toInsertRow(sessionCode: code)
            
            let _: ParticipantRow = try await supabase
                .from("participants")
                .insert(participantRow)
                .select()
                .single()
                .execute()
                .value
            
            return (session, participant)
        } catch {
            print("Failed to join session: \(error)")
            throw SessionError.sessionNotFound
        }
    }
    
    func getSession(code: String) async throws -> Session? {
        do {
            let sessionRow: SessionRow = try await supabase
                .from("sessions")
                .select()
                .eq("code", value: code)
                .single()
                .execute()
                .value
            
            return Session(from: sessionRow)
        } catch {
            print("Failed to get session: \(error)")
            return nil
        }
    }
    
    func getParticipants(sessionCode: String) async throws -> [Participant] {
        do {
            let participantRows: [ParticipantRow] = try await supabase
                .from("participants")
                .select()
                .eq("session_code", value: sessionCode)
                .order("joined_at")
                .execute()
                .value
            
            return participantRows.map { Participant(from: $0) }
        } catch {
            print("Failed to get participants: \(error)")
            throw SessionError.sessionNotFound
        }
    }
    
    private func generateJoinCode() -> String {
        let characters = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789" // Avoiding confusing chars
        return String((0..<8).map { _ in characters.randomElement()! })
    }
}