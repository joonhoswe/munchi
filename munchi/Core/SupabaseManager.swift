//
//  SupabaseManager.swift
//  munchi
//
//  Centralized Supabase client and configuration
//

import Foundation
import Supabase

@MainActor
class SupabaseManager: ObservableObject {
    static let shared = SupabaseManager()
    
    let client: SupabaseClient
    
    private init() {
        self.client = SupabaseClient(
            supabaseURL: URL(string: "https://xlpoatyylugtwlydehpu.supabase.co")!,
            supabaseKey: "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InhscG9hdHl5bHVndHdseWRlaHB1Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NTUxOTExMTksImV4cCI6MjA3MDc2NzExOX0.qAcdXNruykkcVw98eITRUzoVaOA_QKijaQieIixxvYA"
        )
    }
}

// MARK: - Database Models (matching Supabase schema)
struct SessionRow: Codable {
    let id: UUID
    let code: String
    let restaurant: String
    let budget_cents: Int
    let dietary_tags: [String]
    let created_at: Date
}

struct ParticipantRow: Codable {
    let id: UUID
    let session_code: String
    let display_name: String
    let joined_at: Date
}

struct ItemRow: Codable {
    let id: UUID
    let session_code: String
    let name: String
    let price_cents: Int
    let tags: [String]
    let nominated_by: UUID
    let created_at: Date
}

struct VoteRow: Codable {
    let id: UUID?
    let session_code: String
    let item_id: UUID
    let participant_id: UUID
    let vote_value: Int
    let created_at: Date?
}

// MARK: - Extensions for converting between models
extension Session {
    init(from row: SessionRow) {
        self.init(
            id: row.id,
            code: row.code,
            restaurant: row.restaurant,
            budgetCents: row.budget_cents,
            dietaryTags: row.dietary_tags
        )
    }
    
    func toInsertRow() -> SessionRow {
        SessionRow(
            id: self.id,
            code: self.code,
            restaurant: self.restaurant,
            budget_cents: self.budgetCents,
            dietary_tags: self.dietaryTags,
            created_at: self.createdAt
        )
    }
}

extension Participant {
    init(from row: ParticipantRow) {
        self.init(
            id: row.id,
            displayName: row.display_name
        )
    }
    
    func toInsertRow(sessionCode: String) -> ParticipantRow {
        ParticipantRow(
            id: self.id,
            session_code: sessionCode,
            display_name: self.displayName,
            joined_at: self.joinedAt
        )
    }
}

extension Item {
    init(from row: ItemRow) {
        self.init(
            id: row.id,
            name: row.name,
            priceCents: row.price_cents,
            tags: row.tags,
            nominatedBy: row.nominated_by
        )
    }
    
    func toInsertRow(sessionCode: String) -> ItemRow {
        ItemRow(
            id: self.id,
            session_code: sessionCode,
            name: self.name,
            price_cents: self.priceCents,
            tags: self.tags,
            nominated_by: self.nominatedBy,
            created_at: self.createdAt
        )
    }
}

extension Vote {
    init(from row: VoteRow) {
        self.init(
            itemId: row.item_id,
            participantId: row.participant_id,
            value: VoteValue(rawValue: row.vote_value) ?? .no
        )
    }
    
    func toInsertRow(sessionCode: String) -> VoteRow {
        VoteRow(
            id: nil,
            session_code: sessionCode,
            item_id: self.itemId,
            participant_id: self.participantId,
            vote_value: self.value.rawValue,
            created_at: nil
        )
    }
}
