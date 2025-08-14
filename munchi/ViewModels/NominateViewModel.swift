//
//  NominateViewModel.swift
//  munchi
//
//  ViewModel for joining sessions and nominating items
//

import Foundation

@MainActor
class NominateViewModel: ObservableObject {
    // Join session state
    @Published var joinCode: String = ""
    @Published var displayName: String = ""
    @Published var isJoining: Bool = false
    
    // Add item state
    @Published var itemName: String = ""
    @Published var itemPriceText: String = ""
    @Published var selectedItemTags: Set<String> = []
    @Published var isAddingItem: Bool = false
    
    // Data state
    @Published var items: [Item] = []
    @Published var participants: [Participant] = []
    @Published var errorMessage: String?
    
    private let container: AppContainer
    
    init(container: AppContainer) {
        self.container = container
    }
    
    var itemPriceCents: Int {
        guard let price = Double(itemPriceText) else { return 0 }
        return Int(price * 100)
    }
    
    var canJoin: Bool {
        return !joinCode.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
               !displayName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
    
    var canAddItem: Bool {
        return !itemName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
               itemPriceCents > 0 &&
               container.currentSession != nil &&
               container.currentParticipant != nil
    }
    
    func joinSession() async {
        guard canJoin else {
            errorMessage = "Please enter both join code and display name."
            return
        }
        
        isJoining = true
        errorMessage = nil
        
        do {
            try await container.joinSession(
                code: joinCode.trimmingCharacters(in: .whitespacesAndNewlines).uppercased(),
                displayName: displayName.trimmingCharacters(in: .whitespacesAndNewlines)
            )
            await loadData()
        } catch {
            errorMessage = error.localizedDescription
        }
        
        isJoining = false
    }
    
    func addItem() async {
        guard canAddItem,
              let sessionCode = container.currentSession?.code,
              let participantId = container.currentParticipant?.id else {
            errorMessage = "Unable to add item. Please check your session status."
            return
        }
        
        isAddingItem = true
        errorMessage = nil
        
        do {
            let newItem = try await container.itemService.addItem(
                sessionCode: sessionCode,
                name: itemName.trimmingCharacters(in: .whitespacesAndNewlines),
                priceCents: itemPriceCents,
                tags: Array(selectedItemTags),
                nominatedBy: participantId
            )
            
            items.append(newItem)
            
            // Clear form
            itemName = ""
            itemPriceText = ""
            selectedItemTags.removeAll()
            
        } catch {
            errorMessage = error.localizedDescription
        }
        
        isAddingItem = false
    }
    
    func loadData() async {
        guard let sessionCode = container.currentSession?.code else { return }
        
        do {
            async let itemsTask = container.itemService.getItems(sessionCode: sessionCode)
            async let participantsTask = container.sessionService.getParticipants(sessionCode: sessionCode)
            
            self.items = try await itemsTask
            self.participants = try await participantsTask
        } catch {
            errorMessage = error.localizedDescription
        }
    }
    
    func toggleItemTag(_ tag: String) {
        if selectedItemTags.contains(tag) {
            selectedItemTags.remove(tag)
        } else {
            selectedItemTags.insert(tag)
        }
    }
    
    func deleteItem(_ item: Item) async {
        guard let sessionCode = container.currentSession?.code else { return }
        
        do {
            try await container.itemService.deleteItem(sessionCode: sessionCode, itemId: item.id)
            items.removeAll { $0.id == item.id }
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
