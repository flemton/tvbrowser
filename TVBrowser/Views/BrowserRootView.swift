import SwiftUI

enum BrowserFocusField: Hashable {
    case backButton
    case forwardButton
    case refreshButton
    case homeButton
    case focusAddressButton
    case historyButton
    case favoritesButton
    case pageActionsButton
    case addressField
    case addressGoButton
    case companionSurface
    case homeQuickLink(Int)
    case homeLocalTest
    case homeFavorite(Int)
    case homeClearHistory
    case homeHistory(Int)
    case panelPrimaryAction
    case helpDismissButton
}

struct BrowserRootView: View {
    @ObservedObject var store: BrowserStore
    @State private var addressInput = ""
    @FocusState private var focusedField: BrowserFocusField?

    var body: some View {
        ZStack {
            Image("NebulaHeroGradient")
                .resizable()
                .scaledToFill()
                .ignoresSafeArea()

            mainChrome
                .frame(maxWidth: NebulaTokens.pageMaxWidth, alignment: .top)
                .frame(maxWidth: .infinity)
                .padding(.horizontal, NebulaTokens.contentHorizontalPadding)
                .padding(.vertical, 32)
                .allowsHitTesting(!isBlockingOverlay)

            if let error = store.lastError {
                failureOverlay(error)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
                    .padding(.bottom, 36)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
            }

            if let panel = store.activePanel {
                panelOverlay(panel)
                    .transition(.opacity)
            }

            if store.isShowingFirstRunHelp {
                firstRunHelpOverlay
                    .transition(.opacity)
            }
        }
        .preferredColorScheme(.dark)
        .onAppear(perform: configureInitialState)
        .onChange(of: store.currentURL) { _, newURL in
            guard focusedField != .addressField else { return }
            addressInput = newURL?.absoluteString ?? ""
        }
        .onChange(of: store.isShowingHome) { _, isShowingHome in
            if isShowingHome {
                focusedField = .addressField
            } else if focusedField == nil {
                focusedField = .companionSurface
            }
        }
        .onChange(of: store.activePanel) { _, panel in
            if panel != nil {
                focusedField = .panelPrimaryAction
            } else {
                focusedField = store.isShowingHome ? .addressField : .companionSurface
            }
        }
        .onChange(of: store.isShowingFirstRunHelp) { _, visible in
            if visible {
                focusedField = .helpDismissButton
            } else if store.activePanel == nil {
                focusedField = .addressField
            }
        }
        .onMoveCommand(perform: handleMoveCommand)
        .onPlayPauseCommand {
            guard store.currentURL != nil else { return }
            store.refresh()
        }
        .onExitCommand(perform: handleExitCommand)
        .animation(.easeInOut(duration: 0.2), value: store.lastError)
        .animation(.easeInOut(duration: 0.2), value: store.activePanel)
    }

    private var isBlockingOverlay: Bool {
        store.isShowingModalOverlay || store.lastError != nil
    }

    private var mainChrome: some View {
        VStack(spacing: 18) {
            BrowserToolbarView(
                store: store,
                focusedField: $focusedField,
                onFocusAddressBar: focusAddressBar,
                onLongPressHome: {
                    store.presentFavoritesScreen()
                }
            )

            titleStatusLine

            AddressBarView(inputText: $addressInput, focusedField: $focusedField) {
                store.navigate(input: addressInput)
            }

            if store.isShowingHome {
                HomeView(
                    quickLinks: store.quickLinks,
                    favorites: store.favorites,
                    history: store.history,
                    focusedField: $focusedField,
                    onOpenQuickLink: store.openQuickLink,
                    onOpenFavorite: store.openFavorite,
                    onOpenHistory: store.openHistoryItem,
                    onOpenLocalMockPage: store.openLocalMockPage,
                    onClearHistory: store.clearHistory
                )
                .transition(.opacity)
                .accessibilityIdentifier("home.screen")
            } else {
                CompanionSurfaceView(store: store, focusedField: $focusedField)
                    .transition(.opacity)
            }
        }
    }

