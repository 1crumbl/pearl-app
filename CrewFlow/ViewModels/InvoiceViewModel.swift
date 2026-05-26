import Foundation

class InvoiceViewModel: ObservableObject {
    @Published var invoices: [Invoice] = []
    private let key = "invoices"

    init() { load() }

    func load() {
        guard let data = UserDefaults.standard.data(forKey: key),
              let list = try? JSONDecoder().decode([Invoice].self, from: data) else { return }
        invoices = list
    }

    func save() {
        if let data = try? JSONEncoder().encode(invoices) {
            UserDefaults.standard.set(data, forKey: key)
        }
    }

    func add(_ invoice: Invoice) { invoices.append(invoice); save() }

    func update(_ invoice: Invoice) {
        if let i = invoices.firstIndex(where: { $0.id == invoice.id }) { invoices[i] = invoice; save() }
    }

    func delete(_ invoice: Invoice) { invoices.removeAll { $0.id == invoice.id }; save() }

    func getByClient(_ clientId: UUID) -> [Invoice] { invoices.filter { $0.clientId == clientId } }

    var nextInvoiceNumber: String {
        if invoices.isEmpty { return "INV-001" }
        let nums = invoices.compactMap { Int($0.invoiceNumber.replacingOccurrences(of: "INV-", with: "")) }
        let next = (nums.max() ?? 0) + 1
        return "INV-\(String(format: "%03d", next))"
    }

    var unpaidTotal: Double {
        invoices.filter { $0.status != .paid }.reduce(0) { $0 + $1.total }
    }
}
