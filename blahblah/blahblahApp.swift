// blahblah/blahblahApp.swift
import SwiftUI
import SwiftData
import ApplicationServices

@main
struct blahblahApp: App {
    @State private var transcriptionManager = TranscriptionManager()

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
            MenuBarView()
        }
        .menuBarExtraStyle(.window)
        .modelContainer(sharedModelContainer)
        .environment(transcriptionManager)

        Settings {
            SettingsView()
        }
        .modelContainer(sharedModelContainer)
        .environment(transcriptionManager)
    }
}
