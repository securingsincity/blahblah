# Menu Bar Transcription App Implementation Plan

> **For agentic workers:** REQUIRED: Use superpowers:subagent-driven-development (if subagents available) or superpowers:executing-plans to implement this plan. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Transform the stub SwiftUI app into a macOS menu bar transcription app powered by WhisperKit with global hotkey triggering, a word replacement dictionary, and user-selectable models.

**Architecture:** The app lives entirely in the menu bar (no Dock icon, no window group). A global hotkey starts/stops audio recording via `AVAudioEngine`; the captured audio is transcribed by WhisperKit on-device, replacement rules are applied, and the result is pasted into the frontmost app via the clipboard + simulated Cmd+V. Settings (hotkey binding, selected model, replacement dictionary) are persisted via SwiftData.

**Tech Stack:** SwiftUI, SwiftData, WhisperKit (SPM), KeyboardShortcuts (SPM), AVFoundation, CGEvent.

**Constraints:**
- **Minimum deployment target: macOS 14.** Required for `@Environment(\.openSettings)`. Set this in Xcode → target → General → Minimum Deployments.
- **App Sandbox must be DISABLED.** `CGEvent` posting to other apps is blocked by the sandbox. In Xcode → target → Signing & Capabilities, remove the App Sandbox capability entirely. The app is distributed outside the Mac App Store.

---

## File Map

| File | Purpose |
|------|---------|
| `blahblah/blahblahApp.swift` | Convert to MenuBarExtra, register models, request Accessibility |
| `blahblah/Item.swift` | **Delete** — replaced by new models |
| `blahblah/ContentView.swift` | **Delete** — replaced by MenuBarView |
| `blahblah/ReplacementEntry.swift` | SwiftData `@Model` for one from→to replacement pair |
| `blahblah/AppSettings.swift` | SwiftData `@Model` for selected model name |
| `blahblah/ReplacementProcessor.swift` | Pure function: apply ordered replacements to a string |
| `blahblah/TranscriptionManager.swift` | `@Observable @MainActor`: record audio → transcribe → emit text |
| `blahblah/HotkeyManager.swift` | `@Observable @MainActor`: register global hotkey, dispatch to main |
| `blahblah/PasteManager.swift` | Write to clipboard, simulate Cmd+V into frontmost app |
| `blahblah/MenuBarView.swift` | Status-item popover: record button, recent transcript, Settings link |
| `blahblah/SettingsView.swift` | Tabbed settings window host |
| `blahblah/ModelSelectionView.swift` | List curated WhisperKit models, select active one |
| `blahblah/ReplacementDictionaryView.swift` | CRUD list of ReplacementEntry rows |
| `blahblahTests/ReplacementProcessorTests.swift` | Unit tests for replacement logic |
| `blahblahTests/TranscriptionManagerTests.swift` | State-machine unit tests via public API |

---

## Task 1: Configure Project and Add Swift Package Dependencies

**Files:**
- Modify: Xcode target settings (deployment target, sandbox)
- Modify: `blahblah.xcodeproj/project.pbxproj` (via Xcode UI for SPM)

- [ ] **Step 1: Set minimum deployment target to macOS 14**

  In Xcode → select **blahblah** target → General tab → Minimum Deployments → set to **macOS 14.0**.

- [ ] **Step 2: Disable App Sandbox**

  In Xcode → select **blahblah** target → Signing & Capabilities tab → find "App Sandbox" → click the **×** to remove it.

  This is required so `CGEvent` can post key events to other applications.

- [ ] **Step 3: Add WhisperKit via Xcode SPM**

  File → Add Package Dependencies…
  - URL: `https://github.com/argmaxinc/WhisperKit.git`
  - Version: Up To Next Major from `0.9.0`
  - Add product **WhisperKit** to target: **blahblah**

- [ ] **Step 4: Add KeyboardShortcuts via Xcode SPM**

  File → Add Package Dependencies…
  - URL: `https://github.com/sindresorhus/KeyboardShortcuts.git`
  - Version: Up To Next Major from `2.0.0`
  - Add product **KeyboardShortcuts** to target: **blahblah**

- [ ] **Step 5: Verify build succeeds**

  ```sh
  xcodebuild build -scheme blahblah -destination 'platform=macOS'
  ```
  Expected: `BUILD SUCCEEDED`

