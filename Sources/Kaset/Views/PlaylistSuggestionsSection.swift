import SwiftUI

extension PlaylistDetail {
    var supportsSongSuggestions: Bool {
        self.canDelete && !self.isAlbum && !self.isUploadedSongs && !LikedMusicPlaylist.matches(id: self.id)
    }
}

struct PlaylistSuggestionsSection: View {
    let viewModel: PlaylistDetailViewModel
    let detail: PlaylistDetail

    @Environment(PlayerService.self) private var playerService
    @Environment(\.libraryViewModel) private var libraryViewModel
    @State private var suggestions: [Song] = []
    @State private var isLoading = false
    @State private var addingVideoID: String?
    @State private var message: String?
    @State private var seedIndex = 0

    private var seeds: [Song] {
        self.detail.tracks.filter(\.isPlayable)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Suggested Songs")
                    .font(.title2.bold())
                Spacer()
                Button {
                    Task { await self.loadSuggestions() }
                } label: {
                    Label(String(localized: "Refresh Suggestions"), systemImage: "arrow.clockwise")
                }
                .disabled(self.isLoading || self.addingVideoID != nil || self.seeds.isEmpty)
            }

            if let message = self.message {
                Text(message)
                    .font(.callout)
                    .foregroundStyle(.secondary)
            }

            if self.suggestions.isEmpty {
                if self.isLoading {
                    ProgressView()
                        .controlSize(.small)
                } else if self.message == nil {
                    Text(self.seeds.isEmpty
                        ? String(localized: "Add a song to get related suggestions.")
                        : String(localized: "No related songs found. Refresh to try again."))
                        .font(.callout)
                        .foregroundStyle(.secondary)
                }
            } else {
                ForEach(self.suggestions, id: \.videoId) { song in
                    self.suggestionRow(song)
                }
            }
        }
        .task(id: self.seeds.isEmpty) {
            guard self.suggestions.isEmpty else { return }
            await self.loadSuggestions()
        }
    }

    private func suggestionRow(_ song: Song) -> some View {
        HStack(spacing: 12) {
            CachedAsyncImage(url: song.thumbnailURL) { image in
                image.resizable().scaledToFill()
            } placeholder: {
                Image(systemName: "music.note")
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(.quaternary)
            }
            .frame(width: 40, height: 40)
            .clipShape(.rect(cornerRadius: 5))

            VStack(alignment: .leading, spacing: 3) {
                Text(song.title)
                    .lineLimit(1)
                Text(song.artistsDisplay)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }

            Spacer()

            Button {
                Task { await self.add(song) }
            } label: {
                if self.addingVideoID == song.videoId {
                    ProgressView().controlSize(.small)
                } else {
                    Label(String(localized: "Add"), systemImage: "plus")
                }
            }
            .disabled(self.addingVideoID != nil)
            .accessibilityLabel(String(localized: "Add \(song.title)"))
        }
    }

    private func loadSuggestions() async {
        let seeds = self.seeds
        guard !self.isLoading, !seeds.isEmpty else { return }
        self.isLoading = true
        self.message = nil
        defer { self.isLoading = false }

        let owner = self.playerService.currentAccountMutationOwner
        let seed = seeds[self.seedIndex % seeds.count]
        self.seedIndex += 1
        do {
            let related = try await self.viewModel.client.getRadioQueue(videoId: seed.videoId)
            guard !Task.isCancelled, self.playerService.acceptsAccountMutationOwner(owner) else { return }
            var seen = Set((self.viewModel.playlistDetail?.tracks ?? self.detail.tracks).map(\.videoId))
            let previous = Set(self.suggestions.map(\.videoId))
            let candidates = related.filter { $0.isPlayable && seen.insert($0.videoId).inserted }
            let newCandidates = candidates.filter { !previous.contains($0.videoId) }
            self.suggestions = Array((newCandidates.isEmpty ? candidates : newCandidates).prefix(6))
        } catch is CancellationError {
            return
        } catch {
            guard self.playerService.acceptsAccountMutationOwner(owner) else { return }
            self.message = String(localized: "Couldn’t load suggestions. Try refreshing.")
        }
    }

    private func add(_ song: Song) async {
        guard self.addingVideoID == nil,
              self.viewModel.playlistDetail?.tracks.contains(where: { $0.videoId == song.videoId }) == false
        else { return }
        let owner = self.playerService.currentAccountMutationOwner
        self.addingVideoID = song.videoId
        self.message = nil
        defer { self.addingVideoID = nil }

        let option = AddToPlaylistOption(
            playlistId: self.detail.id,
            title: self.detail.title,
            subtitle: nil,
            thumbnailURL: self.detail.thumbnailURL,
            isSelected: false,
            privacyStatus: nil
        )
        let added = await LibraryMutationActions.addSongToPlaylist(song, playlist: option, client: self.viewModel.client)
        guard self.playerService.acceptsAccountMutationOwner(owner) else { return }
        if added {
            self.suggestions.removeAll { $0.videoId == song.videoId }
            _ = await self.viewModel.refresh()
            guard self.playerService.acceptsAccountMutationOwner(owner) else { return }
            await self.libraryViewModel?.refresh()
        } else {
            self.message = String(localized: "Couldn’t add the song. Try again.")
        }
    }
}
