// SPDX-License-Identifier: GPL-3.0-or-later
import Foundation

/// Offline, informational only. A report never supplies a launch option.
public struct DuoRatings: Sendable {
    public struct Observation: Decodable, Sendable {
        public let device, tier, build: String
        public let fps, duration: String?

        public var label: String {
            switch tier {
            case "runsWell": "Runs well"
            case "runsWithFixes": "Needs fixes"
            case "runsWithProblems": "Has issues"
            case "startsOnly": "Starts only"
            case "doesntRun": "Failed"
            default: "Unknown"
            }
        }

        public var line: String {
            let platform = device == "unknown" ? "Unspecified device" : device
            return [platform, label, fps.map { "~\($0) FPS" }, duration, build].compactMap { $0 }.joined(separator: " · ")
        }
    }

    public struct Game: Decodable, Sendable {
        public let title: String
        let ids: [UInt32]
        public let results: [Observation]
        public func bestMatch(device: String) -> Observation? {
            results.first { $0.device == device } ?? results.first { $0.device == "unknown" } ?? results.first
        }
    }

    private struct Snapshot: Decodable {
        let games: [Game]
        let generated: String
    }

    private let ids: [UInt32: [Game]]
    private let titles: [String: [Game]]
    public let date: String
    public let count: Int

    public init(data: Data) throws {
        let snapshot = try JSONDecoder().decode(Snapshot.self, from: data)
        date = snapshot.generated
        count = snapshot.games.count
        var byID: [UInt32: [Game]] = [:]
        for game in snapshot.games {
            for id in Set(game.ids) { byID[id, default: []].append(game) }
        }
        ids = byID
        titles = Dictionary(grouping: snapshot.games, by: { Self.key($0.title) })
    }

    private static func key(_ name: String) -> String {
        name.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
    }

    public func match(steamID: UInt32?, name: String) -> Game? {
        if let steamID, let hits = ids[steamID] { return hits.count == 1 ? hits.first : nil }
        guard let hits = titles[Self.key(name)], hits.count == 1, let hit = hits.first,
              steamID == nil || hit.ids.isEmpty else { return nil }
        return hit
    }

    public static let bundled: DuoRatings? = {
        let url = Bundle.main.bundleURL.appendingPathComponent("Titles/duo-ratings.json")
        return try? DuoRatings(data: Data(contentsOf: url))
    }()
}
