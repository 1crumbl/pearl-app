import Foundation
import SwiftData

@MainActor
class ClientViewModel: ObservableObject {
    @Published var clients: [Client] = []
    private var modelContext: ModelContext

    init(modelContext: ModelContext) {
        self.modelContext = modelContext
        load()
    }

    func load() {
        let descriptor = FetchDescriptor<Client>(sortBy: [SortDescriptor(\.name)])
        clients = (try? modelContext.fetch(descriptor)) ?? []
    }

    func add(_ client: Client) {
        modelContext.insert(client)
        try? modelContext.save()
        load()
    }

    func update(_ client: Client) {
        try? modelContext.save()
        load()
    }

    func delete(_ client: Client) {
        modelContext.delete(client)
        try? modelContext.save()
        load()
    }

    func getById(_ id: UUID) -> Client? { clients.first { $0.id == id } }
}
