// blahblah/ReplacementProcessor.swift
import Foundation

enum ReplacementProcessor {
    /// Apply ordered replacements to `text`. Longer keys are matched first within
    /// the provided array to avoid partial matches, then the caller's order is
    /// respected for equal-length keys.
    static func apply(to text: String, replacements: [(String, String)]) -> String {
        // Sort by key length descending so longer phrases match before substrings
        let sorted = replacements.sorted { $0.0.count > $1.0.count }
        var result = text
        for (from, to) in sorted {
            result = result.replacingOccurrences(of: from, with: to, options: [.caseInsensitive])
        }
        return result
    }

    /// Convenience overload that accepts SwiftData model objects, ordered by createdAt.
    static func apply(to text: String, entries: [ReplacementEntry]) -> String {
        apply(to: text, replacements: entries.map { ($0.from, $0.to) })
    }
}
