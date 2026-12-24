//
//  DecisionEngine.swift
//  SoundDetectionApp (Target: iPhone only)
//
//  Turns model scores into alerts. Same rules as deaf-app/data_pipeline/05_live_test.py,
//  read from config.json (exported with the model). Keep the two in sync.
//

import Foundation

nonisolated struct ModelConfig: Decodable {
    struct Rule: Decodable {
        let threshold: Float
        let consecutive: Int
        let cooldown_seconds: Double?
    }
    struct AlarmRule: Decodable {
        struct Suppress: Decodable { let `class`: String; let above: Float }
        let indices: [Int]
        let threshold: Float
        let consecutive: Int
        let suppress_if: Suppress
    }
    struct Outputs: Decodable { let custom_scores: [String] }

    let outputs: Outputs
    let custom_rules: [String: Rule]
    let yamnet_alarm: AlarmRule
    let cooldown_seconds: Double

    static func load() throws -> ModelConfig {
        guard let url = Bundle.main.url(forResource: "config", withExtension: "json") else {
            throw NSError(domain: "SoundModel", code: 2,
                          userInfo: [NSLocalizedDescriptionKey: "config.json is missing from the app"])
        }
        return try JSONDecoder().decode(ModelConfig.self, from: Data(contentsOf: url))
    }
}

/// Model sound keys: "call", "metro_door", "microwave", "alarm".
nonisolated final class DecisionEngine {

    private let config: ModelConfig
    private var streak: [String: Int] = [:]
    private var lastAlert: [String: Date] = [:]

    init(config: ModelConfig) { self.config = config }

    /// `enabled` decides per sound whether it may alert right now
    /// (user toggle + context: prayer time for call, metro for metro_door).
    func step(_ out: ModelOutput, enabled: (String) -> Bool, now: Date = .now) -> [(sound: String, score: Float)] {
        var scores: [String: Float] = [:]
        for (i, name) in config.outputs.custom_scores.enumerated() where i < out.custom.count {
            scores[name] = out.custom[i]
        }
        var hits: [(String, Float)] = []

        for (sound, rule) in config.custom_rules {
            let s = scores[sound] ?? 0
            let hit = s > rule.threshold
            streak[sound] = hit ? (streak[sound] ?? 0) + 1 : 0
            if hit && streak[sound]! >= rule.consecutive { hits.append((sound, s)) }
        }

        // Alarm comes from YAMNet's own classes; muted while the adhan is likely (YAMNet hears it as a siren).
        let a = config.yamnet_alarm
        let alarmScore = a.indices.compactMap { $0 < out.yamnet.count ? out.yamnet[$0] : nil }.max() ?? 0
        let suppressed = (scores[a.suppress_if.class] ?? 0) > a.suppress_if.above
        let alarmHit = alarmScore > a.threshold && !suppressed
        streak["alarm"] = alarmHit ? (streak["alarm"] ?? 0) + 1 : 0
        if alarmHit && streak["alarm"]! >= a.consecutive { hits.append(("alarm", alarmScore)) }

        var alerts: [(sound: String, score: Float)] = []
        for (sound, s) in hits where enabled(sound) {
            let cooldown = config.custom_rules[sound]?.cooldown_seconds ?? config.cooldown_seconds
            if let last = lastAlert[sound], now.timeIntervalSince(last) < cooldown { continue }
            lastAlert[sound] = now
            alerts.append((sound, s))
        }
        return alerts
    }
}
