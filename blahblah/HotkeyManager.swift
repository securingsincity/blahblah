// blahblah/HotkeyManager.swift
import AppKit
import KeyboardShortcuts
import Observation

extension KeyboardShortcuts.Name {
    // Default: Option+Space. User can change this in Settings → General.
    // Verify the KeyboardShortcuts 2.x API if this fails to compile:
    // `KeyboardShortcuts.Shortcut` init signature: init(_ key: Key, modifiers: NSEvent.ModifierFlags)
    static let toggleRecording = Self(
        "toggleRecording",
        default: KeyboardShortcuts.Shortcut(.space, modifiers: [.option])
    )
}

@Observable
@MainActor
final class HotkeyManager {
    /// Set this to the action that should fire when the hotkey is pressed.
    var onToggle: (@MainActor () -> Void)?

    init() {
        KeyboardShortcuts.onKeyUp(for: .toggleRecording) { [weak self] in
            // KeyboardShortcuts may call back on a non-main thread
            Task { @MainActor [weak self] in
                self?.onToggle?()
            }
        }
    }
}