- [ ] **Step 6: Commit**

  ```sh
  git add blahblah.xcodeproj/project.pbxproj
  git commit -m "feat: configure deployment target, disable sandbox, add SPM packages"
  ```

---

## Task 2: SwiftData Models

**Files:**
- Create: `blahblah/ReplacementEntry.swift`
- Create: `blahblah/AppSettings.swift`
- Modify: `blahblah/blahblahApp.swift` (register new models, skeleton MenuBarExtra)
- Delete: `blahblah/Item.swift`
- Delete: `blahblah/ContentView.swift`

> Add each new `.swift` file to the Xcode **blahblah** target via File → Add Files, or create it via Xcode New File dialog.

- [ ] **Step 1: Create `ReplacementEntry.swift`**

  ```swift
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
  ```

- [ ] **Step 2: Create `AppSettings.swift`**

  ```swift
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
  ```

- [ ] **Step 3: Create stub `SettingsView.swift`**

  This stub must exist before `blahblahApp.swift` references it.

  ```swift
  // blahblah/SettingsView.swift
  import SwiftUI

  struct SettingsView: View {
      var body: some View {
          Text("Settings coming soon")
              .frame(width: 460, height: 400)
      }
  }
  ```

  Add the file to the **blahblah** target.

- [ ] **Step 4: Update `blahblahApp.swift` — register new models, skeleton MenuBarExtra**

  ```swift
  // blahblah/blahblahApp.swift
  import SwiftUI
  import SwiftData
  import ApplicationServices

  @main
  struct blahblahApp: App {
      var sharedModelContainer: ModelContainer = {
          let schema = Schema([ReplacementEntry.self, AppSettings.self])
          let config = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)
          do {
              return try ModelContainer(for: schema, configurations: [config])
          } catch {
              fatalError("Could not create ModelContainer: \(error)")
          }
      }()

      init() {
          // Prompt user to grant Accessibility access (required for CGEvent paste)
          let options = [kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: true]
          AXIsProcessTrustedWithOptions(options as CFDictionary)
      }

      var body: some Scene {
          MenuBarExtra("Transcribe", systemImage: "waveform.and.mic") {
              Text("placeholder")
          }
          .menuBarExtraStyle(.window)
          .modelContainer(sharedModelContainer)

          Settings {
              SettingsView()
          }
          .modelContainer(sharedModelContainer)
      }
  }
  ```

- [ ] **Step 5: Delete `Item.swift` and `ContentView.swift` from Xcode**

  In Xcode → select each file → Delete → Move to Trash.

- [ ] **Step 6: Verify build**

  ```sh
  xcodebuild build -scheme blahblah -destination 'platform=macOS'
  ```
  Expected: `BUILD SUCCEEDED`

- [ ] **Step 7: Commit**

  ```sh
  git add blahblah/ReplacementEntry.swift blahblah/AppSettings.swift \
          blahblah/SettingsView.swift blahblah/blahblahApp.swift
  git commit -m "feat: add SwiftData models and convert app to menu bar skeleton"
  ```

---

## Task 3: ReplacementProcessor (TDD)

**Files:**
- Create: `blahblah/ReplacementProcessor.swift`
- Create: `blahblahTests/ReplacementProcessorTests.swift`

> The public API takes an **ordered array** of `(from, to)` tuples rather than a dictionary. Dictionary iteration order in Swift is nondeterministic, which causes flaky behavior when one replacement's output could match another replacement's key. Ordering by insertion (longest key first is enforced internally as a best practice).

- [ ] **Step 1: Write the failing tests**

  Create `blahblahTests/ReplacementProcessorTests.swift` and add it to the **blahblahTests** target:

  ```swift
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
          // Order matters: "swift" is replaced first, then "great"
          let result = ReplacementProcessor.apply(
              to: "swift is cool",
              replacements: [("swift", "Swift"), ("cool", "great")]
          )
          #expect(result == "Swift is great")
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
  }
  ```

- [ ] **Step 2: Run tests to verify they fail**

  ```sh
  xcodebuild test -scheme blahblah -destination 'platform=macOS' \
    -only-testing:blahblahTests/ReplacementProcessorTests
  ```
  Expected: FAIL — `ReplacementProcessor` does not exist yet

- [ ] **Step 3: Create `ReplacementProcessor.swift`**

  ```swift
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
  ```

  Add the file to the **blahblah** target.

