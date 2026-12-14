import SwiftUI

struct Sidebar: View {
    private enum SidebarSelection: Hashable {
        case navigation(NavigationItem)
        case pinned(String)
    }

    @Binding var selection: NavigationItem?
    @Binding var pinnedSelection: SidebarPinnedItem?
    let client: any YTMusicClientProtocol
    var onReselectNavigationItem: ((NavigationItem) -> Void)?
    var onReselectPinnedItem: ((SidebarPinnedItem) -> Void)?
    var recentPlaylists: [Playlist] = []
    var onOpenPlaylist: ((Playlist) -> Void)?
    var listenAgainItems: [SidebarPinnedItem] = []
    @Environment(AuthService.self) private var authService
    @Environment(PlayerService.self) private var playerService
    @Environment(SidebarPinnedItemsManager.self) private var sidebarPinnedItemsManager
    @Environment(PodcastsAvailabilityService.self) private var podcastsAvailability
    @State private var isCreatingPlaylist = false

    var body: some View {
        List {
            Section {
                self.navigationRow(.home)
                    .accessibilityIdentifier(AccessibilityID.Sidebar.homeItem)

                self.navigationRow(.myStats)

                self.navigationRow(.search)
                    .accessibilityIdentifier(AccessibilityID.Sidebar.searchItem)
            }

            Section {
                self.navigationRow(.library)
                    .accessibilityIdentifier(AccessibilityID.Sidebar.libraryItem)

                self.navigationRow(.playlists)
                    .accessibilityIdentifier("sidebar.playlists")

                if self.hasPersonalAccount {
                    ForEach(self.recentPlaylists) { playlist in
                        let item = SidebarPinnedItem.from(playlist)
                        if self.sidebarPinnedItemsManager.isPinned(item) {
                            self.sidebarPinnedRow(item)
                        } else {
                            KasetSidebarRow(
                                title: item.title,
                                systemImage: item.systemImage,
                                isSelected: self.currentSidebarSelection == .pinned(item.contentId)
                            ) {
                                self.selectPinnedItem(item)
                            }
                        }
                    }

                    if self.isCreatingPlaylist {
                        ProgressView()
                            .controlSize(.small)
                    } else {
                        Button {
                            self.presentCreatePlaylistDialog()
                        } label: {
                            Label(String(localized: "Create Playlist"), systemImage: "plus")
                        }
                        .buttonStyle(.plain)
                    }
                }
            }

            let recentIDs = Set(self.recentPlaylists.map { SidebarPinnedItem.from($0).contentId })
            let pinnedItems = self.sidebarPinnedItemsManager.items.filter { !recentIDs.contains($0.contentId) }
            if self.hasPersonalAccount, !pinnedItems.isEmpty {
                Section(String(localized: "Pinned")) {
                    ForEach(pinnedItems) { item in
                        self.sidebarPinnedRow(item)
                    }
                    .onMove { source, destination in
                        let ids = self.sidebarPinnedItemsManager.items.map(\.contentId)
                        let visible = pinnedItems.compactMap { ids.firstIndex(of: $0.contentId) }
                        let fullSource = IndexSet(source.compactMap { visible.indices.contains($0) ? visible[$0] : nil })
                        let fullDestination = visible.indices.contains(destination) ? visible[destination] : ids.count
                        self.sidebarPinnedItemsManager.move(from: fullSource, to: fullDestination)
                    }
                }
            }

            if self.hasPersonalAccount, !self.listenAgainItems.isEmpty {
                Section(String(localized: "Listen Again")) {
                    ForEach(self.listenAgainItems) { item in
                        KasetSidebarRow(
                            title: item.title,
                            systemImage: item.systemImage,
                            isSelected: self.currentSidebarSelection == .pinned(item.contentId)
                        ) {
                            self.selectPinnedItem(item)
                        }
                        .contextMenu {
                            if !self.sidebarPinnedItemsManager.isPinned(item) {
                                Button {
                                    self.sidebarPinnedItemsManager.add(item)
                                } label: {
                                    Label(String(localized: "Add to Sidebar"), systemImage: "pin")
                                }
                            }
                        }
                    }
                }
            }

            Section(String(localized: "Discover")) {
                self.navigationRow(.explore)
                    .accessibilityIdentifier(AccessibilityID.Sidebar.exploreItem)

                self.navigationRow(.charts)
                    .accessibilityIdentifier(AccessibilityID.Sidebar.chartsItem)

                self.navigationRow(.moodsAndGenres)
                    .accessibilityIdentifier(AccessibilityID.Sidebar.moodsAndGenresItem)

                self.navigationRow(.newReleases)
                    .accessibilityIdentifier(AccessibilityID.Sidebar.newReleasesItem)

                if self.podcastsAvailability.availability != .unavailable {
                    self.navigationRow(.podcasts)
                        .accessibilityIdentifier(AccessibilityID.Sidebar.podcastsItem)
                }
            }
        }
        .listStyle(.sidebar)
        .compatTranslucentSidebar()
        .background(KasetTheme.canvas)
        .accessibilityIdentifier(AccessibilityID.Sidebar.container)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            SidebarFooterView()
        }
        .navigationSplitViewColumnWidth(min: 200, ideal: 220, max: 300)
    }

    private var hasPersonalAccount: Bool {
        self.authService.hasPersonalAccount
    }

    private var currentSidebarSelection: SidebarSelection? {
        if let pinnedSelection {
            return .pinned(pinnedSelection.contentId)
        }

        if let selection {
            return .navigation(selection)
        }

        return nil
    }

    private func navigationRow(_ item: NavigationItem) -> some View {
        KasetSidebarRow(
            title: item.displayName,
            systemImage: item.icon,
            isSelected: self.currentSidebarSelection == .navigation(item)
        ) {
            self.selectNavigationItem(item)
        }
    }

    private func selectNavigationItem(_ item: NavigationItem) {
        let newSelection = SidebarSelection.navigation(item)
        if self.currentSidebarSelection == newSelection {
            self.onReselectNavigationItem?(item)
            HapticService.navigation()
            return
        }
        self.selection = item
        self.pinnedSelection = nil
        HapticService.navigation()
    }

    private func selectPinnedItem(_ item: SidebarPinnedItem) {
        if case let .playlist(playlist) = item.itemType {
            self.onOpenPlaylist?(playlist)
        }
        let newSelection = SidebarSelection.pinned(item.contentId)
        if self.currentSidebarSelection == newSelection {
            self.onReselectPinnedItem?(item)
            HapticService.navigation()
            return
        }
        self.selection = nil
        self.pinnedSelection = item
        HapticService.navigation()
    }

    private func presentCreatePlaylistDialog() {
        guard !self.isCreatingPlaylist else { return }
        let owner = self.playerService.currentAccountMutationOwner

        SongActionsHelper.presentCreatePlaylistDialog(
            informativeText: "Create a new playlist.",
            request: SongActionsHelper.PlaylistCreationRequest(
                client: self.client,
                videoIds: [],
                whileValid: { self.playerService.acceptsAccountMutationOwner(owner) }
            ),
            onWillCreate: {
                guard !self.isCreatingPlaylist else { return false }
                self.isCreatingPlaylist = true
                return true
            },
            completion: { result in
                self.isCreatingPlaylist = false
                guard self.playerService.acceptsAccountMutationOwner(owner) else { return }

                switch result {
                case let .success(playlist):
                    let pinnedItem = SidebarPinnedItem.from(playlist)
                    self.sidebarPinnedItemsManager.add(pinnedItem)
                    self.selectPinnedItem(pinnedItem)
                case let .failure(failure):
                    SongActionsHelper.presentPlaylistCreationError(failure)
                }
            }
        )
    }

    private func sidebarPinnedRow(_ item: SidebarPinnedItem) -> some View {
        KasetSidebarRow(
            title: item.title,
            systemImage: item.systemImage,
            isSelected: self.currentSidebarSelection == .pinned(item.contentId)
        ) {
            self.selectPinnedItem(item)
        }
        .contextMenu {
            Button {
                self.sidebarPinnedItemsManager.moveUp(contentId: item.contentId)
            } label: {
                Label(String(localized: "Move Up"), systemImage: "chevron.up")
            }

            Button {
                self.sidebarPinnedItemsManager.moveDown(contentId: item.contentId)
            } label: {
                Label(String(localized: "Move Down"), systemImage: "chevron.down")
            }

            Button {
                self.sidebarPinnedItemsManager.moveToTop(contentId: item.contentId)
            } label: {
                Label(String(localized: "Move to Top"), systemImage: "arrow.up.to.line")
            }

            Button {
                self.sidebarPinnedItemsManager.moveToEnd(contentId: item.contentId)
            } label: {
                Label(String(localized: "Move to End"), systemImage: "arrow.down.to.line")
            }

            Divider()

            Button(role: .destructive) {
                if self.pinnedSelection?.contentId == item.contentId {
                    self.pinnedSelection = nil
                }
                self.sidebarPinnedItemsManager.remove(contentId: item.contentId)
            } label: {
                Label(String(localized: "Remove from Sidebar"), systemImage: "sidebar.left")
            }
        }
    }
}

#Preview {
    let authService = AuthService()
    let client = YTMusicClient(authService: authService, webKitManager: .shared)
    Sidebar(selection: .constant(.home), pinnedSelection: .constant(nil), client: client)
        .frame(width: 220)
        .environment(authService)
        .environment(PlayerService())
        .environment(SidebarPinnedItemsManager(skipLoad: true))
        .environment(PodcastsAvailabilityService())
}
