import Foundation

enum BrowserPanel: Equatable {
    case pageActions
    case favorites
    case history
}

enum CompanionSurfaceMode: Equatable {
    case welcome
    case handoff
    case offline
}

struct OfflinePageContent: Equatable {
    let title: String
    let subtitle: String
    let body: String
}

@MainActor
final class BrowserStore: ObservableObject {
    @Published var currentURL: URL?
    @Published var displayedTitle: String = "Home"
    @Published var canGoBack = false
    @Published var canGoForward = false
    @Published var isLoading = false
    @Published var estimatedProgress: Double = 0
    @Published var loadingStatusText = ""
    @Published var favorites: [FavoriteItem]
    @Published var history: [HistoryItem]
    @Published var lastError: BrowserError?
    @Published var isShowingHome = true
    @Published var copiedURLField: String
    @Published var activePanel: BrowserPanel?
    @Published var isShowingFirstRunHelp: Bool
    @Published var surfaceMode: CompanionSurfaceMode = .welcome
    @Published var handoffURLString = ""
    @Published var offlineContent: OfflinePageContent?

    let quickLinks = QuickLink.defaults

    private let persistence: BrowserPersistence
    private let searchEngineBaseURL: URL
    private let historyLimit: Int
    private var historyCursorIndex: Int?

    init(
        persistence: BrowserPersistence = BrowserPersistence(),
        searchEngineBaseURL: URL = URL(string: "https://www.google.com/search")!,
        historyLimit: Int = 200
    ) {
        self.persistence = persistence
        self.searchEngineBaseURL = searchEngineBaseURL
        self.historyLimit = historyLimit
        self.favorites = persistence.loadFavorites()
        self.history = Array(persistence.loadHistory().prefix(historyLimit))
        self.copiedURLField = persistence.loadCopiedURLField()
        self.isShowingFirstRunHelp = !persistence.hasSeenFirstRunHelp()
        refreshNavigationAvailability()
    }

    var isCurrentPageFavorite: Bool {
        guard let currentURL else { return false }
        return favorites.contains { $0.urlString == currentURL.absoluteString }
    }

    var isShowingModalOverlay: Bool {
        activePanel != nil || isShowingFirstRunHelp
    }

    func navigate(input: String) {
        let trimmed = input.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            lastError = .emptyInput
            return
        }