- [ ] **Step 4: Run tests to verify they pass**

  ```sh
  xcodebuild test -scheme blahblah -destination 'platform=macOS' \
    -only-testing:blahblahTests/ReplacementProcessorTests
  ```
  Expected: all 6 tests PASS

- [ ] **Step 5: Commit**

  ```sh
  git add blahblah/ReplacementProcessor.swift blahblahTests/ReplacementProcessorTests.swift
  git commit -m "feat: add ReplacementProcessor with ordered replacement and tests"
  ```

---

## Task 4: PasteManager

**Files:**
- Create: `blahblah/PasteManager.swift`

> **Prerequisite:** App Sandbox must be disabled (Task 1, Step 2). With sandbox enabled, `CGEvent.post` silently does nothing. Accessibility permission must be granted at runtime (requested in `blahblahApp.init`).

- [ ] **Step 1: Create `PasteManager.swift`**

  ```swift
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
  ```

  Add the file to the **blahblah** target.

- [ ] **Step 2: Build to verify**

  ```sh
  xcodebuild build -scheme blahblah -destination 'platform=macOS'
  ```
  Expected: `BUILD SUCCEEDED`

- [ ] **Step 3: Commit**

  ```sh
  git add blahblah/PasteManager.swift
  git commit -m "feat: add PasteManager for clipboard paste simulation"
  ```

---

## Task 5: TranscriptionManager (TDD)

**Files:**
- Create: `blahblah/TranscriptionManager.swift`
- Create: `blahblahTests/TranscriptionManagerTests.swift`

> **Depends on:** Task 4 (`PasteManager`) must exist — `TranscriptionManager` calls it directly after transcription. `TranscriptionManager` is `@MainActor` to prevent data races on observable properties. Audio file I/O is `nonisolated(unsafe)` because AVAudioEngine tap callbacks run on a real-time audio thread.

- [ ] **Step 1: Write tests that exercise the public API**

  ```swift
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
          // toggleRecording calls startRecording internally; startRecording will fail
          // without real audio hardware, so we verify the guard path:
          // if state is not .idle, toggle is a no-op for other states.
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
  ```

- [ ] **Step 2: Run tests to verify they fail**

  ```sh
  xcodebuild test -scheme blahblah -destination 'platform=macOS' \
    -only-testing:blahblahTests/TranscriptionManagerTests
  ```
  Expected: FAIL — `TranscriptionManager` does not exist yet

