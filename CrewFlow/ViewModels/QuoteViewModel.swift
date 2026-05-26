import Foundation

class QuoteViewModel: ObservableObject {
    @Published var quotes: [Quote] = []
    private let key = "quotes"

    init() { load() }

    func load() {
        guard let data = UserDefaults.standard.data(forKey: key),
              let list = try? JSONDecoder().decode([Quote].self, from: data) else { return }
        quotes = list
    }

    func save() {
        if let data = try? JSONEncoder().encode(quotes) {
            UserDefaults.standard.set(data, forKey: key)
        }
    }

    func add(_ quote: Quote) { quotes.append(quote); save() }

    func update(_ quote: Quote) {
        if let i = quotes.firstIndex(where: { $0.id == quote.id }) { quotes[i] = quote; save() }
    }

    func delete(_ quote: Quote) { quotes.removeAll { $0.id == quote.id }; save() }

    func getByClient(_ clientId: UUID) -> [Quote] { quotes.filter { $0.clientId == clientId } }

    func getById(_ id: UUID) -> Quote? { quotes.first { $0.id == id } }
}
