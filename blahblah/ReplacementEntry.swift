// blahblah/ReplacementEntry.swift
import Foundation
import SwiftData

@Model
final class ReplacementEntry {
    var from: String
    var to: String
    var createdAt: Date

    init(from: String, to: String) {
        self.from = from
        self.to = to
        self.createdAt = Date()
    }
}
