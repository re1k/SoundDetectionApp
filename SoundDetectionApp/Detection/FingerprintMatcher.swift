//
//  FingerprintMatcher.swift
//  SoundDetectionApp (Target: iPhone only)
//
//  Finds fixed sounds (the same audio file every time, e.g. the Outlook new-mail sound) by matching
//  them against reference templates. Same steps as deaf-app/data_pipeline/06_fingerprint.py:
//    every 0.5 s, on the last 4 s of 16 kHz audio:
//    frames of 1024 (hop 256, Hann, no padding) -> |FFT|^2 -> 64 mel bands -> log(x + 1e-6)
//    -> minus each band's median over the 4 s -> Pearson correlation with each template,
//    sliding over time. A match = best correlation above the sound's threshold.
//  The mel filters and templates come from fingerprints.json (exported with the model).
//

import Accelerate
import Foundation

nonisolated final class FingerprintMatcher: @unchecked Sendable {

    private struct File: Decodable {
        struct Sound: Decodable {
            let threshold: Float
            let cooldown_seconds: Double
            let templates: [[[Float]]]          // [template][band][frame]
        }
        let sample_rate: Int
        let n_fft: Int
        let hop: Int
        let n_mels: Int
        let buffer_seconds: Double
        let step_seconds: Double
        let log_offset: Float
        let mel_filters: [[Float]]              // [band][fft bin]
        let sounds: [String: Sound]
    }

    private struct Template {
        let frames: Int
        let z: [Float]          // (T - mean) / norm, band-major [band * frames + t]
    }

    /// Called on the matcher's queue with the sound name ("email") and its score.
    var onMatch: (@Sendable (String, Float) -> Void)?

    private let nFFT: Int, hop: Int, nMels: Int, nBins: Int
    private let bufferSize: Int, stepSize: Int
    private let logOffset: Float
    private let mel: [Float]                    // nMels x nBins, row-major
    private let window: [Float]
    private let sounds: [(name: String, threshold: Float, cooldown: Double, templates: [Template])]
    private let fft: vDSP.FFT<DSPSplitComplex>

    private let queue = DispatchQueue(label: "sound.fingerprint")
    private var buffer: [Float] = []
    private var sinceLast = 0
    private var lastMatch: [String: Date] = [:]

    /// `url`: fingerprints.json; nil = the one in the app bundle.
    init(url: URL? = nil) throws {
        guard let url = url ?? Bundle.main.url(forResource: "fingerprints", withExtension: "json") else {
            throw NSError(domain: "SoundModel", code: 3,
                          userInfo: [NSLocalizedDescriptionKey: "fingerprints.json is missing from the app"])
        }
        let f = try JSONDecoder().decode(File.self, from: Data(contentsOf: url))
        nFFT = f.n_fft; hop = f.hop; nMels = f.n_mels; nBins = f.n_fft / 2 + 1
        bufferSize = Int(f.buffer_seconds * Double(f.sample_rate))
        stepSize = Int(f.step_seconds * Double(f.sample_rate))
        logOffset = f.log_offset
        mel = f.mel_filters.flatMap { $0 }
        // periodic Hann, like numpy's np.hanning(n + 1)[:-1]
        window = (0..<f.n_fft).map { 0.5 - 0.5 * cos(2 * Float.pi * Float($0) / Float(f.n_fft)) }
        sounds = f.sounds.map { name, s in
            let templates = s.templates.map { t -> Template in
                let frames = t.first?.count ?? 0
                var flat = t.flatMap { $0 }
                let mean = vDSP.mean(flat)
                flat = vDSP.add(-mean, flat)
                let norm = sqrt(vDSP.sumOfSquares(flat)) + 1e-9
                return Template(frames: frames, z: vDSP.divide(flat, norm))
            }
            return (name, s.threshold, s.cooldown_seconds, templates)
        }
        guard let fft = vDSP.FFT(log2n: vDSP_Length(log2(Double(f.n_fft))), radix: .radix2,
                                 ofType: DSPSplitComplex.self) else {
            throw NSError(domain: "SoundModel", code: 4, userInfo: [NSLocalizedDescriptionKey: "FFT setup failed"])
        }
        self.fft = fft
    }

    /// Feed 16 kHz mono samples as they arrive (any chunk size).
    func feed(_ samples: [Float]) {
        queue.async { [self] in
            buffer.append(contentsOf: samples)
            sinceLast += samples.count
            if buffer.count > bufferSize { buffer.removeFirst(buffer.count - bufferSize) }
            guard buffer.count == bufferSize, sinceLast >= stepSize else { return }
            sinceLast = 0
            check(buffer)
        }
    }

    /// Best score per sound for one buffer (also used by the test harness).
    func scores(_ audio: [Float]) -> [String: Float] {
        let L = logMel(audio)
        let n = L.count / nMels
        var out: [String: Float] = [:]
        for s in sounds {
            out[s.name] = s.templates.map { best(L, frames: n, $0) }.max() ?? 0
        }
        return out
    }

    private func check(_ audio: [Float]) {
        let now = Date()
        for (name, score) in scores(audio) {
            guard let s = sounds.first(where: { $0.name == name }), score > s.threshold else { continue }
            if let last = lastMatch[name], now.timeIntervalSince(last) < s.cooldown { continue }
            lastMatch[name] = now
            onMatch?(name, score)
        }
    }

    /// log-mel, band-major [band * n + t], each band minus its median over the buffer.
    private func logMel(_ audio: [Float]) -> [Float] {
        let n = 1 + (audio.count - nFFT) / hop
        guard n > 0 else { return [] }
        var power = [Float](repeating: 0, count: nBins * n)     // bin-major [bin * n + t]
        var real = [Float](repeating: 0, count: nFFT / 2), imag = [Float](repeating: 0, count: nFFT / 2)
        var frame = [Float](repeating: 0, count: nFFT)
        for t in 0..<n {
            audio.withUnsafeBufferPointer { a in
                vDSP.multiply(UnsafeBufferPointer(rebasing: a[(t * hop)..<(t * hop + nFFT)]), window, result: &frame)
            }
            real.withUnsafeMutableBufferPointer { rp in
                imag.withUnsafeMutableBufferPointer { ip in
                    var split = DSPSplitComplex(realp: rp.baseAddress!, imagp: ip.baseAddress!)
                    frame.withUnsafeBufferPointer { fp in
                        fp.baseAddress!.withMemoryRebound(to: DSPComplex.self, capacity: nFFT / 2) {
                            vDSP_ctoz($0, 2, &split, 1, vDSP_Length(nFFT / 2))
                        }
                    }
                    fft.forward(input: split, output: &split)
                    // vDSP's real FFT is scaled by 2; packed: realp[0] = DC, imagp[0] = Nyquist
                    power[0 * n + t] = pow(rp[0] / 2, 2)
                    power[(nBins - 1) * n + t] = pow(ip[0] / 2, 2)
                    for k in 1..<(nFFT / 2) {
                        let re = rp[k] / 2, im = ip[k] / 2
                        power[k * n + t] = re * re + im * im
                    }
                }
            }
        }
        // mel (nMels x nBins) @ power (nBins x n) -> nMels x n
        var M = [Float](repeating: 0, count: nMels * n)
        vDSP_mmul(mel, 1, power, 1, &M, 1, vDSP_Length(nMels), vDSP_Length(n), vDSP_Length(nBins))
        M = vDSP.add(logOffset, M)
        var L = [Float](repeating: 0, count: M.count)
        var count = Int32(M.count)
        vvlogf(&L, M, &count)
        for b in 0..<nMels {
            let row = Array(L[(b * n)..<((b + 1) * n)])
            let med = median(row)
            for t in 0..<n { L[b * n + t] -= med }
        }
        return L
    }

    private func median(_ x: [Float]) -> Float {
        let s = x.sorted()
        return s.count % 2 == 1 ? s[s.count / 2] : 0.5 * (s[s.count / 2 - 1] + s[s.count / 2])
    }

    /// Max Pearson correlation of the template with every window of L.
    private func best(_ L: [Float], frames n: Int, _ T: Template) -> Float {
        let t = T.frames
        guard n >= t, t > 0 else { return 0 }
        var bestScore: Float = -1
        var win = [Float](repeating: 0, count: nMels * t)
        for off in 0...(n - t) {
            for b in 0..<nMels {
                for j in 0..<t { win[b * t + j] = L[b * n + off + j] }
            }
            let mean = vDSP.mean(win)
            let z = vDSP.add(-mean, win)
            let den = sqrt(vDSP.sumOfSquares(z)) + 1e-9
            let score = vDSP.dot(z, T.z) / den
            if score > bestScore { bestScore = score }
        }
        return bestScore
    }
}
