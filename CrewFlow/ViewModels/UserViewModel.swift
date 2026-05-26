import Foundation
import UIKit

class UserViewModel: ObservableObject {
    @Published var profile: UserProfile?

    private let key = "user_profile"

    var isOnboarded: Bool { profile != nil }
    var displayName: String { profile?.displayName ?? "" }
    var username: String { profile?.username ?? "" }
    var createdAt: Date? { profile?.createdAt }

    var profileImage: UIImage? {
        guard let data = profile?.profileImageData else { return nil }
        return UIImage(data: data)
    }

    init() {
        if let data = UserDefaults.standard.data(forKey: key),
           let p = try? JSONDecoder().decode(UserProfile.self, from: data) {
            profile = p
        }
    }

    func save(_ profile: UserProfile) {
        self.profile = profile
        if let data = try? JSONEncoder().encode(profile) {
            UserDefaults.standard.set(data, forKey: key)
        }
    }

    func updateDisplayName(_ name: String) {
        profile?.displayName = name
        if let p = profile { save(p) }
    }

    func updateProfileImage(_ image: UIImage) {
        profile?.profileImageData = image.jpegData(compressionQuality: 0.7)
        if let p = profile { save(p) }
    }

    func logout() {
        profile = nil
        UserDefaults.standard.removeObject(forKey: key)
    }

    func deleteAccount() {
        if let u = profile?.username { KeychainService.delete(for: u) }
        profile = nil
        let domain = Bundle.main.bundleIdentifier!
        UserDefaults.standard.removePersistentDomain(forName: domain)
        UserDefaults.standard.synchronize()
    }
}
