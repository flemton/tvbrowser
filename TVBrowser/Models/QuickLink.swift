import Foundation

struct QuickLink: Identifiable, Equatable {
    let id: String
    let title: String
    let urlString: String

    init(title: String, urlString: String) {
        self.id = urlString
        self.title = title
        self.urlString = urlString
    }

    static let defaults: [QuickLink] = [
        QuickLink(title: "Google", urlString: "https://www.google.com"),
        QuickLink(title: "YouTube", urlString: "https://www.youtube.com"),
        QuickLink(title: "Wikipedia", urlString: "https://www.wikipedia.org"),
        QuickLink(title: "Reddit", urlString: "https://www.reddit.com")
    ]
}
