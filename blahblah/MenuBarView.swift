// blahblah/MenuBarView.swift
import SwiftUI
import SwiftData

struct MenuBarView: View {
    @Query(sort: \ReplacementEntry.createdAt) private var replacementEntries: [ReplacementEntry]
    @Query private var settingsList: [AppSettings]
    @Environment(\.modelContext) private var modelContext
    @Environment(\.openSettings) private var openSettings

    @State private var transcriptionManager = TranscriptionManager()
    @State private var hotkeyManager = HotkeyManager()

    private var settings: AppSettings {
        if let existing = settingsList.first { return existing }
        let s = AppSettings()
        modelContext.insert(s)
        return s
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: statusIcon)
                    .foregroundStyle(statusColor)
                Text(statusLabel)
                    .font(.headline)
                Spacer()
            }

            Divider()

            Button(action: { transcriptionManager.toggle() }) {
                Label(
                    transcriptionManager.state == .recording ? "Stop Recording" : "Start Recording",
                    systemImage: transcriptionManager.state == .recording ? "stop.circle.fill" : "mic.fill"
                )
            }
            .keyboardShortcut("r", modifiers: [.command])
            .disabled(transcriptionManager.state == .transcribing)

            if !transcriptionManager.lastTranscript.isEmpty {
                Divider()
                Text("Last transcript:")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Text(transcriptionManager.lastTranscript)
                    .font(.body)
                    .textSelection(.enabled)
                    .lineLimit(4)
            }

            if case .error(let msg) = transcriptionManager.state {
                Divider()
                Text(msg)
                    .foregroundStyle(.red)
                    .font(.caption)
            }

            Divider()

            Button("Settings…") { openSettings() }
            Button("Quit") { NSApplication.shared.terminate(nil) }
        }
        .padding()
        .frame(width: 280)
        .onAppear {
            // Sync entries into manager so the hotkey closure always has fresh data
            transcriptionManager.currentReplacementEntries = replacementEntries
            hotkeyManager.onToggle = { [weak transcriptionManager] in
                transcriptionManager?.toggle()
            }
            Task { await transcriptionManager.loadModel(settings.selectedModel) }
        }
        .onChange(of: replacementEntries) { _, entries in
            transcriptionManager.currentReplacementEntries = entries
        }
        .onChange(of: settings.selectedModel) { _, newModel in
            Task { await transcriptionManager.loadModel(newModel) }
        }
    }

    private var statusIcon: String {
        switch transcriptionManager.state {
        case .idle: return "waveform"
        case .recording: return "mic.fill"
        case .transcribing: return "ellipsis.circle"
        case .error: return "exclamationmark.triangle"
        }
    }

    private var statusColor: Color {
        switch transcriptionManager.state {
        case .idle: return .secondary
        case .recording: return .red
        case .transcribing: return .orange
        case .error: return .red
        }
    }

    private var statusLabel: String {
        switch transcriptionManager.state {
        case .idle: return "Ready"
        case .recording: return "Recording…"
        case .transcribing: return "Transcribing…"
        case .error: return "Error"
        }
    }
}
