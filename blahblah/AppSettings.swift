// blahblah/AppSettings.swift
import Foundation
import SwiftData

@Model
final class AppSettings {
    var selectedModel: String

    init(selectedModel: String = "openai_whisper-base") {
        self.selectedModel = selectedModel
    }
}
