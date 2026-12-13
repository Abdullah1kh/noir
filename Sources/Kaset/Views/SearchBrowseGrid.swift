import SwiftUI

struct SearchBrowseGrid: View {
    struct Category: Identifiable {
        let query: String
        let systemImage: String
        let hue: Double

        var id: String {
            self.query
        }
    }

    static let categories: [Category] = [
        Category(query: "Bollywood", systemImage: "film", hue: 0.02),
        Category(query: "Punjabi", systemImage: "music.mic", hue: 0.09),
        Category(query: "Sufi", systemImage: "moon.stars", hue: 0.75),
        Category(query: "Ghazal", systemImage: "music.quarternote.3", hue: 0.58),
        Category(query: "Pop", systemImage: "sparkles", hue: 0.92),
        Category(query: "Hip-Hop", systemImage: "headphones", hue: 0.13),
        Category(query: "Romance", systemImage: "heart", hue: 0.97),
        Category(query: "Chill", systemImage: "leaf", hue: 0.45),
        Category(query: "Workout", systemImage: "figure.run", hue: 0.05),
        Category(query: "Party", systemImage: "party.popper", hue: 0.83),
        Category(query: "Focus", systemImage: "brain.head.profile", hue: 0.55),
        Category(query: "Sleep", systemImage: "bed.double", hue: 0.66),
        Category(query: "Rock", systemImage: "guitars", hue: 0.0),
        Category(query: "Indie", systemImage: "music.note.house", hue: 0.33),
        Category(query: "R&B", systemImage: "music.note", hue: 0.8),
        Category(query: "Lo-fi", systemImage: "cloud.rain", hue: 0.62),
    ]

    let onSelect: (String) -> Void

    private let columns = [GridItem(.adaptive(minimum: 170, maximum: 260), spacing: 16)]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                Text(String(localized: "Browse all"))
                    .font(.system(size: 24, weight: .heavy))
                    .tracking(-0.5)

                LazyVGrid(columns: self.columns, spacing: 16) {
                    ForEach(Self.categories) { category in
                        BrowseTile(category: category) {
                            self.onSelect(category.query)
                        }
                    }
                }
            }
            .padding(24)
        }
    }
}

private struct BrowseTile: View {
    let category: SearchBrowseGrid.Category
    let action: () -> Void
    @State private var isHovering = false

    var body: some View {
        Button(action: self.action) {
            ZStack(alignment: .topLeading) {
                LinearGradient(
                    colors: [
                        Color(hue: self.category.hue, saturation: 0.75, brightness: 0.62),
                        Color(hue: self.category.hue, saturation: 0.85, brightness: 0.38),
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )

                Text(verbatim: self.category.query)
                    .font(.system(size: 20, weight: .heavy))
                    .foregroundStyle(.white)
                    .padding(14)

                Image(systemName: self.category.systemImage)
                    .font(.system(size: 54, weight: .semibold))
                    .foregroundStyle(.white.opacity(0.85))
                    .rotationEffect(.degrees(20))
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomTrailing)
                    .offset(x: 10, y: 8)
            }
            .frame(height: 110)
            .clipShape(.rect(cornerRadius: 10))
            .scaleEffect(self.isHovering ? 1.03 : 1)
            .shadow(color: .black.opacity(self.isHovering ? 0.45 : 0), radius: 12, y: 6)
        }
        .buttonStyle(.plain)
        .onHover { hovering in
            withAnimation(.easeOut(duration: 0.15)) {
                self.isHovering = hovering
            }
        }
        .accessibilityLabel(self.category.query)
    }
}
