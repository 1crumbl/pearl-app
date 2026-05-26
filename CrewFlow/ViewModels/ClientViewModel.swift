import Foundation

class ClientViewModel: ObservableObject {
    @Published var clients: [Client] = []
    private let key = "clients"

    init() { load() }

    func load() {
        guard let data = UserDefaults.standard.data(forKey: key),
              let list = try? JSONDecoder().decode([Client].self, from: data) else { return }
        clients = list
    }

    func save() {
        if let data = try? JSONEncoder().encode(clients) {
            UserDefaults.standard.set(data, forKey: key)
        }
    }

    func add(_ client: Client) { clients.append(client); save() }

    func update(_ client: Client) {
        if let i = clients.firstIndex(where: { $0.id == client.id }) { clients[i] = client; save() }
    }

    func delete(_ client: Client) { clients.removeAll { $0.id == client.id }; save() }

    func getById(_ id: UUID) -> Client? { clients.first { $0.id == id } }
}
