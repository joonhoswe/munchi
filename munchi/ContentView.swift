//
//  ContentView.swift
//  munchi
//
//  Created by Jonathan Oh on 8/13/25.
//

import SwiftUI

struct ContentView: View {
    @EnvironmentObject private var container: AppContainer
    @State private var showingCreateSession = false
    
    var body: some View {
        Group {
            if container.isInSession {
                sessionActiveView
            } else {
                welcomeView
            }
        }
    }
    
    private var welcomeView: some View {
        NavigationStack {
            VStack(spacing: 32) {
                // App branding
                VStack(spacing: 16) {
                    Image(systemName: "fork.knife.circle.fill")
                        .font(.system(size: 80))
                        .foregroundStyle(.orange)
                    
                    Text("Munchi")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                    
                    Text("Anonymous group menu picker")
                        .font(.headline)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                }
                
                // Action buttons
                VStack(spacing: 16) {
                    Button {
                        showingCreateSession = true
                    } label: {
                        Label("Create Session", systemImage: "plus.circle.fill")
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.accentColor)
                            .foregroundStyle(.white)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                    
                    NavigationLink {
                        NominateView(container: container)
                    } label: {
                        Label("Join Session", systemImage: "person.2.fill")
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.secondary.opacity(0.1))
                            .foregroundStyle(.primary)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                }
                .padding(.horizontal)
                
                Spacer()
                
                // Instructions
                VStack(alignment: .leading, spacing: 8) {
                    Text("How it works:")
                        .font(.headline)
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Text("1. Create a session for your restaurant")
                        Text("2. Share the join code with your group")
                        Text("3. Everyone adds menu items they're considering")
                        Text("4. Vote anonymously: Love, Fine, or No")
                        Text("5. See the optimal selection within budget")
                    }
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding()
                .background(Color.secondary.opacity(0.05))
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .padding(.horizontal)
            }
            .navigationTitle("Welcome")
            .navigationBarHidden(true)
        }
        .sheet(isPresented: $showingCreateSession) {
            CreateSessionView(container: container)
        }
    }
    
    private var sessionActiveView: some View {
        ZStack(alignment: .topTrailing) {
            TabView {
                NominateView(container: container)
                    .tabItem {
                        Label("Nominate", systemImage: "plus.circle")
                    }
                
                VoteView(container: container)
                    .tabItem {
                        Label("Vote", systemImage: "hand.thumbsup")
                    }
                
                ResultsView(container: container)
                    .tabItem {
                        Label("Results", systemImage: "chart.bar")
                    }
            }
            
            // Real-time status indicator
            if AppConfiguration.currentMode == .supabase {
                realTimeStatusIndicator
                    .padding()
            }
        }
    }
    
    private var realTimeStatusIndicator: some View {
        HStack(spacing: 4) {
            Circle()
                .fill(.green)
                .frame(width: 8, height: 8)
            
            Text("Live")
                .font(.caption2)
                .fontWeight(.medium)
                .foregroundStyle(.secondary)
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(.ultraThinMaterial, in: Capsule())
    }
}

#Preview {
    ContentView()
        .environmentObject(AppContainer())
}
