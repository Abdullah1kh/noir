import Foundation
import Observation

struct ListeningRankedItem: Identifiable, Equatable {
    let id: String
    let title: String
    let subtitle: String?
    let playCount: Int
}

struct ListeningSummary: Equatable {
    let playCount: Int
    let listeningTime: TimeInterval
    let topSongs: [ListeningRankedItem]
    let topArtists: [ListeningRankedItem]
}

enum ListeningPeriod: String, CaseIterable, Identifiable {
    case week
    case month
    case allTime

    var id: String {
        rawValue
    }

    var displayName: String {
        switch self {
        case .week:
            String(localized: "This Week")
        case .month:
            String(localized: "This Month")
        case .allTime:
            String(localized: "All Time")
        }
    }

    func startDate(now: Date = Date(), calendar: Calendar = .current) -> Date? {
        switch self {
        case .week:
            calendar.date(byAdding: .day, value: -7, to: now)
        case .month:
            calendar.date(byAdding: .day, value: -30, to: now)
        case .allTime:
            nil
        }
    }
}

@MainActor
@Observable
final class ListeningStatsStore {
    static let shared = ListeningStatsStore()

    static let retention: TimeInterval = 366 * 24 * 60 * 60

    private(set) var plays: [ScrobbleTrack] = []

    private let fileURL: URL?

    private init() {
        self.fileURL = UITestConfig.isUITestMode || UITestConfig.isRunningUnitTests
            ? nil
            : URL.applicationSupportDirectory
            .appendingPathComponent("Kaset", isDirectory: true)
            .appendingPathComponent("listening-history.json")
        self.load()
    }

    init(fileURL: URL?) {
        self.fileURL = fileURL
        self.load()
    }

    func record(_ tracks: [ScrobbleTrack], now: Date = Date()) {
        let knownIDs = Set(self.plays.map(\.id))
        let newPlays = tracks.filter { !knownIDs.contains($0.id) }
        guard !newPlays.isEmpty else { return }
        let cutoff = now.addingTimeInterval(-Self.retention)
        self.plays = (self.plays + newPlays)
            .filter { $0.timestamp >= cutoff }
            .sorted { $0.timestamp < $1.timestamp }
        self.save()
    }

    func removeAll() {
        self.plays = []
        self.save()
    }

    func summary(for period: ListeningPeriod, now: Date = Date(), limit: Int = 10) -> ListeningSummary {
        let start = period.startDate(now: now)
        let plays = self.plays.filter { play in
            guard let start else { return true }
            return play.timestamp >= start && play.timestamp <= now
        }

        let songGroups = Dictionary(grouping: plays) { play in
            play.videoId ?? "\(play.title.lowercased())|\(play.artist.lowercased())"
        }
        let topSongs = songGroups.map { key, group in
            ListeningRankedItem(id: key, title: group[0].title, subtitle: group[0].artist, playCount: group.count)
        }

        let artistGroups = Dictionary(grouping: plays) { $0.artist.lowercased() }
        let topArtists = artistGroups.map { key, group in
            ListeningRankedItem(id: key, title: group[0].artist, subtitle: nil, playCount: group.count)
        }

        return ListeningSummary(
            playCount: plays.count,
            listeningTime: plays.reduce(0) { $0 + ($1.duration ?? 0) },
            topSongs: Self.ranked(topSongs, limit: limit),
            topArtists: Self.ranked(topArtists, limit: limit)
        )
    }

    private static func ranked(_ items: [ListeningRankedItem], limit: Int) -> [ListeningRankedItem] {
        Array(items.sorted {
            $0.playCount != $1.playCount
                ? $0.playCount > $1.playCount
                : $0.title.localizedCaseInsensitiveCompare($1.title) == .orderedAscending
        }.prefix(limit))
    }

    private func load() {
        guard let fileURL, FileManager.default.fileExists(atPath: fileURL.path) else { return }
        do {
            let data = try Data(contentsOf: fileURL)
            self.plays = try JSONDecoder().decode([ScrobbleTrack].self, from: data)
        } catch {
            DiagnosticsLogger.ui.error("Failed to load listening history: \(error.localizedDescription)")
        }
    }

    private func save() {
        guard let fileURL else { return }
        do {
            try FileManager.default.createDirectory(
                at: fileURL.deletingLastPathComponent(),
                withIntermediateDirectories: true
            )
            try JSONEncoder().encode(self.plays).write(to: fileURL, options: [.atomic, .completeFileProtection])
            try FileManager.default.setAttributes([.posixPermissions: 0o600], ofItemAtPath: fileURL.path)
        } catch {
            DiagnosticsLogger.ui.error("Failed to save listening history: \(error.localizedDescription)")
        }
    }
}

final class LocalListeningStatsService: ScrobbleServiceProtocol {
    static let name = "On-Device Stats"

    var serviceName: String {
        Self.name
    }

    var authState: ScrobbleAuthState {
        .connected(username: "")
    }

    func authenticate() async throws {}

    func disconnect() async {}

    func updateNowPlaying(_: ScrobbleTrack) async throws {}

    func scrobble(_ tracks: [ScrobbleTrack]) async throws -> [ScrobbleResult] {
        await ListeningStatsStore.shared.record(tracks)
        return tracks.map { ScrobbleResult(track: $0, accepted: true) }
    }

    func validateSession() async throws -> Bool {
        true
    }

    func restoreSession() {}
}
