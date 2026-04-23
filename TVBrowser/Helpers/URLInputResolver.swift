import Foundation

enum URLInputResolver {
    static func resolve(_ input: String, searchEngineBaseURL: URL) -> URL? {
        let trimmed = input.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            return nil
        }

        if let candidate = URL(string: trimmed), let scheme = candidate.scheme {
            let normalizedScheme = scheme.lowercased()
            guard ["http", "https"].contains(normalizedScheme), candidate.host != nil else {
                return nil
            }
            return candidate
        }

        if looksLikeDomain(trimmed), let directURL = URL(string: "https://\(trimmed)") {
            return directURL
        }

        return searchURL(for: trimmed, searchEngineBaseURL: searchEngineBaseURL)
    }

    static func looksLikeDomain(_ input: String) -> Bool {
        guard !input.contains(" ") else {
            return false
        }

        let hostPart = input.split(separator: "/", maxSplits: 1).first.map(String.init) ?? input
        guard hostPart.contains(".") else {
            return false
        }

        let pattern = #"^[A-Za-z0-9.-]+\.[A-Za-z]{2,}$"#
        return hostPart.range(of: pattern, options: .regularExpression) != nil
    }

    static func searchURL(for query: String, searchEngineBaseURL: URL) -> URL? {
        guard var components = URLComponents(url: searchEngineBaseURL, resolvingAgainstBaseURL: false) else {
            return nil
        }
        components.queryItems = [URLQueryItem(name: "q", value: query)]
        return components.url
    }
}
