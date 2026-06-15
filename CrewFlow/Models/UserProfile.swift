import Foundation
import SwiftData

@Model
final class UserProfile {
    var username: String
    var displayName: String
    var createdAt: Date
    @Attribute(.externalStorage) var profileImageData: Data?

    init(username: String, displayName: String, createdAt: Date = Date(), profileImageData: Data? = nil) {
        self.username = username
        self.displayName = displayName
        self.createdAt = createdAt
        self.profileImageData = profileImageData
    }
}