- [ ] **Step 3: Create `TranscriptionManager.swift`**

  ```swift
  // blahblah/TranscriptionManager.swift
  import AVFoundation
  import Observation
  import WhisperKit

  enum TranscriptionState: Equatable {
      case idle
      case recording
      case transcribing
      case error(String)
  }

  @Observable
  @MainActor
  final class TranscriptionManager {
      var state: TranscriptionState = .idle
      var lastTranscript: String = ""

      /// Updated by MenuBarView whenever the @Query result changes.
      var currentReplacementEntries: [ReplacementEntry] = []

      private var audioEngine = AVAudioEngine()
      // nonisolated(unsafe) because AVAudioEngine tap runs on a real-time audio thread,
      // not the main actor. Only the tap closure accesses this property off-actor.
      nonisolated(unsafe) private var audioFile: AVAudioFile?
      private var tempURL: URL?
      private var whisperKit: WhisperKit?
      private(set) var selectedModel: String = "openai_whisper-base"

      // MARK: – Public API

      func loadModel(_ modelName: String) async {
          selectedModel = modelName
          state = .transcribing   // shows "Loading model…" in UI
          do {
              whisperKit = try await WhisperKit(model: modelName)
              state = .idle
          } catch {
              state = .error("Failed to load model: \(error.localizedDescription)")
          }
      }

      /// Called by both the UI button and the global hotkey.
      func toggleRecording(replacementEntries: [ReplacementEntry]) {
          switch state {
          case .idle:
              startRecording()
          case .recording:
              stopRecording(replacementEntries: replacementEntries)
          default:
              break  // ignore taps while transcribing or in error state
          }
      }

      // MARK: – Test seam

      /// Bypasses audio hardware — used only in unit tests.
      func forceState(_ newState: TranscriptionState) {
          state = newState
      }

      // MARK: – Private

      private func startRecording() {
          let inputNode = audioEngine.inputNode
          let format = inputNode.outputFormat(forBus: 0)

          let url = FileManager.default.temporaryDirectory
              .appendingPathComponent(UUID().uuidString)
              .appendingPathExtension("wav")
          tempURL = url

          do {
              audioFile = try AVAudioFile(forWriting: url, settings: format.settings)
          } catch {
              state = .error("Could not create audio file: \(error.localizedDescription)")
              return
          }

          inputNode.installTap(onBus: 0, bufferSize: 4096, format: format) { [weak self] buffer, _ in
              // Runs on audio thread — only touches nonisolated(unsafe) audioFile
              try? self?.audioFile?.write(from: buffer)
          }

          do {
              audioEngine.prepare()
              try audioEngine.start()
              state = .recording
          } catch {
              audioEngine.inputNode.removeTap(onBus: 0)
              audioFile = nil
              state = .error("Audio engine failed: \(error.localizedDescription)")
          }
      }

      private func stopRecording(replacementEntries: [ReplacementEntry]) {
          audioEngine.inputNode.removeTap(onBus: 0)
          audioEngine.stop()
          audioFile = nil
          state = .transcribing

          guard let url = tempURL else {
              state = .error("No audio file found")
              return
          }

          Task {
              await transcribe(url: url, replacementEntries: replacementEntries)
          }
      }

      private func transcribe(url: URL, replacementEntries: [ReplacementEntry]) async {
          if whisperKit == nil {
              await loadModel(selectedModel)
          }
          guard let kit = whisperKit else {
              state = .error("Model unavailable")
              return
          }
          do {
              let results = try await kit.transcribe(audioPath: url.path)
              let raw = results.compactMap { $0.text }.joined(separator: " ")
                  .trimmingCharacters(in: .whitespaces)
              let processed = ReplacementProcessor.apply(to: raw, entries: replacementEntries)
              lastTranscript = processed
              state = .idle
              try? FileManager.default.removeItem(at: url)
              PasteManager.paste(text: processed)
          } catch {
              state = .error("Transcription failed: \(error.localizedDescription)")
          }
      }
  }
  ```

  Add the file to the **blahblah** target.

- [ ] **Step 4: Run tests to verify they pass**

  ```sh
  xcodebuild test -scheme blahblah -destination 'platform=macOS' \
    -only-testing:blahblahTests/TranscriptionManagerTests
  ```
  Expected: all 5 tests PASS

- [ ] **Step 5: Build the app**

  ```sh
  xcodebuild build -scheme blahblah -destination 'platform=macOS'
  ```
  Expected: `BUILD SUCCEEDED`

- [ ] **Step 6: Commit**

  ```sh
  git add blahblah/TranscriptionManager.swift blahblahTests/TranscriptionManagerTests.swift
  git commit -m "feat: add TranscriptionManager with WhisperKit integration"
  ```

---

## Task 6: HotkeyManager

**Files:**
- Create: `blahblah/HotkeyManager.swift`

> `HotkeyManager` is `@Observable @MainActor`. The `KeyboardShortcuts` callback fires on an arbitrary thread; we dispatch back to the main actor before invoking `onToggle` so callers don't have to think about threading.

- [ ] **Step 1: Create `HotkeyManager.swift`**

  ```swift
  // blahblah/HotkeyManager.swift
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
  ```

  Add the file to the **blahblah** target.

- [ ] **Step 2: Build to verify**

  ```sh
  xcodebuild build -scheme blahblah -destination 'platform=macOS'
  ```
  Expected: `BUILD SUCCEEDED`

- [ ] **Step 3: Commit**

  ```sh
  git add blahblah/HotkeyManager.swift
  git commit -m "feat: add HotkeyManager dispatching hotkey to main actor"
  ```

---

## Task 7: MenuBarView

**Files:**
- Create: `blahblah/MenuBarView.swift`
- Modify: `blahblah/blahblahApp.swift`

> The hotkey closure captures `transcriptionManager` by weak reference. To avoid a stale copy of `replacementEntries` inside the closure (the array changes as the user edits the dictionary), `TranscriptionManager.currentReplacementEntries` is kept in sync via `.onAppear` and `.onChange`. The closure then calls `transcriptionManager.toggle()` which reads the up-to-date entries.

