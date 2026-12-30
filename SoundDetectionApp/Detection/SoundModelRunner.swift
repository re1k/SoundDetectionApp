//
//  SoundModelRunner.swift
//  SoundDetectionApp (Target: iPhone only)
//
//  Runs SoundModel.mlpackage (YAMNet + custom head, exported from deaf-app/model).
//  One call = one 0.975 s window -> custom scores + YAMNet's 521 scores.
//

import CoreML

nonisolated struct ModelOutput {
    let custom: [Float]   // order = config.json outputs.custom_scores (v3/v4: alarm, background, call, doorbell, email, metro_door, microwave)
    let yamnet: [Float]   // 521 AudioSet classes
}

nonisolated final class SoundModelRunner {

    private let model: MLModel

    init() throws {
        guard let url = Bundle.main.url(forResource: "SoundModel", withExtension: "mlmodelc") else {
            throw NSError(domain: "SoundModel", code: 1,
                          userInfo: [NSLocalizedDescriptionKey: "SoundModel.mlpackage is missing from the app"])
        }
        let config = MLModelConfiguration()
        // CPU only: this model is small and fast on the CPU, and it leaves the Neural Engine
        // to Voho (Whisper). Sharing the Neural Engine made sound windows wait behind long
        // transcriptions, so the adhan / iqama were missed while name spotting was on.
        config.computeUnits = .cpuOnly
        model = try MLModel(contentsOf: url, configuration: config)
    }

    func predict(_ window: [Float]) throws -> ModelOutput {
        let input = try MLMultiArray(shape: [NSNumber(value: window.count)], dataType: .float32)
        window.withUnsafeBufferPointer { src in
            input.withUnsafeMutableBytes { dst, _ in
                dst.copyMemory(from: UnsafeRawBufferPointer(src))
            }
        }
        let features = try MLDictionaryFeatureProvider(dictionary: ["waveform": input])
        let out = try model.prediction(from: features)
        return ModelOutput(custom: Self.floats(out, "custom_scores"),
                           yamnet: Self.floats(out, "yamnet_scores"))
    }

    private static func floats(_ out: MLFeatureProvider, _ name: String) -> [Float] {
        guard let a = out.featureValue(for: name)?.multiArrayValue else { return [] }
        return (0..<a.count).map { a[$0].floatValue }
    }
}
