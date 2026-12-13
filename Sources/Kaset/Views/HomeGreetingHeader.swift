import SwiftUI

struct HomeGreetingHeader: View {
    let items: [HomeSectionItem]
    let action: (HomeSectionItem) -> Void

    private let columns = [GridItem(.adaptive(minimum: 220, maximum: 400), spacing: 12)]

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            Text(Self.greeting())
                .font(.system(size: 32, weight: .heavy))
                .tracking(-0.8)

            if !self.items.isEmpty {
                LazyVGrid(columns: self.columns, alignment: .leading, spacing: 12) {
                    ForEach(self.items) { item in
                        QuickPickTile(item: item) {
                            self.action(item)
                        }
                    }
                }
            }
        }
    }

    static func greeting(at date: Date = Date(), calendar: Calendar = .current) -> String {
        switch calendar.component(.hour, from: date) {
        case 5 ..< 12:
            String(localized: "Good morning")
        case 12 ..< 17:
            String(localized: "Good afternoon")
        default:
            String(localized: "Good evening")
        }
    }
}

private struct QuickPickTile: View {
    let item: HomeSectionItem
    let action: () -> Void
    @State private var isHovering = false

    var body: some View {
        Button(action: self.action) {
            HStack(spacing: 12) {
                CachedAsyncImage(url: self.item.thumbnailURL?.highQualityThumbnailURL, targetSize: CGSize(width: 64, height: 64)) { image in
                    image
                        .resizable()
                        .scaledToFill()
                } placeholder: {
                    Rectangle().fill(.quaternary)
                }
                .frame(width: 64, height: 64)
                .clipShape(.rect(cornerRadius: 4))

                Text(self.item.title)
                    .font(.system(size: 14, weight: .bold))
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)

                Spacer(minLength: 8)

                Image(systemName: "chevron.right")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundStyle(.secondary)
                    .opacity(self.isHovering ? 1 : 0)
                    .padding(.trailing, 12)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(.primary.opacity(self.isHovering ? 0.16 : 0.08), in: .rect(cornerRadius: 6))
            .clipShape(.rect(cornerRadius: 6))
            .contentShape(.rect(cornerRadius: 6))
        }
        .buttonStyle(.plain)
        .onHover { hovering in
            withAnimation(.easeOut(duration: 0.15)) {
                self.isHovering = hovering
            }
        }
        .accessibilityLabel(self.item.title)
    }
}
