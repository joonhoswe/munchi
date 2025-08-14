//
//  NominateView.swift
//  munchi
//
//  View for joining sessions and nominating items
//

import SwiftUI

struct NominateView: View {
    @StateObject private var viewModel: NominateViewModel
    @ObservedObject private var container: AppContainer
    
    init(container: AppContainer) {
        self._container = ObservedObject(wrappedValue: container)
        self._viewModel = StateObject(wrappedValue: NominateViewModel(container: container))
    }
    
    var body: some View {
        NavigationView {
            Group {
                if !container.isInSession {
                    joinSessionView
                } else {
                    nominateItemsView
                }
            }
            .navigationTitle(container.isInSession ? "Nominate Items" : "Join Session")
            .task {
                if container.isInSession {
                    await viewModel.loadData()
                }
            }
        }
    }
    
    private var joinSessionView: some View {
        Form {
            Section {
                TextField("Join Code", text: $viewModel.joinCode)
                    .textContentType(.none)
                    .autocorrectionDisabled()
                    .textInputAutocapitalization(.characters)
                    .font(.system(.body, design: .monospaced))
                
                TextField("Your Name", text: $viewModel.displayName)
                    .textContentType(.name)
            } header: {
                Text("Session Details")
            } footer: {
                Text("Enter the 8-character join code shared by your group.")
            }
            
            Section {
                Button("Join Session") {
                    Task {
                        await viewModel.joinSession()
                    }
                }
                .disabled(!viewModel.canJoin || viewModel.isJoining)
            }
            
            if let errorMessage = viewModel.errorMessage {
                Section {
                    Text(errorMessage)
                        .foregroundStyle(.red)
                }
            }
        }
        .disabled(viewModel.isJoining)
    }
    