    private var titleStatusLine: some View {
        HStack(spacing: 18) {
            VStack(alignment: .leading, spacing: 4) {
                Text(store.displayedTitle)
                    .font(.system(size: 34, weight: .bold))
                    .foregroundStyle(NebulaTokens.textPrimary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.85)
                    .truncationMode(.tail)
                    .accessibilityIdentifier("header.page-title")

                Text(store.isShowingHome ? "Browse links, favorites, and history" : "TV companion mode: continue pages on iPhone, iPad, or Mac")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(NebulaTokens.textSecondary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                    .truncationMode(.tail)
            }

            Spacer(minLength: 20)

            if !store.loadingStatusText.isEmpty {
                Text(store.loadingStatusText)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(NebulaTokens.textSecondary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.85)
                    .truncationMode(.tail)
                    .frame(maxWidth: 420, alignment: .trailing)
            }
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 8)
        .nebulaPanelSurface(cornerRadius: 20)
    }

    private func failureOverlay(_ error: BrowserError) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(spacing: 12) {
                Image(systemName: "xmark.octagon.fill")
                    .font(.system(size: 28))
                    .foregroundStyle(.red)
                Text("Couldn’t Continue")
                    .font(.system(size: 28, weight: .bold))
                Spacer()
            }

            Text(error.localizedDescription)
                .font(.system(size: 22, weight: .medium))
                .foregroundStyle(.white.opacity(0.86))
                .lineLimit(3)

            HStack(spacing: 14) {
                Button("Try Again") {
                    store.clearError()
                    store.refresh()
                }
                .buttonStyle(.plain)
                .focusable(true)
                .tvChrome()
                .disabled(store.currentURL == nil)
                .opacity(store.currentURL == nil ? 0.55 : 1.0)

                Button("Go Home") {
                    store.clearError()
                    store.goHome()
                }
                .buttonStyle(.plain)
                .focusable(true)
                .tvChrome()

                Button("Dismiss") {
                    store.clearError()
                }
                .buttonStyle(.plain)
                .focusable(true)
                .tvChrome()
            }
            .focusSection()
        }
        .padding(22)
        .frame(maxWidth: 960)
        .background(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(Color(red: 0.23, green: 0.07, blue: 0.1).opacity(0.92))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .strokeBorder(Color.red.opacity(0.72), lineWidth: 2)
        )
        .padding(.horizontal, 60)
        .accessibilityIdentifier("error.banner")
    }

    @ViewBuilder
    private func panelOverlay(_ panel: BrowserPanel) -> some View {
        ZStack {
            Color.black.opacity(0.72)
                .ignoresSafeArea()

            switch panel {
            case .pageActions:
                pageActionsPanel
            case .favorites:
                favoritesPanel
            case .history:
                historyPanel
            }
        }
    }

    private var pageActionsPanel: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Page Actions")
                .font(.system(size: 34, weight: .bold))

            Text("Manage this page and copy it to another device")
                .font(.system(size: 20, weight: .medium))
                .foregroundStyle(.white.opacity(0.75))

            HStack(spacing: 12) {
                panelActionButton(
                    title: store.isCurrentPageFavorite ? "Remove Favorite" : "Add Favorite",
                    icon: store.isCurrentPageFavorite ? "star.slash" : "star.fill",
                    focus: .panelPrimaryAction
                ) {
                    store.toggleFavoriteForCurrentPage()
                }

                panelActionButton(title: "Copy URL to Field", icon: "doc.on.doc") {
                    store.copyCurrentURLToLocalField()
                }

                panelActionButton(title: "Show Handoff", icon: "qrcode") {
                    store.showCurrentAsHandoff()
                }

                panelActionButton(title: "Go Home", icon: "house") {
                    store.goHome()
                }
            }
            .focusSection()

            VStack(alignment: .leading, spacing: 8) {
                Text("Local URL Field")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(.white.opacity(0.82))

                Text(store.copiedURLField.isEmpty ? "No URL copied yet." : store.copiedURLField)
                    .font(.system(size: 18, weight: .regular))
                    .foregroundStyle(.white)
                    .lineLimit(2)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 12)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .fill(Color.white.opacity(0.08))
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .strokeBorder(Color.white.opacity(0.2), lineWidth: 1)
                    )
            }

            HStack(spacing: 12) {
                Button("Clear Field") {
                    store.clearCopiedURLField()
                }
                .buttonStyle(.plain)
                .focusable(true)
                .tvChrome()

                Button("Close") {
                    store.dismissPanel()
                }
                .buttonStyle(.plain)
                .focusable(true)
                .tvChrome()
            }
            .focusSection()
        }
        .padding(24)
        .frame(maxWidth: 1120)
        .nebulaPanelSurface(cornerRadius: 20)
        .padding(.horizontal, 60)
    }

    private var favoritesPanel: some View {
        panelListContainer(title: "Favorites", subtitle: "Saved pages for quick return") {
            if store.favorites.isEmpty {
                Text("No favorites yet. Add from Page Actions.")
                    .font(.system(size: 21, weight: .medium))
                    .foregroundStyle(.white.opacity(0.75))
            } else {
                ScrollView {
                    VStack(spacing: 10) {
                        ForEach(store.favorites) { favorite in
                            Button(action: { store.openFavorite(favorite) }) {
                                HStack {
                                    Image(systemName: "star.fill")
                                        .foregroundStyle(.yellow)
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(favorite.title)
                                            .font(.system(size: 23, weight: .semibold))
                                            .lineLimit(1)
                                        Text(favorite.urlString)
                                            .font(.system(size: 17))
                                            .foregroundStyle(.white.opacity(0.7))
                                            .lineLimit(1)
                                    }
                                    Spacer()
                                }
                            }
                            .buttonStyle(.plain)
                            .focusable(true)
                            .tvChrome()
                        }
                    }
                }
            }
        }
    }

    private var historyPanel: some View {
        panelListContainer(title: "History", subtitle: "Recently prepared links") {
            if store.history.isEmpty {
                Text("History is empty.")
                    .font(.system(size: 21, weight: .medium))
                    .foregroundStyle(.white.opacity(0.75))
            } else {
                ScrollView {
                    VStack(spacing: 10) {
                        ForEach(store.history) { item in
                            Button(action: { store.openHistoryItem(item) }) {
                                HStack {
                                    Image(systemName: "clock.arrow.circlepath")
                                        .foregroundStyle(.cyan)
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(item.title)
                                            .font(.system(size: 23, weight: .semibold))
                                            .lineLimit(1)
                                        Text(item.urlString)
                                            .font(.system(size: 17))
                                            .foregroundStyle(.white.opacity(0.7))
                                            .lineLimit(1)
                                    }
                                    Spacer()
                                }
                            }
                            .buttonStyle(.plain)
                            .focusable(true)
                            .tvChrome()
                        }
                    }
                }
            }
        } actions: {
            Button("Clear History") {
                store.clearHistory()
            }
            .buttonStyle(.plain)
            .focusable(true)
            .tvChrome()
        }
    }

    private func panelListContainer<Content: View, Actions: View>(
        title: String,
        subtitle: String,
        @ViewBuilder content: () -> Content,
        @ViewBuilder actions: () -> Actions = { EmptyView() }
    ) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(title)
                .font(.system(size: 34, weight: .bold))
            Text(subtitle)
                .font(.system(size: 20, weight: .medium))
                .foregroundStyle(.white.opacity(0.75))

            content()
                .frame(maxHeight: 520)

            HStack(spacing: 12) {
                actions()
                Button("Close") {
                    store.dismissPanel()
                }
                .buttonStyle(.plain)
                .focusable(true)
                .tvChrome()
            }
            .focusSection()
        }
        .padding(24)
        .frame(maxWidth: 1020)
        .nebulaPanelSurface(cornerRadius: 20)
        .padding(.horizontal, 60)
    }

    @ViewBuilder
    private func panelActionButton(
        title: String,
        icon: String,
        focus: BrowserFocusField? = nil,
        action: @escaping () -> Void
    ) -> some View {
        let baseButton = Button(action: action) {
            Label(title, systemImage: icon)
                .font(.system(size: 22, weight: .semibold))
        }
        .buttonStyle(.plain)
        .focusable(true)
        .tvChrome()

        if let focus {
            baseButton.focused($focusedField, equals: focus)
        } else {
            baseButton
        }
    }

    private var firstRunHelpOverlay: some View {
        ZStack {
            Color.black.opacity(0.76)
                .ignoresSafeArea()

            VStack(alignment: .leading, spacing: 16) {
                Text("Welcome to TVBrowser")
                    .font(.system(size: 36, weight: .bold))

                Text("Remote tips for companion browsing:")
                    .font(.system(size: 23, weight: .semibold))

                helpRow("Use directional swipes to move focus between controls.")
                helpRow("Press Play/Pause to refresh the current page state.")
                helpRow("Long-press Home in the toolbar to open Favorites.")
                helpRow("Use Actions to toggle favorites and show a handoff QR code.")
                helpRow("Press Menu/Back to close overlays quickly.")

                Button("Start Browsing") {
                    store.dismissFirstRunHelp()
                }
                .buttonStyle(.plain)
                .focused($focusedField, equals: .helpDismissButton)
                .focusable(true)
                .tvChrome(selected: true)
            }
            .padding(26)
            .frame(maxWidth: 980)
            .nebulaPanelSurface(cornerRadius: 20)
            .padding(.horizontal, 60)
        }
    }

    private func helpRow(_ text: String) -> some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: "sparkles")
                .foregroundStyle(.cyan)
                .font(.system(size: 18))
                .padding(.top, 3)
            Text(text)
                .font(.system(size: 21, weight: .medium))
                .foregroundStyle(.white.opacity(0.86))
        }
    }

    private func configureInitialState() {
        if addressInput.isEmpty {
            addressInput = store.currentURL?.absoluteString ?? ""
        }
        DispatchQueue.main.async {
            focusedField = store.isShowingFirstRunHelp ? .helpDismissButton : .addressField
        }
    }

    private func focusAddressBar() {
        focusedField = .addressField
    }

    private func handleExitCommand() {
        if store.isShowingFirstRunHelp {
            store.dismissFirstRunHelp()
            return
        }
        if store.activePanel != nil {
            store.dismissPanel()
            return
        }
        if store.lastError != nil {
            store.clearError()
            return
        }
        if !store.isShowingHome {
            store.goHome()
        }
    }

    private func handleMoveCommand(_ direction: MoveCommandDirection) {
        guard !store.isShowingModalOverlay else { return }
        switch direction {
        case .down:
            switch focusedField {
            case .backButton, .forwardButton, .refreshButton, .homeButton, .focusAddressButton, .historyButton, .favoritesButton, .pageActionsButton:
                focusedField = .addressField
            case .addressField, .addressGoButton:
                focusedField = store.isShowingHome ? .homeQuickLink(0) : .companionSurface
            default:
                break
            }
        case .up:
            switch focusedField {
            case .companionSurface, .addressField, .addressGoButton, .homeQuickLink(_), .homeLocalTest, .homeFavorite(_), .homeClearHistory, .homeHistory(_), nil:
                focusedField = .backButton
            default:
                break
            }
        default:
            break
        }
    }
}
