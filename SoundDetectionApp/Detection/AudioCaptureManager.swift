import AVFoundation

nonisolated final class AudioCaptureManager: @unchecked Sendable {

    static let sampleRate: Double = 16_000
    static let windowSize = 15_600
    /// Step between windows, from config.json (input.hop_samples): 4000 = 0.25 s in v3.
    let hopSize: Int

    init(hopSize: Int = 7_800) { self.hopSize = hopSize }

    /// Called on a background queue with one full window, values clipped to [-1, 1].
    var onWindow: (@Sendable ([Float]) -> Void)?
    /// Called on a background queue with every new chunk of 16 kHz samples (clipped), for the fingerprints.
    var onSamples: (@Sendable ([Float]) -> Void)?

    private let engine = AVAudioEngine()
    private var converter: AVAudioConverter?
    private let targetFormat = AVAudioFormat(commonFormat: .pcmFormatFloat32,
                                             sampleRate: sampleRate, channels: 1, interleaved: false)!
    private var buffer: [Float] = []
    private let queue = DispatchQueue(label: "audio.windows")

    func start() throws {
        let session = AVAudioSession.sharedInstance()
        // .measurement turns off voice processing (auto gain / noise suppression) that would change the sound
        try session.setCategory(.playAndRecord, mode: .measurement, options: [.mixWithOthers, .defaultToSpeaker])
        try session.setActive(true)

        let input = engine.inputNode
        let inputFormat = input.outputFormat(forBus: 0)
        converter = AVAudioConverter(from: inputFormat, to: targetFormat)
        queue.sync { buffer.removeAll(keepingCapacity: true) }

        input.removeTap(onBus: 0)
        input.installTap(onBus: 0, bufferSize: 4096, format: inputFormat) { [weak self] pcm, _ in
            self?.process(pcm)
        }
        engine.prepare()
        try engine.start()
    }

    func stop() {
        engine.inputNode.removeTap(onBus: 0)
        engine.stop()
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
    }

    private func process(_ pcm: AVAudioPCMBuffer) {
        guard let converter else { return }
        let ratio = targetFormat.sampleRate / pcm.format.sampleRate
        let capacity = AVAudioFrameCount(Double(pcm.frameLength) * ratio) + 32
        guard let out = AVAudioPCMBuffer(pcmFormat: targetFormat, frameCapacity: capacity) else { return }

        var consumed = false
        var error: NSError?
        converter.convert(to: out, error: &error) { _, status in
            if consumed { status.pointee = .noDataNow; return nil }
            consumed = true
            status.pointee = .haveData
            return pcm
        }
        guard error == nil, let ch = out.floatChannelData?[0] else { return }
        let samples = Array(UnsafeBufferPointer(start: ch, count: Int(out.frameLength)))

        queue.async { [weak self] in
            guard let self else { return }
            // Name spotting gets the same audio, but off the mic thread so it never slows the capture
            NameSpotter.shared.feed(samples)
            onSamples?(samples.map { max(-1, min(1, $0)) })
            buffer.append(contentsOf: samples)
            while buffer.count >= Self.windowSize {
                let window = buffer[0..<Self.windowSize].map { max(-1, min(1, $0)) }
                onWindow?(window)
                buffer.removeFirst(hopSize)
            }
        }
    }
}
