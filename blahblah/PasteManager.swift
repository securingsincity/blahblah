// blahblah/PasteManager.swift
import AppKit
import CoreGraphics

enum PasteManager {
    /// Writes `text` to the general pasteboard then simulates Cmd+V in the
    /// frontmost application. Requires Accessibility permission and no App Sandbox.
    static func paste(text: String) {
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(text, forType: .string)

        let source = CGEventSource(stateID: .hidSystemState)
        // Virtual key 0x09 = V on US layout
        let keyDown = CGEvent(keyboardEventSource: source, virtualKey: 0x09, keyDown: true)
        keyDown?.flags = .maskCommand
        let keyUp = CGEvent(keyboardEventSource: source, virtualKey: 0x09, keyDown: false)
        keyUp?.flags = .maskCommand

        keyDown?.post(tap: .cgAnnotatedSessionEventTap)
        keyUp?.post(tap: .cgAnnotatedSessionEventTap)
    }
}
