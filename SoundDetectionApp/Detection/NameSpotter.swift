//  NameSpotter.swift (Target: iPhone only)
//  Listens for the saved names with Voho Saudi STT, on the phone.

import CoreML
import Foundation
@preconcurrency import WhisperKit   // the engine that runs Voho
import Observation

/// Loads the Voho model and turns audio into Arabic text.
actor VohoTranscriber {
    private var kit: WhisperKit?

    func load() async throws {
        guard kit == nil else { return }
        let named = Bundle.main.url(forResource: "VohoModel", withExtension: nil)
        let loose = Bundle.main.url(forResource: "AudioEncoder", withExtension: "mlmodelc")?
            .deletingLastPathComponent()
        print("VohoModel folder:", named?.path ?? "not found")
        print("AudioEncoder folder:", loose?.path ?? "not found")
        guard let folder = named ?? loose else {
            throw CocoaError(.fileNoSuchFile)
        }
        // No GPU: iOS doesn't allow it while the app is in the background
        let compute = ModelComputeOptions(
            melCompute: .cpuAndNeuralEngine,
            audioEncoderCompute: .cpuAndNeuralEngine,
            textDecoderCompute: .cpuAndNeuralEngine)
        kit = try await WhisperKit(WhisperKitConfig(
            modelFolder: folder.path,
            computeOptions: compute,
            load: true,
            download: false))
    }

    func text(from samples: [Float]) async throws -> String {
        guard let kit else { return "" }
        let options = DecodingOptions(task: .transcribe, language: "ar", withoutTimestamps: true)
        let results: [TranscriptionResult] = try await kit.transcribe(
            audioArray: samples, decodeOptions: options)
        return results.map(\.text).joined(separator: " ")
    }
}


// What the screen needs to know about the model
@MainActor @Observable
final class ModelStatus {
    static let shared = ModelStatus()
    var isLoading = false
    var failed = false
}

/// Collects audio and reports the alert key when one of its names is heard.
nonisolated final class NameSpotter: @unchecked Sendable {
    static let shared = NameSpotter()

    private let window = 16_000 * 3      // listen to 3 seconds...
    private let step = 8_000             // ...every half second      // ...every 1 second
    private let minLoudness: Float = 0.001  // skip silence; lower it if far voices are missed
    private let cooldown: TimeInterval = 5

    private var lastSpeech = Date.distantPast
    func speechDetected() { lock.withLock { lastSpeech = Date() } }

    private let lock = NSLock()
    private let transcriber = VohoTranscriber()
    private var samples: [Float] = []
    private var newSamples = 0
    private var busy = false
    private var ready = false
    private var loading = false
    private var names: [String: [String]] = [:]   // alert key -> name and nicknames
    private var lastSent: [String: Date] = [:]
    private var onMatch: (@Sendable (String) -> Void)?
    private var onText: (@Sendable (String) -> Void)?   // for on-screen testing

    func setNames(_ new: [String: [String]]) {
        lock.withLock { names = new }
    }

    func start(onText: @escaping @Sendable (String) -> Void,
               onMatch: @escaping @Sendable (String) -> Void) {
        lock.withLock {
            self.onText = onText
            self.onMatch = onMatch
        }
        loadModel()
    }

    // Also used by the retry button
    func loadModel() {
        let shouldLoad = lock.withLock {
            guard !ready, !loading else { return false }
            loading = true
            return true
        }
        guard shouldLoad else { return }

        Task {
            await MainActor.run {
                ModelStatus.shared.isLoading = true
                ModelStatus.shared.failed = false
            }
            var success = false
            do {
                try await transcriber.load()
                success = true
            } catch {
                print("Voho failed to load: \(error)")
            }
            let loaded = success
            lock.withLock { ready = loaded; loading = false }
            await MainActor.run {
                ModelStatus.shared.isLoading = false
                ModelStatus.shared.failed = !loaded
            }
        }
    }

    func stop() {
        lock.withLock {
            onMatch = nil
            samples.removeAll()
            newSamples = 0
        }
    }

    /// Called with every new piece of 16 kHz mono audio.
    func feed(_ new: [Float]) {
        let chunk: [Float]? = lock.withLock {
            guard onMatch != nil, !names.isEmpty else { return nil }
            samples.append(contentsOf: new)
            if samples.count > window { samples.removeFirst(samples.count - window) }
            newSamples += new.count
            guard ready, !busy, newSamples >= step else { return nil }
            guard Date().timeIntervalSince(lastSpeech) < 4 else { return nil }
            newSamples = 0
            let loudness = (samples.reduce(0) { $0 + $1 * $1 } / Float(samples.count)).squareRoot()
            guard loudness >= minLoudness else { return nil }
            busy = true
            let peak = samples.map { abs($0) }.max() ?? 0
            let gain = min(0.9 / max(peak, 0.0001), 20)   // boost quiet voices, up to 20x
            print("loudness \(loudness), boost \(gain)")
            return samples.map { $0 * gain }
        }
        guard let chunk else { return }

        Task {
            defer { lock.withLock { busy = false } }
            do {
                let start = Date()
                let text = try await transcriber.text(from: chunk)
                print("Voho seconds:", Date().timeIntervalSince(start), "heard:", text)
                report(text)
            } catch {
                print("Voho error: \(error)")
            }
        }
    }

    private func report(_ text: String) {
        let (keys, callback) = lock.withLock {
            let now = Date()
            let found = names.filter { key, list in
                NameMatcher.contains(list, in: text)
                    && now.timeIntervalSince(lastSent[key] ?? .distantPast) > cooldown
            }.map(\.key)
            for key in found { lastSent[key] = now }
            return (found, onMatch)
        }
        for key in keys { callback?(key) }
    }
}