        guard let resolvedURL = URLInputResolver.resolve(trimmed, searchEngineBaseURL: searchEngineBaseURL) else {
            lastError = .invalidURL(trimmed)
            return
        }
        navigate(to: resolvedURL)
    }

    func navigate(to url: URL) {
        lastError = nil
        activePanel = nil
        isShowingHome = false
        isLoading = true
        estimatedProgress = 0.35
        loadingStatusText = "Preparing handoff…"
        currentURL = url

        if isOfflineURL(url) {
            surfaceMode = .offline
            offlineContent = makeOfflineContent(for: url)
            displayedTitle = offlineContent?.title ?? "Offline Page"
            handoffURLString = ""
        } else {
            surfaceMode = .handoff
            offlineContent = nil
            displayedTitle = fallbackTitle(for: url)
            handoffURLString = url.absoluteString
            copiedURLField = handoffURLString
            persistence.saveCopiedURLField(copiedURLField)
        }

        appendHistoryIfNeeded(url: url, title: displayedTitle)
        isLoading = false
        estimatedProgress = 1
        loadingStatusText = surfaceMode == .handoff ? "Ready to continue on your other device." : "Offline page ready."
    }

    func openQuickLink(_ quickLink: QuickLink) {
        guard let url = URL(string: quickLink.urlString) else {
            lastError = .invalidURL(quickLink.urlString)
            return
        }
        navigate(to: url)
    }

    func openFavorite(_ favorite: FavoriteItem) {
        guard let url = URL(string: favorite.urlString) else {
            lastError = .invalidURL(favorite.urlString)
            return
        }
        activePanel = nil
        navigate(to: url)
    }

    func openHistoryItem(_ item: HistoryItem) {
        guard let url = URL(string: item.urlString) else {
            lastError = .invalidURL(item.urlString)
            return
        }
        activePanel = nil
        navigate(to: url)
    }

    func openLocalMockPage() {
        guard let url = URL(string: "https://local.mock/home") else {
            lastError = .invalidURL("https://local.mock/home")
            return
        }
        navigate(to: url)
    }

    func goBack() {
        guard let cursor = historyCursorIndex else { return }
        let next = cursor + 1
        guard history.indices.contains(next) else { return }
        historyCursorIndex = next
        applyHistoryItem(history[next])
    }

    func goForward() {
        guard let cursor = historyCursorIndex else { return }
        let next = cursor - 1
        guard history.indices.contains(next) else { return }
        historyCursorIndex = next
        applyHistoryItem(history[next])
    }

    func refresh() {
        guard currentURL != nil else {
            lastError = .invalidURL("No page selected")
            return
        }
        isLoading = true
        estimatedProgress = 0.2
        loadingStatusText = "Refreshing state…"
        isLoading = false
        estimatedProgress = 1
        loadingStatusText = surfaceMode == .handoff ? "Ready to continue on your other device." : "Offline page ready."
    }

    func goHome() {
        activePanel = nil
        isShowingHome = true
        currentURL = nil
        displayedTitle = "Home"
        isLoading = false
        estimatedProgress = 0
        loadingStatusText = ""
        lastError = nil
        handoffURLString = ""
        offlineContent = nil
        surfaceMode = .welcome
        historyCursorIndex = nil
        refreshNavigationAvailability()
    }

    func presentPageActions() { activePanel = .pageActions }
    func presentFavoritesScreen() { activePanel = .favorites }
    func presentHistoryScreen() { activePanel = .history }
    func dismissPanel() { activePanel = nil }

    func dismissAllOverlays() {
        activePanel = nil
        if isShowingFirstRunHelp { dismissFirstRunHelp() }
    }

    func dismissFirstRunHelp() {
        isShowingFirstRunHelp = false
        persistence.markFirstRunHelpSeen()
    }

    func copyCurrentURLToLocalField() {
        copiedURLField = currentURL?.absoluteString ?? handoffURLString
        persistence.saveCopiedURLField(copiedURLField)
    }

    func clearCopiedURLField() {
        copiedURLField = ""
        persistence.saveCopiedURLField("")
    }

    func showCurrentAsHandoff() {
        guard let url = currentURL else {
            lastError = .invalidURL("No current page")
            return
        }
        surfaceMode = .handoff
        handoffURLString = url.absoluteString
        offlineContent = nil
        loadingStatusText = "Ready to continue on your other device."
    }

    func toggleFavoriteForCurrentPage() {
        guard let currentURL else {
            lastError = .invalidURL("No current page")
            return
        }
        let key = currentURL.absoluteString
        if let existingIndex = favorites.firstIndex(where: { $0.urlString == key }) {
            favorites.remove(at: existingIndex)
        } else {
            let title = displayedTitle.isEmpty ? fallbackTitle(for: currentURL) : displayedTitle
            favorites.insert(FavoriteItem(title: title, urlString: key), at: 0)
        }
        persistence.saveFavorites(favorites)
    }

    func toggleFavorite() {
        toggleFavoriteForCurrentPage()
    }

    func clearHistory() {
        history.removeAll()
        persistence.saveHistory(history)
        historyCursorIndex = nil
        refreshNavigationAvailability()
    }

    func clearError() {
        lastError = nil
    }

    func recordHistoryVisit(url: URL, title: String?) {
        appendHistoryIfNeeded(url: url, title: title)
    }

    private func applyHistoryItem(_ item: HistoryItem) {
        guard let url = URL(string: item.urlString) else { return }
        currentURL = url
        displayedTitle = item.title
        isShowingHome = false
        if isOfflineURL(url) {
            surfaceMode = .offline
            offlineContent = makeOfflineContent(for: url)
            handoffURLString = ""
            loadingStatusText = "Offline page ready."
        } else {
            surfaceMode = .handoff
            offlineContent = nil
            handoffURLString = item.urlString
            loadingStatusText = "Ready to continue on your other device."
        }
        refreshNavigationAvailability()
    }

    private func appendHistoryIfNeeded(url: URL?, title: String?) {
        guard let url else { return }
        let absoluteString = url.absoluteString
        if history.first?.urlString == absoluteString {
            historyCursorIndex = 0
            refreshNavigationAvailability()
            return
        }

        let entryTitle: String
        if let title, !title.isEmpty {
            entryTitle = title
        } else {
            entryTitle = fallbackTitle(for: url)
        }
        history.insert(HistoryItem(title: entryTitle, urlString: absoluteString), at: 0)
        if history.count > historyLimit {
            history = Array(history.prefix(historyLimit))
        }
        persistence.saveHistory(history)
        historyCursorIndex = 0
        refreshNavigationAvailability()
    }

    private func refreshNavigationAvailability() {
        guard let cursor = historyCursorIndex else {
            canGoBack = false
            canGoForward = false
            return
        }
        canGoBack = history.indices.contains(cursor + 1)
        canGoForward = cursor > 0 && history.indices.contains(cursor - 1)
    }

    private func fallbackTitle(for url: URL?) -> String {
        if let host = url?.host, !host.isEmpty { return host }
        return url?.absoluteString ?? "Home"
    }

    private func isOfflineURL(_ url: URL) -> Bool {
        url.host == "local.mock"
    }

    private func makeOfflineContent(for _: URL) -> OfflinePageContent {
        OfflinePageContent(
            title: "Local Test Page",
            subtitle: "Bundled Offline Content",
            body: "This app is a TV web companion, so external pages are handed off to iPhone, iPad, or Mac. You can still open bundled offline pages here for smoke testing and UI validation."
        )
    }
}
