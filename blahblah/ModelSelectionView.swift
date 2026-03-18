// blahblah/ModelSelectionView.swift
import SwiftUI
import SwiftData

struct ModelSelectionView: View {
    @Query private var settingsList: [AppSettings]
    @Environment(\.modelContext) private var modelContext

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

    private var settings: AppSettings {
        if let existing = settingsList.first { return existing }
        let s = AppSettings()
        modelContext.insert(s)
        return s
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("Whisper Model")
                .font(.title3.bold())
                .padding(.bottom, 8)

            Text("Smaller models are faster but less accurate. The model is downloaded on first use and cached locally.")
                .foregroundStyle(.secondary)
                .font(.caption)
                .padding(.bottom, 12)

            ScrollView {
                VStack(spacing: 0) {
                    Divider()
                    Group {
                        row(name: Self.curatedModels[0].name, desc: Self.curatedModels[0].desc)
                        row(name: Self.curatedModels[1].name, desc: Self.curatedModels[1].desc)
                        row(name: Self.curatedModels[2].name, desc: Self.curatedModels[2].desc)
                        row(name: Self.curatedModels[3].name, desc: Self.curatedModels[3].desc)
                        row(name: Self.curatedModels[4].name, desc: Self.curatedModels[4].desc)
                        row(name: Self.curatedModels[5].name, desc: Self.curatedModels[5].desc)
                        row(name: Self.curatedModels[6].name, desc: Self.curatedModels[6].desc)
                        row(name: Self.curatedModels[7].name, desc: Self.curatedModels[7].desc)
                        row(name: Self.curatedModels[8].name, desc: Self.curatedModels[8].desc)
                        row(name: Self.curatedModels[9].name, desc: Self.curatedModels[9].desc)
                    }
                }
            }
            .background(Color(NSColor.controlBackgroundColor))
            .overlay(RoundedRectangle(cornerRadius: 4).stroke(Color.secondary.opacity(0.3)))
        }
        .padding()
        .frame(minWidth: 380, minHeight: 320)
    }

    @ViewBuilder
    private func row(name: String, desc: String) -> some View {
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
