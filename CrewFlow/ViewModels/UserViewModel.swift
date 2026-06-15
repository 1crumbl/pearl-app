import Foundation
import UIKit
import SwiftData

@MainActor
class UserViewModel: ObservableObject {
    @Published var profile: UserProfile?
    private var modelContext: ModelContext

    var isOnboarded: Bool { profile != nil }
    var displayName: String { profile?.displayName ?? "" }
    var username: String { profile?.username ?? "" }
    var createdAt: Date? { profile?.createdAt }

    var profileImage: UIImage? {
        guard let data = profile?.profileImageData else { return nil }
        return UIImage(data: data)
    }

    init(modelContext: ModelContext) {
        self.modelContext = modelContext
        let descriptor = FetchDescriptor<UserProfile>()
        profile = try? modelContext.fetch(descriptor).first
    }

    func save(_ profile: UserProfile) {
        if self.profile == nil {
            modelContext.insert(profile)
        }
        self.profile = profile
        try? modelContext.save()
    }

    func updateDisplayName(_ name: String) {
        profile?.displayName = name
        try? modelContext.save()
    }

    func updateProfileImage(_ image: UIImage) {
        profile?.profileImageData = image.jpegData(compressionQuality: 0.7)
        try? modelContext.save()
    }

    func logout() {
        if let p = profile {
            modelContext.delete(p)
        }
        try? modelContext.save()
        profile = nil
    }

    func deleteAccount() {
        if let u = profile?.username { KeychainService.delete(for: u) }
        if let p = profile { modelContext.delete(p) }
        try? modelContext.delete(model: Client.self)
        try? modelContext.delete(model: Job.self)
        try? modelContext.delete(model: Invoice.self)
        try? modelContext.delete(model: Quote.self)
        try? modelContext.save()
        profile = nil
        // Clean up remaining UserDefaults keys
        let domain = Bundle.main.bundleIdentifier!
        UserDefaults.standard.removePersistentDomain(forName: domain)
        UserDefaults.standard.synchronize()
    }
}
