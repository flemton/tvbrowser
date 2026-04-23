import Foundation

struct FavoriteItem: Identifiable, Codable, Equatable {
    let id: UUID
    let title: String
    let urlString: String
    let createdAt: Date

    init(id: UUID = UUID(), title: String, urlString: String, createdAt: Date = Date()) {
        self.id = id
        self.title = title
        self.urlString = urlString
        self.createdAt = createdAt
    }
}