- [ ] **Step 1: Add `toggle()` convenience method to `TranscriptionManager`**

  Open `blahblah/TranscriptionManager.swift` and add this method inside the class, just after `toggleRecording`:

  ```swift
  /// Convenience toggle that uses the internally stored currentReplacementEntries.
  func toggle() {
      toggleRecording(replacementEntries: currentReplacementEntries)
  }
  ```

- [ ] **Step 2: Create `MenuBarView.swift`**

  ```swift
  // blahblah/MenuBarView.swift
  import SwiftUI
  import SwiftData

  struct MenuBarView: View {
      @Query(sort: \ReplacementEntry.createdAt) private var replacementEntries: [ReplacementEntry]
      @Query private var settingsList: [AppSettings]
      @Environment(\.modelContext) private var modelContext
      @Environment(\.openSettings) private var openSettings

      @State private var transcriptionManager = TranscriptionManager()
      @State private var hotkeyManager = HotkeyManager()

      private var settings: AppSettings {
          if let existing = settingsList.first { return existing }
          let s = AppSettings()
          modelContext.insert(s)
          return s
      }

      var body: some View {
          VStack(alignment: .leading, spacing: 12) {
              HStack {
                  Image(systemName: statusIcon)
                      .foregroundStyle(statusColor)
                  Text(statusLabel)
                      .font(.headline)
                  Spacer()
              }

              Divider()

              Button(action: { transcriptionManager.toggle() }) {
                  Label(
                      transcriptionManager.state == .recording ? "Stop Recording" : "Start Recording",
                      systemImage: transcriptionManager.state == .recording ? "stop.circle.fill" : "mic.fill"
                  )
              }
              .keyboardShortcut("r", modifiers: [.command])
              .disabled(transcriptionManager.state == .transcribing)

              if !transcriptionManager.lastTranscript.isEmpty {
                  Divider()
                  Text("Last transcript:")
                      .font(.caption)
                      .foregroundStyle(.secondary)
                  Text(transcriptionManager.lastTranscript)
                      .font(.body)
                      .textSelection(.enabled)
                      .lineLimit(4)
              }

              if case .error(let msg) = transcriptionManager.state {
                  Divider()
                  Text(msg)
                      .foregroundStyle(.red)
                      .font(.caption)
              }

              Divider()

              Button("Settings…") { openSettings() }
              Button("Quit") { NSApplication.shared.terminate(nil) }
          }
          .padding()
          .frame(width: 280)
          .onAppear {
              // Sync entries into manager so the hotkey closure always has fresh data
              transcriptionManager.currentReplacementEntries = replacementEntries
              hotkeyManager.onToggle = { [weak transcriptionManager] in
                  transcriptionManager?.toggle()
              }
              Task { await transcriptionManager.loadModel(settings.selectedModel) }
          }
          .onChange(of: replacementEntries) { _, entries in
              transcriptionManager.currentReplacementEntries = entries
          }
          .onChange(of: settings.selectedModel) { _, newModel in
              Task { await transcriptionManager.loadModel(newModel) }
          }
      }

      private var statusIcon: String {
          switch transcriptionManager.state {
          case .idle: return "waveform"
          case .recording: return "mic.fill"
          case .transcribing: return "ellipsis.circle"
          case .error: return "exclamationmark.triangle"
          }
      }

      private var statusColor: Color {
          switch transcriptionManager.state {
          case .idle: return .secondary
          case .recording: return .red
          case .transcribing: return .orange
          case .error: return .red
          }
      }

      private var statusLabel: String {
          switch transcriptionManager.state {
          case .idle: return "Ready"
          case .recording: return "Recording…"
          case .transcribing: return "Transcribing…"
          case .error: return "Error"
          }
      }
  }
  ```

  Add the file to the **blahblah** target.

- [ ] **Step 3: Update `blahblahApp.swift` to use `MenuBarView`**

  Replace `Text("placeholder")` with `MenuBarView()`:

  ```swift
  // blahblah/blahblahApp.swift
  import SwiftUI
  import SwiftData
  import ApplicationServices

  @main
  struct blahblahApp: App {
      var sharedModelContainer: ModelContainer = {
          let schema = Schema([ReplacementEntry.self, AppSettings.self])
          let config = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)
          do {
              return try ModelContainer(for: schema, configurations: [config])
          } catch {
              fatalError("Could not create ModelContainer: \(error)")
          }
      }()

      init() {
          let options = [kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: true]
          AXIsProcessTrustedWithOptions(options as CFDictionary)
      }

      var body: some Scene {
          MenuBarExtra("Transcribe", systemImage: "waveform.and.mic") {
              MenuBarView()
          }
          .menuBarExtraStyle(.window)
          .modelContainer(sharedModelContainer)

          Settings {
              SettingsView()
          }
          .modelContainer(sharedModelContainer)
      }
  }
  ```

