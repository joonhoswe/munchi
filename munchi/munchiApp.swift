//
//  munchiApp.swift
//  munchi
//
//  Created by Jonathan Oh on 8/13/25.
//

import SwiftUI

@main
struct MunchiApp: App {
    @StateObject private var container = AppContainer()
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(container)
        }
    }
}
