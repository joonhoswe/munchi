//
//  CreateSessionView.swift
//  munchi
//
//  View for creating a new session
//

import SwiftUI

struct CreateSessionView: View {
    @StateObject private var viewModel: CreateSessionViewModel
    @Environment(\.dismiss) private var dismiss
    
    init(container: AppContainer) {
        self._viewModel = StateObject(wrappedValue: CreateSessionViewModel(container: container))
    }
    
    var body: some View {
        NavigationView {
            VStack(spacing: 16) {
                heroSection
                sessionDetailsSection
                dietaryPreferencesSection
                errorSection
                Spacer()
                createButtonSection
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 12)
            .background(Color(UIColor.systemGroupedBackground))
            .navigationTitle("New Session")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
            .disabled(viewModel.isLoading)
        }
    }
    
    // MARK: - View Components
    
    private var heroSection: some View {
        VStack(spacing: 8) {
            Image(systemName: "fork.knife.circle.fill")
                .font(.system(size: 36))
                .foregroundStyle(.blue.gradient)
            
            Text("Create Your Session")
                .font(.title3)
                .fontWeight(.bold)
            
            Text("Set up a new group dining session")
                .font(.caption)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding(.top, 8)
    }
    
    private var sessionDetailsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Session Details")
                .font(.headline)
                .fontWeight(.semibold)
            
            VStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Restaurant Name")
                        .font(.caption)
                        .fontWeight(.medium)
                        .foregroundStyle(.secondary)
                    
                    TextField("Enter restaurant name", text: $viewModel.restaurant)
                        .textContentType(.organizationName)
                        .textFieldStyle(.roundedBorder)
                        .font(.subheadline)
                }
                
                VStack(alignment: .leading, spacing: 4) {
                    Text("Budget per Group")
                        .font(.caption)
                        .fontWeight(.medium)
                        .foregroundStyle(.secondary)
                    
                    HStack {
                        Text("$")
                            .font(.subheadline)
                            .fontWeight(.medium)
                            .foregroundStyle(.secondary)
                        
                        TextField("0.00", text: $viewModel.budgetText)
                            .keyboardType(.decimalPad)
                            .textFieldStyle(.roundedBorder)
                            .font(.subheadline)
                            .fontWeight(.medium)
                            .monospacedDigit()
                    }
                }
            }
        }
        .padding(16)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 12))
    }
    
    private var dietaryPreferencesSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text("Dietary Preferences")
                    .font(.headline)
                    .fontWeight(.semibold)
                
                Text("Optional - select any considerations")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            
            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 2), spacing: 8) {
                ForEach(DietaryTag.allCases, id: \.rawValue) { tag in
                    dietaryTagButton(for: tag)
                }
            }
        }
        .padding(16)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 12))
    }
    
    private func dietaryTagButton(for tag: DietaryTag) -> some View {
        Button {
            viewModel.toggleDietaryTag(tag.rawValue)
        } label: {
            HStack(spacing: 8) {
                Image(systemName: tag.sfSymbol)
                    .font(.footnote)
                    .foregroundStyle(viewModel.selectedDietaryTags.contains(tag.rawValue) ? 
                                   .green : .secondary)
                    .frame(width: 14)
                
                Text(tag.rawValue)
                    .font(.footnote)
                    .fontWeight(.medium)
                    .foregroundStyle(viewModel.selectedDietaryTags.contains(tag.rawValue) ? 
                                   .green : .primary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.85)
                
                Spacer()
                
                Image(systemName: viewModel.selectedDietaryTags.contains(tag.rawValue) ? 
                      "checkmark.circle.fill" : "circle")
                    .font(.footnote)
                    .foregroundStyle(viewModel.selectedDietaryTags.contains(tag.rawValue) ? 
                                   .green : .secondary)
                    .frame(width: 14)
            }
            .frame(maxWidth: .infinity, minHeight: 36, alignment: .leading) // Fixed height for consistency
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background {
                RoundedRectangle(cornerRadius: 6)
                    .fill(viewModel.selectedDietaryTags.contains(tag.rawValue) ? 
                         Color.green.opacity(0.1) : Color(.systemGray6))
                    .stroke(viewModel.selectedDietaryTags.contains(tag.rawValue) ? 
                           Color.green : Color.clear, lineWidth: 1.5)
            }
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(tag.rawValue) dietary tag")
        .accessibilityAddTraits(viewModel.selectedDietaryTags.contains(tag.rawValue) ? .isSelected : [])
    }
    
    @ViewBuilder
    private var errorSection: some View {
        if let errorMessage = viewModel.errorMessage {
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
    
    private var createButtonSection: some View {
        Button {
            Task {
                await viewModel.createSession()
            }
        } label: {
            HStack {
                if viewModel.isLoading {
                    ProgressView()
                        .scaleEffect(0.9)
                    Text("Creating...")
                } else {
                    Image(systemName: "plus.circle.fill")
                    Text("Create Session")
                }
            }
            .font(.headline)
            .fontWeight(.semibold)
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(.blue.gradient, in: RoundedRectangle(cornerRadius: 12))
        }
        .disabled(!viewModel.isValid || viewModel.isLoading)
        .buttonStyle(.plain)
    }
}

// MARK: - Preview
#Preview {
    CreateSessionView(container: AppContainer())
}
