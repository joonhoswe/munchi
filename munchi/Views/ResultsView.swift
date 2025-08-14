//
//  ResultsView.swift
//  munchi
//
//  View for displaying final selection results
//

import SwiftUI

struct ResultsView: View {
    @StateObject private var viewModel: ResultsViewModel
    @ObservedObject private var container: AppContainer
    
    init(container: AppContainer) {
        self._container = ObservedObject(wrappedValue: container)
        self._viewModel = StateObject(wrappedValue: ResultsViewModel(container: container))
    }
    
    var body: some View {
        NavigationView {
            Group {
                if viewModel.isLoading {
                    loadingView
                } else if let selection = viewModel.selection {
                    resultsView(selection)
                } else {
                    emptyStateView
                }
            }
            .navigationTitle("Results")
            .task {
                await viewModel.computeResults()
            }
            .refreshable {
                await viewModel.computeResults()
            }
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Leave") {
                        container.leaveSession()
                    }
                }
            }
        }
    }
    
    private var loadingView: some View {
        VStack(spacing: 16) {
            ProgressView()
                .scaleEffect(1.2)
            Text("Computing optimal selection...")
                .font(.headline)
                .foregroundStyle(.secondary)
        }
    }
    
    private var emptyStateView: some View {
        ContentUnavailableView(
            "No Results Available",
            systemImage: "chart.bar",
            description: Text("Add some items and votes first, then check back here for the group's optimal selection!")
        )
    }
    
    private func resultsView(_ selection: Selection) -> some View {
        ScrollView {
            LazyVStack(spacing: 24) {
                // Hero section with big numbers
                heroSection(selection)
                
                // Per-person split
                perPersonSection(selection)
                
                if !selection.items.isEmpty {
                    selectedItemsSection(selection.items)
                }
                
                rationaleSection(selection.rationale)
                
                if let errorMessage = viewModel.errorMessage {
                    errorSection(errorMessage)
                }
                
                // Bottom padding
                Spacer()
                    .frame(height: 80)
            }
            .padding(.horizontal, 20)
            .padding(.top, 16)
        }
        .background(Color(UIColor.systemGroupedBackground))
    }
    
    // MARK: - Modern Sections
    
    private func heroSection(_ selection: Selection) -> some View {
        VStack(spacing: 20) {
            // Main total amount - hero number
            VStack(spacing: 8) {
                Text("Group Total")
                    .font(.title3)
                    .fontWeight(.medium)
                    .foregroundStyle(.secondary)
                
                Text(selection.totalAmount)
                    .font(.system(size: 48, weight: .bold, design: .rounded))
                    .foregroundStyle(.primary)
                    .monospacedDigit()
            }
            
            // Budget progress indicator
            VStack(spacing: 12) {
                HStack {
                    Text("Budget Used")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    Spacer()
                    Text("\(Int((Double(selection.totalCents) / Double(container.currentSession?.budgetCents ?? 1) * 100)))%")
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .foregroundStyle(.secondary)
                        .monospacedDigit()
                }
                
                ProgressView(value: Double(selection.totalCents), total: Double(container.currentSession?.budgetCents ?? 1))
                    .progressViewStyle(.linear)
                    .scaleEffect(y: 2.0)
                    .clipShape(Capsule())
                
                HStack {
                    Text("Used: \(selection.totalAmount)")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Spacer()
                    Text("Budget: \(viewModel.totalBudgetFormatted)")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .padding(24)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 16))
    }
    
    private func perPersonSection(_ selection: Selection) -> some View {
        VStack(spacing: 16) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Per Person")
                        .font(.headline)
                        .fontWeight(.semibold)
                    Text("\(selection.participantCount) people")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 4) {
                    Text(selection.perPersonAmount)
                        .font(.title2)
                        .fontWeight(.bold)
                        .monospacedDigit()
                    Text("each")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
            }
            
            // Visual split representation
            HStack(spacing: 8) {
                ForEach(0..<min(selection.participantCount, 6), id: \.self) { _ in
                    VStack(spacing: 4) {
                        Circle()
                            .fill(.blue.gradient)
                            .frame(width: 32, height: 32)
                            .overlay {
                                Image(systemName: "person.fill")
                                    .font(.caption)
                                    .foregroundStyle(.white)
                            }
                        Text(selection.perPersonAmount)
                            .font(.caption2)
                            .fontWeight(.medium)
                            .monospacedDigit()
                    }
                }
                
                if selection.participantCount > 6 {
                    VStack(spacing: 4) {
                        Circle()
                            .fill(.gray.gradient)
                            .frame(width: 32, height: 32)
                            .overlay {
                                Text("+\(selection.participantCount - 6)")
                                    .font(.caption2)
                                    .fontWeight(.bold)
                                    .foregroundStyle(.white)
                            }
                        Text(selection.perPersonAmount)
                            .font(.caption2)
                            .fontWeight(.medium)
                            .monospacedDigit()
                    }
                }
            }
            .frame(maxWidth: .infinity)
        }
        .padding(20)
        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 16))
    }
    
    private func selectedItemsSection(_ items: [ItemSelection]) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Selected Items")
                    .font(.title2)
                    .fontWeight(.bold)
                
                Spacer()
                
                Text("\(items.count)")
                    .font(.title3)
                    .fontWeight(.semibold)
                    .foregroundStyle(.secondary)
            }
            
            LazyVStack(spacing: 12) {
                ForEach(items) { itemSelection in
                    ModernResultItemRowView(itemSelection: itemSelection)
                }
            }
        }
        .padding(20)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16))
    }
    
    private func rationaleSection(_ rationale: String) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("How We Chose")
                .font(.title3)
                .fontWeight(.semibold)
            
            Text(rationale)
                .font(.body)
                .foregroundStyle(.secondary)
                .lineSpacing(4)
        }
        .padding(20)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16))
    }
    
    private func errorSection(_ errorMessage: String) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "exclamationmark.triangle.fill")
                    .foregroundStyle(.red)
                Text("Error")
                    .font(.headline)
                    .fontWeight(.semibold)
            }
            
            Text(errorMessage)
                .font(.body)
                .foregroundStyle(.secondary)
        }
        .padding(20)
        .background(.red.opacity(0.1), in: RoundedRectangle(cornerRadius: 16))
    }
}

