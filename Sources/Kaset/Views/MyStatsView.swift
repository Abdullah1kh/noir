import SwiftUI

struct MyStatsView: View {
    private enum Source: Hashable {
        case account, thisMac
    }

    let accountHistory: YouTubeHistoryViewModel
    @Environment(AuthService.self) private var authService
    @State private var source: Source = .account
    @State private var store = ListeningStatsStore.shared
    @State private var period: ListeningPeriod = .week
    @State private var isConfirmingClear = false

    var body: some View {
        NavigationStack {
            self.content
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            PlayerBar()
        }
    }

    private var content: some View {
        let summary = self.store.summary(for: self.period)

        return ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                if self.authService.hasPersonalAccount {
                    Picker(String(localized: "Source"), selection: self.$source) {
                        Text("YouTube Account").tag(Source.account)
                        Text("This Mac").tag(Source.thisMac)
                    }
                    .pickerStyle(.segmented)
                    .labelsHidden()
                    .frame(maxWidth: 360)
                }

                if self.showsAccountHistory {
                    self.accountContent
                } else {
                    self.localContent(summary)
                }
            }
            .padding(24)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .localizedNavigationTitle("My Stats")
        .task(id: self.showsAccountHistory ? ObjectIdentifier(self.accountHistory) : nil) {
            if self.showsAccountHistory {
                await self.accountHistory.load()
            }
        }
        .toolbar {
            ToolbarItem {
                if self.showsAccountHistory {
                    Button {
                        Task { await self.accountHistory.refresh() }
                    } label: {
                        Label(String(localized: "Refresh History"), systemImage: "arrow.clockwise")
                    }
                } else {
                    Button {
                        self.isConfirmingClear = true
                    } label: {
                        Label(String(localized: "Clear My Stats"), systemImage: "trash")
                    }
                    .disabled(self.store.plays.isEmpty)
                }
            }
        }
        .confirmationDialog(
            String(localized: "Clear My Stats?"),
            isPresented: self.$isConfirmingClear
        ) {
            Button(String(localized: "Clear My Stats"), role: .destructive) {
                self.store.removeAll()
            }
        } message: {
            Text(String(localized: "This deletes your listening stats from this Mac. Your YouTube Music history is not affected."))
        }
    }

    private var showsAccountHistory: Bool {
        self.authService.hasPersonalAccount && self.source == .account
    }

    @ViewBuilder
    private var accountContent: some View {
        switch self.accountHistory.loadingState {
        case .idle, .loading:
            LoadingView(String(localized: "Loading YouTube history…"))
        case let .error(error):
            ErrorView(error: error) {
                Task { await self.accountHistory.refresh() }
            }
        case .loaded, .loadingMore:
            let videos = self.accountHistory.videos
            if videos.isEmpty {
                ContentUnavailableView(
                    String(localized: "No YouTube History"),
                    systemImage: "clock",
                    description: Text("Videos from this account appear here when YouTube watch history is enabled.")
                )
            } else {
                self.totalCard(title: String(localized: "Videos in Loaded History"), value: Set(videos.map(\.videoId)).count.formatted())

                let channels = Dictionary(grouping: videos, by: { $0.channelName ?? "" })
                    .filter { !$0.key.isEmpty }
                    .sorted {
                        $0.value.count == $1.value.count
                            ? $0.key.localizedStandardCompare($1.key) == .orderedAscending
                            : $0.value.count > $1.value.count
                    }
                if !channels.isEmpty {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Top Channels in Loaded History")
                            .font(.headline)
                        ForEach(Array(channels.prefix(8)), id: \.key) { channel in
                            LabeledContent(channel.key, value: channel.value.count.formatted())
                        }
                    }
                }

                VStack(alignment: .leading, spacing: 10) {
                    Text("Recently Watched")
                        .font(.headline)
                    ForEach(Array(videos.prefix(8).enumerated()), id: \.offset) { _, video in
                        if let url = URL(string: "https://www.youtube.com/watch?v=\(video.videoId)") {
                            Link(video.title, destination: url)
                                .lineLimit(1)
                        }
                    }
                }

                if self.accountHistory.hasMoreVideos {
                    Button(String(localized: "Load More History")) {
                        Task { await self.accountHistory.loadMore() }
                    }
                    .disabled(self.accountHistory.loadingState == .loadingMore)
                }

                Text("Account history includes activity saved by YouTube across your devices.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
    }

    @ViewBuilder
    private func localContent(_ summary: ListeningSummary) -> some View {
        Picker(String(localized: "Period"), selection: self.$period) {
            ForEach(ListeningPeriod.allCases) { period in
                Text(period.displayName).tag(period)
            }
        }
        .pickerStyle(.segmented)
        .labelsHidden()
        .frame(maxWidth: 360)

        if summary.playCount == 0 {
            ContentUnavailableView(
                String(localized: "No Listening Stats Yet"),
                systemImage: "chart.bar",
                description: Text(String(localized: "Songs you listen to are counted here. Your stats are saved only on this Mac."))
            )
            .frame(maxWidth: .infinity)
            .padding(.top, 40)
        } else {
            HStack(spacing: 16) {
                self.totalCard(
                    title: String(localized: "Plays"),
                    value: summary.playCount.formatted()
                )
                self.totalCard(
                    title: String(localized: "Listening Time"),
                    value: Duration.seconds(summary.listeningTime).formatted(
                        .units(allowed: [.hours, .minutes], width: .abbreviated)
                    )
                )
            }

            HStack(alignment: .top, spacing: 24) {
                self.rankedList(title: String(localized: "Top Songs"), items: summary.topSongs)
                self.rankedList(title: String(localized: "Top Artists"), items: summary.topArtists)
            }

            Text(String(localized: "Your stats are saved only on this Mac."))
                .font(.caption)
                .foregroundStyle(.tertiary)
        }
    }

    private func totalCard(title: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.subheadline)
                .foregroundStyle(.secondary)
            Text(value)
                .font(.title2.weight(.semibold))
                .monospacedDigit()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(.quaternary.opacity(0.5), in: .rect(cornerRadius: 12))
    }

    private func rankedList(title: String, items: [ListeningRankedItem]) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title)
                .font(.headline)

            ForEach(Array(items.enumerated()), id: \.element.id) { index, item in
                HStack(spacing: 12) {
                    Text("\(index + 1)")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.secondary)
                        .monospacedDigit()
                        .frame(width: 22, alignment: .trailing)

                    VStack(alignment: .leading, spacing: 2) {
                        Text(item.title)
                            .lineLimit(1)
                        if let subtitle = item.subtitle {
                            Text(subtitle)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                                .lineLimit(1)
                        }
                    }

                    Spacer(minLength: 8)

                    Text(item.playCount.formatted())
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .monospacedDigit()
                        .accessibilityLabel(String(localized: "\(item.playCount) plays"))
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
