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
            Form {
                Section {
                    TextField("Restaurant Name", text: $viewModel.restaurant)
                        .textContentType(.organizationName)
                    
                    HStack {
                        Text("Budget")
                        Spacer()
                        Text("$")
                        TextField("0.00", text: $viewModel.budgetText)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                            .monospacedDigit()
                    }
                } header: {
                    Text("Session Details")
                }
                
                Section {
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 2), spacing: 12) {
                        ForEach(DietaryTag.allCases, id: \.rawValue) { tag in
                            Button {
                                viewModel.toggleDietaryTag(tag.rawValue)
                            } label: {
                                HStack {
                                    Image(systemName: tag.sfSymbol)
                                    Text(tag.rawValue)
                                    Spacer()
                                    if viewModel.selectedDietaryTags.contains(tag.rawValue) {
                                        Image(systemName: "checkmark")
                                            .foregroundStyle(.green)
                                    }
                                }
                                .padding(.vertical, 8)
                                .padding(.horizontal, 12)
                                .background(
                                    RoundedRectangle(cornerRadius: 8)
                                        .fill(viewModel.selectedDietaryTags.contains(tag.rawValue) ? 
                                             Color.green.opacity(0.1) : Color.clear)
                                        .stroke(viewModel.selectedDietaryTags.contains(tag.rawValue) ? 
                                               Color.green : Color.gray.opacity(0.3))
                                )
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel("\(tag.rawValue) dietary tag")
                            .accessibilityAddTraits(viewModel.selectedDietaryTags.contains(tag.rawValue) ? .isSelected : [])
                        }
                    }
                } header: {
                    Text("Dietary Considerations (Optional)")
                } footer: {
                    Text("Select any dietary preferences to help with menu selection.")
                }
                
                if let errorMessage = viewModel.errorMessage {
                    Section {
                        Text(errorMessage)
                            .foregroundStyle(.red)
                    }
                }
            }
            .navigationTitle("Create Session")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .confirmationAction) {
                    Button("Create") {
                        Task {
                            await viewModel.createSession()
                        }
                    }
                    .disabled(!viewModel.isValid || viewModel.isLoading)
                }
            }
            .disabled(viewModel.isLoading)
        }
    }
}

// MARK: - Preview
#Preview {
    CreateSessionView(container: AppContainer())
}
