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
        VStack(spacing: 16) {
            if let session = container.currentSession {
                sessionInfoSection(session)
            }
            
            addItemSection
            
            if !viewModel.items.isEmpty {
                nominatedItemsSection
            }
            
            if let errorMessage = viewModel.errorMessage {
                errorSection(errorMessage)
            }
            
            Spacer()
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 12)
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
                .fontWeight(.semibold)
            
            VStack(spacing: 8) {
                HStack {
                    Text("Restaurant")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Spacer()
                    Text(session.restaurant)
                        .font(.subheadline)
                        .fontWeight(.medium)
                }
                
                HStack {
                    Text("Budget")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Spacer()
                    Text(session.budgetCents.formattedAsCurrency)
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .monospacedDigit()
                }
                
                if !session.dietaryTags.isEmpty {
                    VStack(alignment: .leading, spacing: 6) {
                        HStack {
                            Text("Dietary Tags")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                            Spacer()
                        }
                        
                        LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 3), spacing: 6) {
                            ForEach(session.dietaryTags, id: \.self) { tag in
                                HStack(spacing: 4) {
                                    if let dietaryTag = DietaryTag.allCases.first(where: { $0.rawValue == tag }) {
                                        Image(systemName: dietaryTag.sfSymbol)
                                            .font(.caption2)
                                    }
                                    Text(tag)
                                        .font(.caption2)
                                        .lineLimit(1)
                                }
                                .padding(.horizontal, 6)
                                .padding(.vertical, 3)
                                .background(Color(.systemGray6))
                                .clipShape(Capsule())
                            }
                        }
                    }
                }
                
                ShareLink(
                    item: "Join our Munchi session! Code: \(session.code)"
                ) {
                    Label("Share Session", systemImage: "square.and.arrow.up")
                        .font(.caption)
                }
                .buttonStyle(.bordered)
                .controlSize(.small)
            }
        }
        .padding(16)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 12))
    }
    
    private var addItemSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Add Menu Item")
                .font(.headline)
                .fontWeight(.semibold)
            
            VStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Item Name")
                        .font(.caption)
                        .fontWeight(.medium)
                        .foregroundStyle(.secondary)
                    
                    TextField("Enter item name", text: $viewModel.itemName)
                        .textContentType(.none)
                        .textFieldStyle(.roundedBorder)
                        .font(.subheadline)
                }
                
                VStack(alignment: .leading, spacing: 4) {
                    Text("Price")
                        .font(.caption)
                        .fontWeight(.medium)
                        .foregroundStyle(.secondary)
                    
                    HStack {
                        Text("$")
                            .font(.subheadline)
                            .fontWeight(.medium)
                            .foregroundStyle(.secondary)
                        
                        TextField("0.00", text: $viewModel.itemPriceText)
                            .keyboardType(.decimalPad)
                            .textFieldStyle(.roundedBorder)
                            .font(.subheadline)
                            .fontWeight(.medium)
                            .monospacedDigit()
                    }
                }
                
                if !DietaryTag.allCases.isEmpty {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Tags (Optional)")
                            .font(.caption)
                            .fontWeight(.medium)
                            .foregroundStyle(.secondary)
                        
                        LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 2), spacing: 8) {
                            ForEach(DietaryTag.allCases, id: \.rawValue) { tag in
                                dietaryTagButton(for: tag)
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
                .controlSize(.regular)
            }
        }
        .padding(16)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 12))
    }
    
    private func dietaryTagButton(for tag: DietaryTag) -> some View {
        Button {
            viewModel.toggleItemTag(tag.rawValue)
        } label: {
            HStack(spacing: 8) {
                Image(systemName: tag.sfSymbol)
                    .font(.footnote)
                    .foregroundStyle(viewModel.selectedItemTags.contains(tag.rawValue) ? 
                                   .blue : .secondary)
                    .frame(width: 14)
                
                Text(tag.rawValue)
                    .font(.footnote)
                    .fontWeight(.medium)
                    .foregroundStyle(viewModel.selectedItemTags.contains(tag.rawValue) ? 
                                   .blue : .primary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.85)
                
                Spacer()
                
                Image(systemName: viewModel.selectedItemTags.contains(tag.rawValue) ? 
                      "checkmark.circle.fill" : "circle")
                    .font(.footnote)
                    .foregroundStyle(viewModel.selectedItemTags.contains(tag.rawValue) ? 
                                   .blue : .secondary)
                    .frame(width: 14)
            }
            .frame(maxWidth: .infinity, minHeight: 36, alignment: .leading)
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background {
                RoundedRectangle(cornerRadius: 6)
                    .fill(viewModel.selectedItemTags.contains(tag.rawValue) ? 
                         Color.blue.opacity(0.1) : Color(.systemGray6))
                    .stroke(viewModel.selectedItemTags.contains(tag.rawValue) ? 
                           Color.blue : Color.clear, lineWidth: 1.5)
            }
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(tag.rawValue) dietary tag")
        .accessibilityAddTraits(viewModel.selectedItemTags.contains(tag.rawValue) ? .isSelected : [])
    }
    
    private func errorSection(_ errorMessage: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: "exclamationmark.triangle.fill")
                    .foregroundStyle(.red)
                Text("Error")
                    .font(.headline)
                    .fontWeight(.semibold)
            }
            
            Text(errorMessage)
                .font(.subheadline)
                .foregroundStyle(.red)
        }
        .padding(16)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 12))
    }
    
    private var nominatedItemsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Nominated Items (\(container.liveItems.isEmpty ? viewModel.items.count : container.liveItems.count))")
                    .font(.headline)
                    .fontWeight(.semibold)
                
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
                    .background(Color(.systemGray6))
                    .clipShape(RoundedRectangle(cornerRadius: 8))
                }
            }
        }
        .padding(16)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 12))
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
