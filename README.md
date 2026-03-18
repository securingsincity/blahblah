# blahblah

A macOS menu bar app that records your voice, transcribes it on-device using [WhisperKit](https://github.com/argmaxinc/WhisperKit), and pastes the result wherever your cursor is.

## Features

- **Menu bar app** — lives in your menu bar, out of the way
- **Global hotkey** — press Option+Space (customizable) to start/stop recording from any app
- **On-device transcription** — uses OpenAI Whisper models locally via WhisperKit; nothing is sent to the cloud
- **Text replacements** — define a dictionary of substitutions applied to every transcript (e.g. expand abbreviations, fix proper nouns)
- **Multiple model sizes** — choose from Tiny (~39 MB) to Large v3 (~1.5 GB) depending on speed vs. accuracy needs; models are downloaded once and cached

## Requirements

- macOS 14+
- Xcode 15+
- Microphone access
- Accessibility access (required to paste text into other apps)

## Build & Run

```sh
# Build
xcodebuild build -scheme blahblah -destination 'platform=macOS'

# Run tests
xcodebuild test -scheme blahblah -destination 'platform=macOS'
```

Or open `blahblah.xcodeproj` in Xcode and press Run.

## Usage

1. Launch the app — a waveform icon appears in the menu bar.
2. Click the icon (or press Option+Space) to start recording.
3. Speak, then press the hotkey again (or click "Stop Recording").
4. The transcript is transcribed and automatically pasted at your cursor.

On first use the selected Whisper model is downloaded in the background. Progress is shown in the menu.

## Settings

Open **Settings** from the menu bar icon:

| Tab | What you can configure |
|-----|------------------------|
| General | Global hotkey for toggle recording |
| Model | Whisper model size (Tiny → Large) |
| Replacements | Text substitution dictionary |

## Architecture

| File | Role |
|------|------|
| `blahblahApp.swift` | App entry point; sets up `ModelContainer` and shares `TranscriptionManager` via environment |
| `TranscriptionManager.swift` | `@Observable` class that owns the audio engine and WhisperKit pipeline |
| `MenuBarView.swift` | Menu bar UI; wires hotkey and displays last transcript / error state |
| `HotkeyManager.swift` | Registers the global hotkey via `KeyboardShortcuts` |
| `ReplacementProcessor.swift` | Applies the user's text replacements (longest match first, case-insensitive) |
| `ReplacementEntry.swift` | SwiftData model for a single from→to substitution |
| `AppSettings.swift` | SwiftData model for user preferences (selected model, etc.) |
| `PasteManager.swift` | Pastes text into the frontmost app using Accessibility APIs |
