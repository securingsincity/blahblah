// blahblahTests/ReplacementProcessorTests.swift
import Testing
@testable import blahblah

@Suite struct ReplacementProcessorTests {

    @Test func noReplacementsReturnsOriginal() {
        let result = ReplacementProcessor.apply(to: "hello world", replacements: [])
        #expect(result == "hello world")
    }

    @Test func simpleWordReplacement() {
        let result = ReplacementProcessor.apply(
            to: "i use xcode",
            replacements: [("xcode", "Xcode")]
        )
        #expect(result == "i use Xcode")
    }

    @Test func caseInsensitiveReplacement() {
        let result = ReplacementProcessor.apply(
            to: "Hello HELLO hello",
            replacements: [("hello", "hi")]
        )
        #expect(result == "hi hi hi")
    }

    @Test func multipleReplacementsAppliedInOrder() {
        // Longer keys are matched first: "swift" (5 chars) is replaced before "cool" (4 chars)
        let result = ReplacementProcessor.apply(
            to: "swift is cool",
            replacements: [("swift", "Swift"), ("cool", "great")]
        )
        #expect(result == "Swift is great")
    }

    @Test func equalLengthKeysAreBothApplied() {
        // Both "cat" and "dog" are 3 chars — both should be replaced
        let result = ReplacementProcessor.apply(
            to: "the cat chased the dog",
            replacements: [("cat", "feline"), ("dog", "canine")]
        )
        #expect(result == "the feline chased the canine")
    }

    @Test func replacementWithSpaces() {
        let result = ReplacementProcessor.apply(
            to: "open ai is great",
            replacements: [("open ai", "OpenAI")]
        )
        #expect(result == "OpenAI is great")
    }

    @Test func longerKeyMatchedBeforeShorterOverlap() {
        // "new york city" should match before "new york"
        let result = ReplacementProcessor.apply(
            to: "i live in new york city",
            replacements: [("new york city", "NYC"), ("new york", "NY")]
        )
        #expect(result == "i live in NYC")
    }

    @Test func replacementsAppliedToRawText() {
        let processed = ReplacementProcessor.apply(
            to: "i love xcode",
            replacements: [("xcode", "Xcode")]
        )
        #expect(processed == "i love Xcode")
    }
}