    private var nominateItemsView: some View {
        ScrollView {
            LazyVStack(spacing: 0) {
                if let session = container.currentSession {
                    sessionInfoSection(session)
                        .listRowInsets(EdgeInsets())
                        .background(Color(UIColor.secondarySystemGroupedBackground))
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                        .padding(.horizontal)
                        .padding(.top)
                }
                
                addItemSection
                    .listRowInsets(EdgeInsets())
                    .background(Color(UIColor.secondarySystemGroupedBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                    .padding(.horizontal)
                    .padding(.top)
                
                if !viewModel.items.isEmpty {
                    nominatedItemsSection
                        .listRowInsets(EdgeInsets())
                        .background(Color(UIColor.secondarySystemGroupedBackground))
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                        .padding(.horizontal)
                        .padding(.top)
                }
                
                if let errorMessage = viewModel.errorMessage {
                    VStack {
                        Text(errorMessage)
                            .foregroundStyle(.red)
                            .padding()
                    }
                    .background(Color(UIColor.secondarySystemGroupedBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                    .padding(.horizontal)
                    .padding(.top)
                }
                
                // Add bottom padding to ensure content isn't cut off
                Spacer()
                    .frame(height: 100)
            }
        }
        .background(Color(UIColor.systemGroupedBackground))
        .refreshable {
            await viewModel.loadData()
        }
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button("Leave") {
                    container.leaveSession()
                }
            }
        }
    }
    
    private func sessionInfoSection(_ session: Session) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Session Info")
                .font(.headline)
                .foregroundStyle(.primary)
            
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text("Restaurant:")
                    Spacer()
                    Text(session.restaurant)
                        .fontWeight(.medium)
                }
                
                HStack {
                    Text("Budget:")
                    Spacer()
                    Text(session.budgetCents.formattedAsCurrency)
                        .fontWeight(.medium)
                        .monospacedDigit()
                }
                
                if !session.dietaryTags.isEmpty {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Dietary Considerations:")
                        LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 2), spacing: 4) {
                            ForEach(session.dietaryTags, id: \.self) { tag in
                                HStack {
                                    if let dietaryTag = DietaryTag.allCases.first(where: { $0.rawValue == tag }) {
                                        Image(systemName: dietaryTag.sfSymbol)
                                    }
                                    Text(tag)
                                    Spacer()
                                }
                                .font(.caption)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(Color.secondary.opacity(0.1))
                                .clipShape(Capsule())
                            }
                        }
                    }
                }
                
                ShareLink(
                    item: "Join our Munchi session! Code: \(session.code)"
                ) {
                    Label("Share Session", systemImage: "square.and.arrow.up")
                }
                .buttonStyle(.bordered)
            }
        }
        .padding()
    }
    
    private var addItemSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Add Menu Item")
                .font(.headline)
                .foregroundStyle(.primary)
            
            VStack(spacing: 16) {
                TextField("Item Name", text: $viewModel.itemName)
                    .textContentType(.none)
                    .textFieldStyle(.roundedBorder)
                
                HStack {
                    Text("Price")
                    Spacer()
                    Text("$")
                    TextField("0.00", text: $viewModel.itemPriceText)
                        .keyboardType(.decimalPad)
                        .multilineTextAlignment(.trailing)
                        .monospacedDigit()
                        .textFieldStyle(.roundedBorder)
                        .frame(maxWidth: 100)
                }
                
                if !DietaryTag.allCases.isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Tags (Optional)")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                        
                        LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 3), spacing: 8) {
                            ForEach(DietaryTag.allCases, id: \.rawValue) { tag in
                                Button {
                                    viewModel.toggleItemTag(tag.rawValue)
                                } label: {
                                    HStack {
                                        Image(systemName: tag.sfSymbol)
                                            .font(.caption)
                                        Text(tag.rawValue)
                                            .font(.caption)
                                    }
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 4)
                                    .background(
                                        viewModel.selectedItemTags.contains(tag.rawValue) ?
                                        Color.blue.opacity(0.2) : Color.gray.opacity(0.1)
                                    )
                                    .foregroundStyle(
                                        viewModel.selectedItemTags.contains(tag.rawValue) ?
                                        Color.blue : Color.primary
                                    )
                                    .clipShape(Capsule())
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                }
                
                Button("Add Item") {
                    Task {
                        await viewModel.addItem()
                    }
                }
                .disabled(!viewModel.canAddItem || viewModel.isAddingItem)
                .buttonStyle(.borderedProminent)
                .frame(maxWidth: .infinity)
            }
        }
        .padding()
    }
    
    private var nominatedItemsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Nominated Items (\(container.liveItems.isEmpty ? viewModel.items.count : container.liveItems.count))")
                    .font(.headline)
                    .foregroundStyle(.primary)
                
                if !container.liveItems.isEmpty {
                    Image(systemName: "wifi")
                        .foregroundStyle(.green)
                        .font(.caption)
                }
                
                Spacer()
            }
            
            VStack(spacing: 8) {
                // Show real-time items if available, otherwise use view model items
                let itemsToShow = container.liveItems.isEmpty ? viewModel.items : container.liveItems
                
                ForEach(itemsToShow) { item in
                    ItemRowView(item: item, isRealTime: !container.liveItems.isEmpty) {
                        Task {
                            await viewModel.deleteItem(item)
                        }
                    }
                    .background(Color(UIColor.tertiarySystemGroupedBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 8))
                }
            }
        }
        .padding()
    }
}

// MARK: - Item Row View
struct ItemRowView: View {
    let item: Item
    let isRealTime: Bool
    let onDelete: () -> Void
    
    init(item: Item, isRealTime: Bool = false, onDelete: @escaping () -> Void) {
        self.item = item
        self.isRealTime = isRealTime
        self.onDelete = onDelete
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(item.name)
                        .fontWeight(.medium)
                        .font(.body)
                    Text(item.priceCents.formattedAsCurrency)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .monospacedDigit()
                }
                
                Spacer()
                
                Button {
                    onDelete()
                } label: {
                    Image(systemName: "trash")
                        .foregroundStyle(.red)
                        .font(.title3)
                }
                .accessibilityLabel("Delete \(item.name)")
            }
            
            if !item.tags.isEmpty {
                LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 4), spacing: 4) {
                    ForEach(item.tags, id: \.self) { tag in
                        HStack(spacing: 2) {
                            if let dietaryTag = DietaryTag.allCases.first(where: { $0.rawValue == tag }) {
                                Image(systemName: dietaryTag.sfSymbol)
                            }
                            Text(tag)
                        }
                        .font(.caption2)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(Color.secondary.opacity(0.1))
                        .clipShape(Capsule())
                    }
                }
            }
        }
        .padding()
    }
}

// MARK: - Preview
#Preview {
    NominateView(container: AppContainer())
}
