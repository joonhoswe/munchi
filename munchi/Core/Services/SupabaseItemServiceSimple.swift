//
//  SupabaseItemServiceSimple.swift
//  munchi
//
//  Simplified Supabase item service
//

import Foundation
import Supabase

@MainActor
class SupabaseItemServiceSimple: ItemServiceProtocol, ObservableObject {
    private let supabase = SupabaseManager.shared.client
    
    func addItem(sessionCode: String, name: String, priceCents: Int, tags: [String], nominatedBy: UUID) async throws -> Item {
        print("🔍 Adding item - Session: \(sessionCode), Name: \(name), Price: \(priceCents)")
        
        guard !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            throw ItemError.emptyName
        }
        
        guard priceCents >= 0 else {
            throw ItemError.invalidPrice
        }
        
        // First, verify the session exists
        do {
            let sessionExists: [SessionRow] = try await supabase
                .from("sessions")
                .select()
                .eq("code", value: sessionCode)
                .limit(1)
                .execute()
                .value
            
            if sessionExists.isEmpty {
                print("❌ Session \(sessionCode) does not exist!")
                throw ItemError.itemNotFound
            } else {
                print("✅ Session \(sessionCode) exists")
            }
        } catch {
            print("❌ Failed to verify session: \(error)")
            throw ItemError.itemNotFound
        }
        
        let item = Item(name: name, priceCents: priceCents, tags: tags, nominatedBy: nominatedBy)
        let itemRow = item.toInsertRow(sessionCode: sessionCode)
        
        do {
            let _: ItemRow = try await supabase
                .from("items")
                .insert(itemRow)
                .select()
                .single()
                .execute()
                .value
            
            return item
        } catch {
            print("Failed to add item - Detailed error: \(error)")
            print("Item data being inserted: \(itemRow)")
            // Check if it's a specific database error
            if let errorDescription = (error as? LocalizedError)?.errorDescription {
                print("Error description: \(errorDescription)")
            }
            throw ItemError.itemNotFound
        }
    }
    
    func getItems(sessionCode: String) async throws -> [Item] {
        do {
            let itemRows: [ItemRow] = try await supabase
                .from("items")
                .select()
                .eq("session_code", value: sessionCode)
                .order("created_at")
                .execute()
                .value
            
            return itemRows.map { Item(from: $0) }
        } catch {
            print("Failed to get items: \(error)")
            throw ItemError.itemNotFound
        }
    }
    
    func deleteItem(sessionCode: String, itemId: UUID) async throws {
        do {
            try await supabase
                .from("items")
                .delete()
                .eq("id", value: itemId)
                .eq("session_code", value: sessionCode)
                .execute()
        } catch {
            print("Failed to delete item: \(error)")
            throw ItemError.itemNotFound
        }
    }
}
