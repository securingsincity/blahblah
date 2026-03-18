// blahblahTests/TranscriptionManagerTests.swift
import Testing
@testable import blahblah

@Suite @MainActor struct TranscriptionManagerTests {

    @Test func initialStateIsIdle() {
        let manager = TranscriptionManager()
        #expect(manager.state == .idle)
    }

    @Test func toggleFromRecordingTransitionsToTranscribing() {
        let manager = TranscriptionManager()
        #expect(manager.state == .idle)
        // Force into recording state, then toggle to exercise the stopRecording path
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
