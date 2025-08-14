//
//  AppConfiguration.swift
//  munchi
//
//  Configuration for switching between local and Supabase modes
//

import Foundation

enum AppMode {
    case local      // In-memory services for testing
    case supabase   // Supabase services with real-time
}

struct AppConfiguration {
    // Change this to switch between modes
    static let currentMode: AppMode = .supabase
    
    // Debug settings
    static let enableRealTimeLogging = true
    static let enableVoteAnimations = true
    
    // Performance settings
    static let maxItemsPerSession = 100
    static let maxParticipantsPerSession = 50
    
    // UI settings
    static let autoRefreshInterval: TimeInterval = 30 // seconds
    static let hapticFeedbackEnabled = true
}
