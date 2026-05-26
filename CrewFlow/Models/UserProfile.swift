import Foundation

struct UserProfile: Codable {
    var username: String
    var displayName: String
    var createdAt: Date
    var profileImageData: Data?

    init(username: String, displayName: String, createdAt: Date = Date(), profileImageData: Data? = nil) {
        self.username = username
        self.displayName = displayName
        self.createdAt = createdAt
        self.profileImageData = profileImageData
    }
}
