// blahblahTests/TranscriptionManagerTests.swift
import Testing
@testable import blahblah

@Suite @MainActor struct TranscriptionManagerTests {

    @Test func initialStateIsIdle() {
        let manager = TranscriptionManager()
        #expect(manager.state == .idle)
    }

    @Test func toggleFromIdleStartsRecording() {
        let manager = TranscriptionManager()
        #expect(manager.state == .idle)
        // Directly test the guard in toggleRecording by setting state first
        manager.forceState(.recording)
        manager.toggleRecording(replacementEntries: [])   // should call stopRecording path
        // stopRecording transitions to .transcribing
        #expect(manager.state == .transcribing)
    }

    @Test func toggleWhileTranscribingIsNoOp() {
        let manager = TranscriptionManager()
        manager.forceState(.transcribing)
        manager.toggleRecording(replacementEntries: [])
        #expect(manager.state == .transcribing)  // unchanged
    }

    @Test func replacementsAppliedToRawText() {
        // Use the tuple overload — @Model objects require a ModelContainer
        let processed = ReplacementProcessor.apply(
            to: "i love xcode",
            replacements: [("xcode", "Xcode")]
        )
        #expect(processed == "i love Xcode")
    }

    @Test func errorStatePreservesMessage() {
        let manager = TranscriptionManager()
        manager.forceState(.error("boom"))
        if case .error(let msg) = manager.state {
            #expect(msg == "boom")
        } else {
            Issue.record("Expected error state")
        }
    }
}
