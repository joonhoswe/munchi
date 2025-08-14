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
        List {
            summarySection(selection)
            
            if !selection.items.isEmpty {
                selectedItemsSection(selection.items)
            }
            
            rationaleSection(selection.rationale)
            
            if let errorMessage = viewModel.errorMessage {
                Section {
                    Text(errorMessage)
                        .foregroundStyle(.red)
                }
            }
        }
    }
    
    private func summarySection(_ selection: Selection) -> some View {
        Section {
            VStack(spacing: 16) {
                // Budget overview
                HStack {
                    Text("Total Selected:")
                        .font(.headline)
                    Spacer()
                    Text(selection.totalCents.formattedAsCurrency)
                        .font(.headline)
                        .fontWeight(.bold)
                        .monospacedDigit()
                }
                
                HStack {
                    Text("Budget:")
                        .foregroundStyle(.secondary)
                    Spacer()
                    Text(viewModel.totalBudgetFormatted)
                        .foregroundStyle(.secondary)
                        .monospacedDigit()
                }
                
                HStack {
                    Text("Remaining:")
                        .foregroundStyle(.secondary)
                    Spacer()
                    Text(viewModel.budgetRemainingFormatted)
                        .foregroundStyle(viewModel.budgetRemaining >= 0 ? .green : .red)
                        .fontWeight(.medium)
                        .monospacedDigit()
                }
                
                // Progress bar
                GeometryReader { geometry in
                    ZStack(alignment: .leading) {
                        Rectangle()
                            .fill(Color.gray.opacity(0.2))
                            .frame(height: 8)
                            .clipShape(Capsule())
                        
                        Rectangle()
                            .fill(Color.green)
                            .frame(
                                width: min(geometry.size.width, 
                                          geometry.size.width * CGFloat(selection.totalCents) / CGFloat(container.currentSession?.budgetCents ?? 1)),
                                height: 8
                            )
                            .clipShape(Capsule())
                    }
                }
                .frame(height: 8)
            }
            .padding(.vertical, 8)
        } header: {
            Text("Budget Summary")
        }
    }
    
    private func selectedItemsSection(_ items: [ItemSelection]) -> some View {
        Section {
            ForEach(items) { itemSelection in
                ResultItemRowView(itemSelection: itemSelection)
            }
        } header: {
            Text("Selected Items (\(items.count))")
        }
    }
    
    private func rationaleSection(_ rationale: String) -> some View {
        Section {
            Text(rationale)
                .font(.body)
                .foregroundStyle(.secondary)
        } header: {
            Text("Selection Rationale")
        }
    }
}

// MARK: - Result Item Row
struct ResultItemRowView: View {
    let itemSelection: ItemSelection
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(itemSelection.item.name)
                        .fontWeight(.medium)
                    Text(itemSelection.item.priceCents.formattedAsCurrency)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .monospacedDigit()
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 2) {
                    HStack {
                        Image(systemName: "star.fill")
                            .foregroundStyle(.yellow)
                            .font(.caption)
                        Text("\(itemSelection.score)")
                            .font(.subheadline)
                            .fontWeight(.medium)
                            .monospacedDigit()
                    }
                    
                    Text("Group Score")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
            }
            
            if !itemSelection.item.tags.isEmpty {
                LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 4), spacing: 4) {
                    ForEach(itemSelection.item.tags, id: \.self) { tag in
                        HStack {
                            if let dietaryTag = DietaryTag.allCases.first(where: { $0.rawValue == tag }) {
                                Image(systemName: dietaryTag.sfSymbol)
                                    .font(.caption2)
                            }
                            Text(tag)
                                .font(.caption2)
                        }
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(Color.green.opacity(0.1))
                        .foregroundStyle(.green)
                        .clipShape(Capsule())
                    }
                }
            }
            
            Text(itemSelection.reasonSelected)
                .font(.caption)
                .foregroundStyle(.secondary)
                .italic()
        }
        .padding(.vertical, 4)
    }
}

// MARK: - Preview
#Preview {
    ResultsView(container: AppContainer())
}
