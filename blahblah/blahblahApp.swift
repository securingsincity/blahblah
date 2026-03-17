// blahblah/blahblahApp.swift
import SwiftUI
import SwiftData
import ApplicationServices

@main
struct blahblahApp: App {
    var sharedModelContainer: ModelContainer = {
        let schema = Schema([ReplacementEntry.self, AppSettings.self])
        let config = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)
        do {
            return try ModelContainer(for: schema, configurations: [config])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()

    init() {
        // Prompt user to grant Accessibility access (required for CGEvent paste)
        let options = [kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: true]
        AXIsProcessTrustedWithOptions(options as CFDictionary)
    }

    var body: some Scene {
        MenuBarExtra("Transcribe", systemImage: "waveform.and.mic") {
            Text("placeholder")
        }
        .menuBarExtraStyle(.window)
        .modelContainer(sharedModelContainer)

        Settings {
            SettingsView()
        }
        .modelContainer(sharedModelContainer)
    }
}
