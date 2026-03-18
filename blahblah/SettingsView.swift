// blahblah/SettingsView.swift
import SwiftUI
import KeyboardShortcuts

struct SettingsView: View {
    var body: some View {
        TabView {
            generalTab
                .tabItem { Label("General", systemImage: "gear") }

            ModelSelectionView()
                .tabItem { Label("Model", systemImage: "cpu") }

            ReplacementDictionaryView()
                .tabItem { Label("Replacements", systemImage: "text.badge.plus") }
        }
        .frame(minWidth: 460, minHeight: 400)
    }

    private var generalTab: some View {
        Form {
            Section("Hotkey") {
                LabeledContent("Toggle Recording:") {
                    KeyboardShortcuts.Recorder("", name: .toggleRecording)
                }
            }
            Section("About") {
                LabeledContent("Version") {
                    Text(Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "—")
                }
            }
        }
        .formStyle(.grouped)
        .padding()
    }
}