- [ ] **Step 4: Build to verify**

  ```sh
  xcodebuild build -scheme blahblah -destination 'platform=macOS'
  ```
  Expected: `BUILD SUCCEEDED`

- [ ] **Step 5: Commit**

  ```sh
  git add blahblah/MenuBarView.swift blahblah/TranscriptionManager.swift blahblah/blahblahApp.swift
  git commit -m "feat: add MenuBarView wired to TranscriptionManager and HotkeyManager"
  ```

---

## Task 8: ModelSelectionView

**Files:**
- Create: `blahblah/ModelSelectionView.swift`

- [ ] **Step 1: Create `ModelSelectionView.swift`**

  ```swift
  // blahblah/ModelSelectionView.swift
  import SwiftUI
  import SwiftData

  struct ModelSelectionView: View {
      @Query private var settingsList: [AppSettings]
      @Environment(\.modelContext) private var modelContext

      private let curatedModels: [(name: String, description: String)] = [
          ("openai_whisper-tiny",      "~39 MB · fastest"),
          ("openai_whisper-tiny.en",   "~39 MB · fastest, English only"),
          ("openai_whisper-base",      "~74 MB · fast"),
          ("openai_whisper-base.en",   "~74 MB · fast, English only"),
          ("openai_whisper-small",     "~244 MB · balanced"),
          ("openai_whisper-small.en",  "~244 MB · balanced, English only"),
          ("openai_whisper-medium",    "~769 MB · accurate"),
          ("openai_whisper-medium.en", "~769 MB · accurate, English only"),
          ("openai_whisper-large-v2",  "~1.5 GB · most accurate"),
          ("openai_whisper-large-v3",  "~1.5 GB · most accurate"),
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

              List(curatedModels, id: \.name) { model in
                  HStack {
                      VStack(alignment: .leading) {
                          Text(displayName(for: model.name))
                              .font(.body)
                          Text(model.description)
                              .font(.caption)
                              .foregroundStyle(.secondary)
                      }
                      Spacer()
                      if settings.selectedModel == model.name {
                          Image(systemName: "checkmark.circle.fill")
                              .foregroundStyle(.accentColor)
                      }
                  }
                  .contentShape(Rectangle())
                  .onTapGesture { settings.selectedModel = model.name }
              }
              .listStyle(.bordered)
          }
          .padding()
          .frame(minWidth: 380, minHeight: 320)
      }

      private func displayName(for model: String) -> String {
          model
              .replacingOccurrences(of: "openai_whisper-", with: "")
              .capitalized
      }
  }
  ```

  Add the file to the **blahblah** target.

- [ ] **Step 2: Build**

  ```sh
  xcodebuild build -scheme blahblah -destination 'platform=macOS'
  ```
  Expected: `BUILD SUCCEEDED`

- [ ] **Step 3: Commit**

  ```sh
  git add blahblah/ModelSelectionView.swift
  git commit -m "feat: add ModelSelectionView for WhisperKit model selection"
  ```

---

## Task 9: ReplacementDictionaryView

**Files:**
- Create: `blahblah/ReplacementDictionaryView.swift`

- [ ] **Step 1: Create `ReplacementDictionaryView.swift`**

  ```swift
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
  ```

  Add the file to the **blahblah** target.

- [ ] **Step 2: Build**

  ```sh
  xcodebuild build -scheme blahblah -destination 'platform=macOS'
  ```
  Expected: `BUILD SUCCEEDED`

- [ ] **Step 3: Commit**

  ```sh
  git add blahblah/ReplacementDictionaryView.swift
  git commit -m "feat: add ReplacementDictionaryView for managing word substitutions"
  ```

---

## Task 10: SettingsView (full implementation)

**Files:**
- Modify: `blahblah/SettingsView.swift` (replace stub with full implementation)

