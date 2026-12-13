import Foundation
import Testing
@testable import Kaset

@Suite(.serialized, .timeLimit(.minutes(1)))
@MainActor
struct ListeningStatsTests {
    private let now = Date(timeIntervalSince1970: 1_800_000_000)

    private func play(_ title: String, by artist: String, daysAgo: Double, videoId: String? = nil) -> ScrobbleTrack {
        ScrobbleTrack(
            title: title,
            artist: artist,
            duration: 200,
            timestamp: self.now.addingTimeInterval(-daysAgo * 86400),
            videoId: videoId
        )
    }

    @Test("Summary ranks songs and artists within the chosen period")
    func summaryRanksWithinPeriod() {
        let store = ListeningStatsStore(fileURL: nil)
        store.record([
            self.play("Blinding Lights", by: "The Weeknd", daysAgo: 1, videoId: "a"),
            self.play("Blinding Lights", by: "The Weeknd", daysAgo: 2, videoId: "a"),
            self.play("Creep", by: "Radiohead", daysAgo: 3, videoId: "b"),
            self.play("Save Your Tears", by: "The Weeknd", daysAgo: 20, videoId: "c"),
            self.play("Old Song", by: "Queen", daysAgo: 100, videoId: "d"),
        ], now: self.now)

        let week = store.summary(for: .week, now: self.now)
        #expect(week.playCount == 3)
        #expect(week.listeningTime == 600)
        #expect(week.topSongs.first == ListeningRankedItem(id: "a", title: "Blinding Lights", subtitle: "The Weeknd", playCount: 2))
        #expect(week.topArtists.map(\.title) == ["The Weeknd", "Radiohead"])

        let month = store.summary(for: .month, now: self.now)
        #expect(month.playCount == 4)
        #expect(month.topArtists.first?.playCount == 3)

        #expect(store.summary(for: .allTime, now: self.now).playCount == 5)
    }

    @Test("Recording ignores duplicates and drops plays older than a year")
    func recordDeduplicatesAndPrunes() {
        let store = ListeningStatsStore(fileURL: nil)
        let recent = self.play("Creep", by: "Radiohead", daysAgo: 1)
        store.record([recent, self.play("Ancient", by: "Queen", daysAgo: 400)], now: self.now)
        store.record([recent], now: self.now)
        #expect(store.plays.map(\.title) == ["Creep"])

        store.removeAll()
        #expect(store.plays.isEmpty)
    }

    @Test("Plays survive a reload from disk")
    func persistsToDisk() throws {
        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent("listening-stats-\(UUID().uuidString).json")
        defer { try? FileManager.default.removeItem(at: url) }

        ListeningStatsStore(fileURL: url).record([self.play("Creep", by: "Radiohead", daysAgo: 0)], now: self.now)
        #expect(ListeningStatsStore(fileURL: url).plays.map(\.title) == ["Creep"])
    }

    @Test("Listen Again picks albums and playlists from the matching home shelf")
    func listenAgainItems() {
        let sections = [
            HomeSection(id: "1", title: "Quick picks", items: [.album(TestFixtures.makeAlbum(id: "x", title: "Other"))]),
            HomeSection(id: "2", title: "Listen again", items: [
                .song(TestFixtures.makeSong(id: "s")),
                .album(TestFixtures.makeAlbum(id: "MPREb_1", title: "After Hours")),
                .playlist(TestFixtures.makePlaylist(id: "VL1", title: "Chill Mix")),
            ]),
        ]
        #expect(HomeSection.listenAgainItems(in: sections).map(\.title) == ["After Hours", "Chill Mix"])
        #expect(HomeSection.listenAgainItems(in: [sections[0]]).isEmpty)
    }

    @Test("Quick picks prefer the Listen again shelf and skip songs, artists and duplicates")
    func quickPickItems() {
        let album = TestFixtures.makeAlbum(id: "MPREb_1", title: "After Hours")
        let sections = [
            HomeSection(id: "1", title: "Quick picks", items: [
                .song(TestFixtures.makeSong(id: "s")),
                .playlist(TestFixtures.makePlaylist(id: "VL2", title: "Party")),
                .album(album),
            ]),
            HomeSection(id: "2", title: "Listen again", items: [.album(album)]),
        ]
        #expect(HomeSection.quickPickItems(in: sections).map(\.title) == ["After Hours", "Party"])
        #expect(HomeSection.quickPickItems(in: sections, limit: 1).count == 1)
    }

    @Test("Greeting follows the time of day")
    func greeting() throws {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = try #require(TimeZone(identifier: "UTC"))
        let day = Date(timeIntervalSince1970: 1_799_971_200)
        #expect(HomeGreetingHeader.greeting(at: day.addingTimeInterval(8 * 3600), calendar: calendar) == "Good morning")
        #expect(HomeGreetingHeader.greeting(at: day.addingTimeInterval(14 * 3600), calendar: calendar) == "Good afternoon")
        #expect(HomeGreetingHeader.greeting(at: day.addingTimeInterval(22 * 3600), calendar: calendar) == "Good evening")
    }
}
