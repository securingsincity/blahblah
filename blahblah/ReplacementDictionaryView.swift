// blahblah/ReplacementDictionaryView.swift
import SwiftUI
import SwiftData

struct ReplacementDictionaryView: View {
    @Query(sort: \ReplacementEntry.createdAt) private var entries: [ReplacementEntry]
    @Environment(\.modelContext) private var modelContext

    @State private var newFrom = ""
    @State private var newTo = ""
    @FocusState private var focusedField: Field?

    enum Field { case from, to }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("Replacement Dictionary")
                .font(.title3.bold())
                .padding(.bottom, 4)

            Text("After transcription, substitutions are applied longest-match-first.")
                .foregroundStyle(.secondary)
                .font(.caption)
                .padding(.bottom, 12)

            HStack {
                TextField("Replace…", text: $newFrom)
                    .textFieldStyle(.roundedBorder)
                    .focused($focusedField, equals: .from)
                Image(systemName: "arrow.right")
                    .foregroundStyle(.secondary)
                TextField("With…", text: $newTo)
                    .textFieldStyle(.roundedBorder)
                    .focused($focusedField, equals: .to)
                Button("Add", action: addEntry)
                    .disabled(newFrom.trimmingCharacters(in: .whitespaces).isEmpty ||
                              newTo.trimmingCharacters(in: .whitespaces).isEmpty)
            }
            .padding(.bottom, 8)

            if entries.isEmpty {
                Text("No replacements yet.")
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding(.vertical, 24)
            } else {
                List {
                    ForEach(entries) { entry in
                        HStack {
                            Text(entry.from)
                                .frame(maxWidth: .infinity, alignment: .leading)
                            Image(systemName: "arrow.right")
                                .foregroundStyle(.secondary)
                            Text(entry.to)
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }
                    }
                    .onDelete(perform: deleteEntries)
                }
                .listStyle(.bordered)
            }
        }
        .padding()
        .frame(minWidth: 420, minHeight: 320)
    }

    private func addEntry() {
        let from = newFrom.trimmingCharacters(in: .whitespaces)
        let to = newTo.trimmingCharacters(in: .whitespaces)
        guard !from.isEmpty, !to.isEmpty else { return }
        modelContext.insert(ReplacementEntry(from: from, to: to))
        newFrom = ""
        newTo = ""
        focusedField = .from
    }

    private func deleteEntries(at offsets: IndexSet) {
        for index in offsets {
            modelContext.delete(entries[index])
        }
    }
}