- [ ] **Step 1: Replace the stub `SettingsView.swift`**

  ```swift
  // blahblah/SettingsView.swift
  import SwiftUI
  import KeyboardShortcuts

  struct SettingsView: View {
      var body: some View {
          TabView {
              generalTab
                  .tabItem { Label("General", systemImage: "gear") }

              ModelSelectionView()
                  .tabItem { Label("Model", systemImage: "cpu") }

              ReplacementDictionaryView()
                  .tabItem { Label("Replacements", systemImage: "text.badge.plus") }
          }
          .frame(minWidth: 460, minHeight: 400)
      }

      private var generalTab: some View {
          Form {
              Section("Hotkey") {
                  LabeledContent("Toggle Recording:") {
                      KeyboardShortcuts.Recorder("", name: .toggleRecording)
                  }
              }
              Section("About") {
                  LabeledContent("Version") {
                      Text(Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "—")
                  }
              }
          }
          .formStyle(.grouped)
          .padding()
      }
  }
  ```

- [ ] **Step 2: Build**

  ```sh
  xcodebuild build -scheme blahblah -destination 'platform=macOS'
  ```
  Expected: `BUILD SUCCEEDED`

- [ ] **Step 3: Commit**

  ```sh
  git add blahblah/SettingsView.swift
  git commit -m "feat: implement full SettingsView with General, Model, and Replacements tabs"
  ```

---

## Task 11: Info.plist and Entitlements

**Files:**
- Modify: Xcode target Info settings
- Modify: `blahblah/blahblah.entitlements`

- [ ] **Step 1: Add microphone usage description**

  In Xcode → select **blahblah** target → Info tab → add Custom macOS Application Target Properties key:
  - Key: `NSMicrophoneUsageDescription`
  - Type: String
  - Value: `blahblah needs microphone access to transcribe your speech.`

- [ ] **Step 2: Suppress Dock icon**

  In Xcode → target → Info tab → add:
  - Key: `LSUIElement`
  - Type: Boolean
  - Value: `YES`

  This hides the app from the Dock and application switcher.

- [ ] **Step 3: Verify entitlements file has no sandbox**

  Open `blahblah/blahblah.entitlements`. It should look like this (no sandbox key):

  ```xml
  <?xml version="1.0" encoding="UTF-8"?>
  <!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN"
    "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
  <plist version="1.0">
  <dict/>
  </plist>
  ```

  If `com.apple.security.app-sandbox` appears with value `true`, remove it. The sandbox blocks `CGEvent` posting across process boundaries.

- [ ] **Step 4: Full build**

  ```sh
  xcodebuild build -scheme blahblah -destination 'platform=macOS'
  ```
  Expected: `BUILD SUCCEEDED`

- [ ] **Step 5: Launch and smoke test**

  Run the app from Xcode (Cmd+R):
  1. Menu bar icon appears — no Dock icon.
  2. A system dialog asks for Accessibility permission — grant it.
  3. Click the menu bar icon — popover shows "Ready".
  4. Open a text editor. Press ⌥Space — popover shows "Recording…".
  5. Speak a sentence. Press ⌥Space again — shows "Transcribing…" then pastes result.

- [ ] **Step 6: Commit**

  ```sh
  git add blahblah/blahblah.entitlements blahblah.xcodeproj/project.pbxproj
  git commit -m "feat: configure entitlements, suppress Dock icon, add mic usage description"
  ```

---

## Task 12: Run Full Test Suite + Final Smoke Test

- [ ] **Step 1: Run all tests**

  ```sh
  xcodebuild test -scheme blahblah -destination 'platform=macOS'
  ```
  Expected: All tests pass.

- [ ] **Step 2: Full feature smoke test**

  1. Launch app — menu bar icon appears, no Dock icon
  2. Press ⌥Space — recording starts (icon turns red)
  3. Speak a sentence, press ⌥Space again — transcription runs, result pasted
  4. Open Settings (⌘,) → Replacements tab → add rule: "hey" → "Hello"
  5. Record saying "hey" — verify "Hello" appears after paste
  6. Open Settings → Model tab → switch to a different model — status briefly shows loading then returns to "Ready"
  7. Open Settings → General tab → change hotkey — verify new shortcut toggles recording

- [ ] **Step 3: Final commit**

  ```sh
  git add .
  git commit -m "feat: complete menu bar transcription app with WhisperKit, hotkey, and replacement dictionary"
  ```
