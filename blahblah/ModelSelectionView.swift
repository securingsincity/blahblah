// blahblah/ModelSelectionView.swift
import SwiftUI
import SwiftData

struct ModelSelectionView: View {
    @Query private var settingsList: [AppSettings]
    @Environment(\.modelContext) private var modelContext

    @State private var settingsObject: AppSettings?

    private static let curatedModels: [(name: String, desc: String)] = [
        ("openai_whisper-tiny",      "~39 MB · fastest"),
        ("openai_whisper-tiny.en",   "~39 MB · fastest, English only"),
        ("openai_whisper-base",      "~74 MB · fast"),
        ("openai_whisper-base.en",   "~74 MB · fast, English only"),
        ("openai_whisper-small",     "~244 MB · balanced"),
        ("openai_whisper-small.en",  "~244 MB · balanced, English only"),
        ("openai_whisper-medium",    "~769 MB · accurate"),
        ("openai_whisper-medium.en", "~769 MB · accurate, English only"),
        ("openai_whisper-large-v2",  "~1.5 GB · most accurate"),
        ("openai_whisper-large-v3",  "~1.5 GB · most accurate"),
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("Whisper Model")
                .font(.title3.bold())
                .padding(.bottom, 8)

            Text("Smaller models are faster but less accurate. The model is downloaded on first use and cached locally.")
                .foregroundStyle(.secondary)
                .font(.caption)
                .padding(.bottom, 12)

            if let settingsObject {
                ScrollView {
                    VStack(spacing: 0) {
                        Divider()
                        ModelRowList(
                            models: Self.curatedModels,
                            settings: settingsObject
                        )
                    }
                }
                .background(Color(NSColor.controlBackgroundColor))
                .overlay(RoundedRectangle(cornerRadius: 4).stroke(Color.secondary.opacity(0.3)))
            }
        }
        .padding()
        .frame(minWidth: 380, minHeight: 320)
        .onAppear {
            if let existing = settingsList.first {
                settingsObject = existing
            } else {
                let s = AppSettings()
                modelContext.insert(s)
                settingsObject = s
            }
        }
        .onChange(of: settingsList) { _, list in
            if settingsObject == nil, let first = list.first {
                settingsObject = first
            }
        }
    }
}

/// Renders a `ModelRow` for every entry in `models` without using `ForEach`
/// (which conflicts with the project's global `MainActor` isolation) or a
/// `for…in` loop (unsupported inside a `@ViewBuilder` closure in this toolchain).
/// Instead, it iterates via index inside a plain `VStack`, which the compiler
/// handles without type-inference issues.
private struct ModelRowList: View {
    let models: [(name: String, desc: String)]
    let settings: AppSettings

    var body: some View {
        VStack(spacing: 0) {
            modelRowViews()
        }
    }

    private func modelRowViews() -> some View {
        var views: [AnyView] = []
        for model in models {
            views.append(AnyView(ModelRow(name: model.name, desc: model.desc, settings: settings)))
        }
        return VStack(spacing: 0) {
            ForEach(views.indices, id: \.self) { i in
                views[i]
            }
        }
    }
}

private struct ModelRow: View {
    let name: String
    let desc: String
    let settings: AppSettings

    var body: some View {
        HStack {
            VStack(alignment: .leading) {
                Text(displayName(for: name))
                    .font(.body)
                Text(desc)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            if settings.selectedModel == name {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundStyle(Color.accentColor)
            }
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 6)
        .contentShape(Rectangle())
        .onTapGesture { settings.selectedModel = name }
        Divider()
    }

    private func displayName(for model: String) -> String {
        model
            .replacingOccurrences(of: "openai_whisper-", with: "")
            .capitalized
    }
}