/// Same matching rules as name_test.py
nonisolated enum NameMatcher {
    static let threshold = 0.85   // 1.0 = exact only

    static func contains(_ names: [String], in text: String) -> Bool {
        let heard = words(text)
        return names.contains { name in
            let target = words(name)
            guard !target.isEmpty, heard.count >= target.count else { return false }
            return (0...(heard.count - target.count)).contains { start in
                let rest = heard[(start + 1)..<(start + target.count)]
                return variants(heard[start]).contains { first in
                    similarity(([first] + rest).joined(separator: " "),
                               target.joined(separator: " ")) >= threshold
                }
            }
        }
    }

    static func words(_ text: String) -> [String] {
        var clean = String.UnicodeScalarView()
        for scalar in text.unicodeScalars {
            switch scalar.value {
            case 0x064B...0x065F, 0x0670, 0x0640: continue   // diacritics, tatweel
            case 0x0623, 0x0625, 0x0622: clean.append("\u{0627}")   // أ إ آ -> ا
            case 0x0649: clean.append("\u{064A}")   // ى -> ي
            case 0x0629: clean.append("\u{0647}")   // ة -> ه
            default: clean.append(scalar)
            }
        }
        return String(clean)
            .replacingOccurrences(of: "(.)\\1{2,}", with: "$1", options: .regularExpression)
            .split { !$0.isLetter && !$0.isNumber }
            .map(String.init)
    }

    // The word itself, plus the word without an attached يا or و
    private static func variants(_ word: String) -> [String] {
        var result = [word]
        for prefix in ["يا", "و"] where word.hasPrefix(prefix) && word.count > prefix.count + 2 {
            result.append(String(word.dropFirst(prefix.count)))
        }
        return result
    }

    // 1.0 means identical (based on edit distance)
    private static func similarity(_ a: String, _ b: String) -> Double {
        let x = Array(a), y = Array(b)
        guard !x.isEmpty, !y.isEmpty else { return 0 }
        var row = Array(0...y.count)
        for i in 1...x.count {
            var diagonal = row[0]
            row[0] = i
            for j in 1...y.count {
                let above = row[j]
                row[j] = min(above + 1, row[j - 1] + 1, diagonal + (x[i - 1] == y[j - 1] ? 0 : 1))
                diagonal = above
            }
        }
        return 1 - Double(row[y.count]) / Double(max(x.count, y.count))
    }
}
