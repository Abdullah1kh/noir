import SwiftUI

struct MyStatsView: View {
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
            .padding(24)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .localizedNavigationTitle("My Stats")
        .toolbar {
            ToolbarItem(placement: .automatic) {
                Button {
                    self.isConfirmingClear = true
                } label: {
                    Image(systemName: "trash")
                }
                .help(String(localized: "Clear My Stats"))
                .accessibilityLabel(String(localized: "Clear My Stats"))
                .disabled(self.store.plays.isEmpty)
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
