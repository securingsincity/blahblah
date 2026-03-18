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
    var downloadProgress: Double = 0
    var isDownloading: Bool = false

    /// Updated by MenuBarView whenever the @Query result changes.
    var currentReplacementEntries: [ReplacementEntry] = []

    private var audioEngine = AVAudioEngine()
    private var tempURL: URL?
    private var whisperKit: WhisperKit?
    private(set) var selectedModel: String = "openai_whisper-base"

    // MARK: – Public API

    func loadModel(_ modelName: String) async {
        selectedModel = modelName
        state = .transcribing
        isDownloading = true
        downloadProgress = 0
        do {
            let modelFolder = try await WhisperKit.download(
                variant: modelName,
                progressCallback: { [weak self] progress in
                    Task { @MainActor [weak self] in
                        self?.downloadProgress = progress.fractionCompleted
                    }
                }
            )
            isDownloading = false
            whisperKit = try await WhisperKit(modelFolder: modelFolder.path())
            state = .idle
        } catch {
            isDownloading = false
            downloadProgress = 0
            state = .error("Failed to load model: \(error.localizedDescription)")
        }
    }

    /// Convenience toggle that uses the internally stored currentReplacementEntries.
    func toggle() {
        toggleRecording(replacementEntries: currentReplacementEntries)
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
        let status = AVCaptureDevice.authorizationStatus(for: .audio)
        if status == .denied || status == .restricted {
            state = .error("Microphone access denied. Enable in System Settings → Privacy & Security → Microphone.")
            return
        }
        if status == .notDetermined {
            AVCaptureDevice.requestAccess(for: .audio) { [weak self] granted in
                Task { @MainActor [weak self] in
                    if granted { self?.startRecording() }
                    else { self?.state = .error("Microphone access denied.") }
                }
            }
            return
        }

        let inputNode = audioEngine.inputNode
        let format = inputNode.outputFormat(forBus: 0)

        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString)
            .appendingPathExtension("wav")
        tempURL = url

        // Capture file locally so the audio-thread tap closure never touches
        // a @MainActor-isolated stored property, avoiding data races.
        let file: AVAudioFile
        do {
            file = try AVAudioFile(forWriting: url, settings: format.settings)
        } catch {
            state = .error("Could not create audio file: \(error.localizedDescription)")
            return
        }

        inputNode.installTap(onBus: 0, bufferSize: 4096, format: format) { buffer, _ in
            try? file.write(from: buffer)
        }

        do {
            audioEngine.prepare()
            try audioEngine.start()
            state = .recording
        } catch {
            audioEngine.inputNode.removeTap(onBus: 0)
            state = .error("Audio engine failed: \(error.localizedDescription)")
        }
    }

    private func stopRecording(replacementEntries: [ReplacementEntry]) {
        audioEngine.inputNode.removeTap(onBus: 0)
        audioEngine.stop()
        state = .transcribing

        let url = tempURL
        Task {
            guard let url else {
                state = .error("No audio file found")
                return
            }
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
