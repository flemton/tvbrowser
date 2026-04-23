import Foundation

final class BrowserPersistence {
    private struct StoredState: Codable {
        var favorites: [FavoriteItem] = []
        var history: [HistoryItem] = []
        var hasSeenFirstRunHelp = false
        var copiedURLField = ""
    }

    private let fileManager: FileManager
    private let storageURL: URL
    private var cachedState: StoredState?
    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()

    init(
        fileManager: FileManager = .default,
        storageURL: URL? = nil
    ) {
        self.fileManager = fileManager

        if let storageURL {
            self.storageURL = storageURL
        } else {
            let appSupport = fileManager.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
                ?? URL(fileURLWithPath: NSTemporaryDirectory(), isDirectory: true)
            let directoryURL = appSupport.appendingPathComponent("TVBrowser", isDirectory: true)
            self.storageURL = directoryURL.appendingPathComponent("browser-state.json", isDirectory: false)
        }
    }

    func loadFavorites() -> [FavoriteItem] {
        loadState().favorites
    }

    func saveFavorites(_ favorites: [FavoriteItem]) {
        var state = loadState()
        state.favorites = favorites
        saveState(state)
    }

    func loadHistory() -> [HistoryItem] {
        loadState().history
    }

    func saveHistory(_ history: [HistoryItem]) {
        var state = loadState()
        state.history = history
        saveState(state)
    }

    func hasSeenFirstRunHelp() -> Bool {
        loadState().hasSeenFirstRunHelp
    }

    func markFirstRunHelpSeen() {
        var state = loadState()
        state.hasSeenFirstRunHelp = true
        saveState(state)
    }

    func loadCopiedURLField() -> String {
        loadState().copiedURLField
    }

    func saveCopiedURLField(_ value: String) {
        var state = loadState()
        state.copiedURLField = value
        saveState(state)
    }

    func clearAll() {
        cachedState = StoredState()
        do {
            if fileManager.fileExists(atPath: storageURL.path) {
                try fileManager.removeItem(at: storageURL)
            }
        } catch {
            // Best effort clear for local beta use.
        }
    }

    private func loadState() -> StoredState {
        if let cachedState {
            return cachedState
        }

        guard let data = try? Data(contentsOf: storageURL),
              let state = try? decoder.decode(StoredState.self, from: data) else {
            let emptyState = StoredState()
            cachedState = emptyState
            return emptyState
        }

        cachedState = state
        return state
    }

    private func saveState(_ state: StoredState) {
        do {
            try ensureDirectory()
            let data = try encoder.encode(state)
            try data.write(to: storageURL, options: .atomic)
            cachedState = state
        } catch {
            // Keep in-memory copy even when disk write fails so the UI remains responsive.
            cachedState = state
        }
    }

    private func ensureDirectory() throws {
        let directoryURL = storageURL.deletingLastPathComponent()
        try fileManager.createDirectory(at: directoryURL, withIntermediateDirectories: true)
    }
}