// MARK: - Modern Result Item Row
struct ModernResultItemRowView: View {
    let itemSelection: ItemSelection
    
    var body: some View {
        HStack(spacing: 16) {
            // Score circle
            ZStack {
                Circle()
                    .fill(.blue.gradient)
                    .frame(width: 44, height: 44)
                
                VStack(spacing: 0) {
                    Text("\(itemSelection.score)")
                        .font(.caption)
                        .fontWeight(.bold)
                        .foregroundStyle(.white)
                        .monospacedDigit()
                    Text("pts")
                        .font(.caption2)
                        .foregroundStyle(.white.opacity(0.8))
                }
            }
            
            // Item info
            VStack(alignment: .leading, spacing: 4) {
                Text(itemSelection.item.name)
                    .font(.headline)
                    .fontWeight(.semibold)
                    .lineLimit(2)
                
                Text(itemSelection.item.priceCents.formattedAsCurrency)
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundStyle(.secondary)
                    .monospacedDigit()
                
                if !itemSelection.item.tags.isEmpty {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 6) {
                            ForEach(itemSelection.item.tags, id: \.self) { tag in
                                HStack(spacing: 4) {
                                    if let dietaryTag = DietaryTag.allCases.first(where: { $0.rawValue == tag }) {
                                        Image(systemName: dietaryTag.sfSymbol)
                                            .font(.caption2)
                                    }
                                    Text(tag)
                                        .font(.caption2)
                                        .fontWeight(.medium)
                                }
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(.green.opacity(0.15), in: Capsule())
                                .foregroundStyle(.green)
                            }
                        }
                        .padding(.horizontal, 1)
                    }
                }
            }
            
            Spacer()
        }
        .padding(16)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 12))
    }
}

// MARK: - Legacy Result Item Row (kept for compatibility)
struct ResultItemRowView: View {
    let itemSelection: ItemSelection
    
    var body: some View {
        ModernResultItemRowView(itemSelection: itemSelection)
    }
}

// MARK: - Preview
#Preview {
    ResultsView(container: AppContainer())
}
