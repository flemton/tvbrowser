import Foundation

enum BrowserError: LocalizedError, Identifiable, Equatable {
    case emptyInput
    case invalidURL(String)
    case loadFailed(String)

    var id: String {
        switch self {
        case .emptyInput:
            return "empty-input"
        case let .invalidURL(raw):
            return "invalid-url-\(raw)"
        case let .loadFailed(message):
            return "load-failed-\(message)"
        }
    }

    var errorDescription: String? {
        switch self {
        case .emptyInput:
            return "Enter a website URL or search query."
        case let .invalidURL(raw):
            return "Couldn't open “\(raw)”. Check the URL and try again."
        case let .loadFailed(message):
            return "This page could not be loaded. \(message)"
        }
    }
}
