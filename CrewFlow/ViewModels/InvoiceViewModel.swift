import Foundation
import SwiftData
import UserNotifications

@MainActor
class InvoiceViewModel: ObservableObject {
    @Published var invoices: [Invoice] = []
    private var modelContext: ModelContext

    init(modelContext: ModelContext) {
        self.modelContext = modelContext
        load()
        markOverdueInvoices()
    }

    func load() {
        let descriptor = FetchDescriptor<Invoice>(sortBy: [SortDescriptor(\.createdAt, order: .reverse)])
        invoices = (try? modelContext.fetch(descriptor)) ?? []
    }

    func markOverdueInvoices() {
        let now = Date()
        var changed = false
        for invoice in invoices {
            if invoice.status == .sent && invoice.dueDate < now {
                invoice.status = .overdue
                changed = true
            }
        }
        if changed {
            try? modelContext.save()
            load()
        }
    }

    func add(_ invoice: Invoice, clientName: String = "") {
        modelContext.insert(invoice)
        try? modelContext.save()
        load()
        if invoice.status == .sent {
            NotificationService.scheduleOverdueReminder(invoice: invoice, clientName: clientName)
        }
    }

    func update(_ invoice: Invoice, clientName: String = "") {
        try? modelContext.save()
        load()
        if invoice.status == .sent {
            NotificationService.scheduleOverdueReminder(invoice: invoice, clientName: clientName)
        } else {
            UNUserNotificationCenter.current().removePendingNotificationRequests(
                withIdentifiers: ["invoice-\(invoice.id.uuidString)"])
        }
    }

    func delete(_ invoice: Invoice) {
        modelContext.delete(invoice)
        try? modelContext.save()
        load()
    }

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
