import Foundation
import SwiftData

@MainActor
class QuoteViewModel: ObservableObject {
    @Published var quotes: [Quote] = []
    private var modelContext: ModelContext

    init(modelContext: ModelContext) {
        self.modelContext = modelContext
        load()
    }

    func load() {
        let descriptor = FetchDescriptor<Quote>(sortBy: [SortDescriptor(\.createdAt, order: .reverse)])
        quotes = (try? modelContext.fetch(descriptor)) ?? []
    }

    func add(_ quote: Quote) {
        modelContext.insert(quote)
        try? modelContext.save()
        load()
    }

    func update(_ quote: Quote) {
        try? modelContext.save()
        load()
    }

    func delete(_ quote: Quote) {
        modelContext.delete(quote)
        try? modelContext.save()
        load()
    }

    func getByClient(_ clientId: UUID) -> [Quote] { quotes.filter { $0.clientId == clientId } }

    func getById(_ id: UUID) -> Quote? { quotes.first { $0.id == id } }
}
