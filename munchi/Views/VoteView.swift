//
//  VoteView.swift
//  munchi
//
//  View for voting on nominated items
//

import SwiftUI

struct VoteView: View {
    @StateObject private var viewModel: VoteViewModel
    @ObservedObject private var container: AppContainer
    
    init(container: AppContainer) {
        self._container = ObservedObject(wrappedValue: container)
        self._viewModel = StateObject(wrappedValue: VoteViewModel(container: container))
    }
    
    var body: some View {
        NavigationView {
            Group {
                if viewModel.items.isEmpty && !viewModel.isLoading {
                    emptyStateView
                } else {
                    votingListView
                }
            }
            .navigationTitle("Vote on Items")
            .task {
                await viewModel.loadData()
            }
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
    }
    
    private var emptyStateView: some View {
        ContentUnavailableView(
            "No Items Yet",
            systemImage: "list.bullet",
            description: Text("Head to the Nominate tab to add some menu items to vote on!")
        )
    }
    
    private var votingListView: some View {
        List {
            if let session = container.currentSession {
                sessionHeaderSection(session)
            }
            
            if viewModel.isLoading {
                Section {
                    HStack {
                        ProgressView()
                            .scaleEffect(0.8)
                        Text("Loading items...")
                            .foregroundStyle(.secondary)
                    }
                }
            } else {
                votingSection
            }
            
            if let errorMessage = viewModel.errorMessage {
                Section {
                    Text(errorMessage)
                        .foregroundStyle(.red)
                }
            }
        }
    }
    
    private func sessionHeaderSection(_ session: Session) -> some View {
        Section {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text(session.restaurant)
                        .font(.headline)
                    Spacer()
                    Text(session.budgetCents.formattedAsCurrency)
                        .font(.headline)
                        .monospacedDigit()
                }
                
                Text("Vote Love (2 pts), Fine (1 pt), or No (0 pts) for each item")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        } header: {
            Text("Session")
        }
    }
    
    private var votingSection: some View {
        Section {
            ForEach(viewModel.items) { item in
                VotingItemRowView(
                    item: item,
                    currentVote: viewModel.getUserVote(for: item),
                    score: viewModel.getScore(for: item),
                    voteBreakdown: viewModel.getVoteBreakdown(for: item)
                ) { vote in
                    Task {
                        await viewModel.castVote(for: item, value: vote)
                    }
                }
            }
        } header: {
            Text("Items (\(viewModel.items.count))")
        }
    }
}

// MARK: - Voting Item Row
struct VotingItemRowView: View {
    let item: Item
    let currentVote: VoteValue?
    let score: Int
    let voteBreakdown: String
    let onVote: (VoteValue) -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Item info
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(item.name)
                        .fontWeight(.medium)
                    Text(item.priceCents.formattedAsCurrency)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .monospacedDigit()
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 2) {
                    Text("Score: \(score)")
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .monospacedDigit()
                    Text(voteBreakdown)
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
            }
            
            // Tags
            if !item.tags.isEmpty {
                LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 4), spacing: 4) {
                    ForEach(item.tags, id: \.self) { tag in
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
                        .background(Color.secondary.opacity(0.1))
                        .clipShape(Capsule())
                    }
                }
            }
            
            // Voting buttons
            HStack(spacing: 12) {
                ForEach(VoteValue.allCases.reversed(), id: \.rawValue) { voteValue in
                    Button {
                        onVote(voteValue)
                        
                        // Light haptic feedback
                        let impact = UIImpactFeedbackGenerator(style: .light)
                        impact.impactOccurred()
                    } label: {
                        HStack {
                            Image(systemName: voteValue.sfSymbol)
                            Text(voteValue.displayName)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 8)
                        .background(
                            currentVote == voteValue ?
                            buttonBackgroundColor(for: voteValue) :
                            Color.gray.opacity(0.1)
                        )
                        .foregroundStyle(
                            currentVote == voteValue ?
                            buttonForegroundColor(for: voteValue) :
                            Color.primary
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                        .overlay(
                            RoundedRectangle(cornerRadius: 8)
                                .stroke(
                                    currentVote == voteValue ?
                                    buttonBorderColor(for: voteValue) :
                                    Color.clear,
                                    lineWidth: 2
                                )
                        )
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("\(voteValue.displayName) for \(item.name)")
                    .accessibilityAddTraits(currentVote == voteValue ? .isSelected : [])
                }
            }
        }
        .padding(.vertical, 4)
    }
    
    private func buttonBackgroundColor(for vote: VoteValue) -> Color {
        switch vote {
        case .love: return .red.opacity(0.2)
        case .fine: return .green.opacity(0.2)
        case .no: return .gray.opacity(0.2)
        }
    }
    
    private func buttonForegroundColor(for vote: VoteValue) -> Color {
        switch vote {
        case .love: return .red
        case .fine: return .green
        case .no: return .gray
        }
    }
    
    private func buttonBorderColor(for vote: VoteValue) -> Color {
        switch vote {
        case .love: return .red
        case .fine: return .green
        case .no: return .gray
        }
    }
}

// MARK: - Preview
#Preview {
    VoteView(container: AppContainer())
}
