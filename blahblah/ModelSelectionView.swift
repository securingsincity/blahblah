// blahblah/ModelSelectionView.swift
import SwiftUI
import SwiftData

struct ModelSelectionView: View {
    @Query private var settingsList: [AppSettings]
    @Environment(\.modelContext) private var modelContext

    private let curatedModelNames: [String] = [
        "openai_whisper-tiny",
        "openai_whisper-tiny.en",
        "openai_whisper-base",
        "openai_whisper-base.en",
        "openai_whisper-small",
        "openai_whisper-small.en",
        "openai_whisper-medium",
        "openai_whisper-medium.en",
        "openai_whisper-large-v2",
        "openai_whisper-large-v3",
    ]

    private let modelDescriptions: [String: String] = [
        "openai_whisper-tiny":      "~39 MB · fastest",
        "openai_whisper-tiny.en":   "~39 MB · fastest, English only",
        "openai_whisper-base":      "~74 MB · fast",
        "openai_whisper-base.en":   "~74 MB · fast, English only",
        "openai_whisper-small":     "~244 MB · balanced",
        "openai_whisper-small.en":  "~244 MB · balanced, English only",
        "openai_whisper-medium":    "~769 MB · accurate",
        "openai_whisper-medium.en": "~769 MB · accurate, English only",
        "openai_whisper-large-v2":  "~1.5 GB · most accurate",
        "openai_whisper-large-v3":  "~1.5 GB · most accurate",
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

            List {
                ForEach(curatedModelNames, id: \.self) { modelName in
                    ModelRowView(
                        modelName: modelName,
                        description: modelDescriptions[modelName] ?? "",
                        isSelected: settings.selectedModel == modelName,
                        onSelect: { selectModel(modelName) }
                    )
                }
            }
            .listStyle(.bordered)
        }
        .padding()
        .frame(minWidth: 380, minHeight: 320)
    }

    private func selectModel(_ modelName: String) {
        settings.selectedModel = modelName
    }

    private func displayName(for model: String) -> String {
        model
            .replacingOccurrences(of: "openai_whisper-", with: "")
            .capitalized
    }
}

private struct ModelRowView: View {
    let modelName: String
    let description: String
    let isSelected: Bool
    let onSelect: () -> Void

    var body: some View {
        HStack {
            VStack(alignment: .leading) {
                Text(displayName(for: modelName))
                    .font(.body)
                Text(description)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            if isSelected {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundStyle(Color.accentColor)
            }
        }
        .contentShape(Rectangle())
        .onTapGesture { onSelect() }
    }

    private func displayName(for model: String) -> String {
        model
            .replacingOccurrences(of: "openai_whisper-", with: "")
            .capitalized
    }
}
