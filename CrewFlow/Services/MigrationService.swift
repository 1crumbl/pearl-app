import Foundation
import SwiftData

struct MigrationService {
    private static let migrationKey = "has_migrated_to_swiftdata"

    static func migrateFromUserDefaults(context: ModelContext) {
        guard !UserDefaults.standard.bool(forKey: migrationKey) else { return }

        let decoder = JSONDecoder()

        // Migrate UserProfile
        if let data = UserDefaults.standard.data(forKey: "user_profile"),
           let legacy = try? decoder.decode(LegacyUserProfile.self, from: data) {
            context.insert(UserProfile(username: legacy.username, displayName: legacy.displayName,
                                       createdAt: legacy.createdAt, profileImageData: legacy.profileImageData))
        }

        // Migrate Clients
        if let data = UserDefaults.standard.data(forKey: "clients"),
           let list = try? decoder.decode([LegacyClient].self, from: data) {
            for lc in list {
                context.insert(Client(id: lc.id, name: lc.name, phone: lc.phone, email: lc.email,
                                       address: lc.address, notes: lc.notes, createdAt: lc.createdAt))
            }
        }

        // Migrate Jobs
        if let data = UserDefaults.standard.data(forKey: "jobs"),
           let list = try? decoder.decode([LegacyJob].self, from: data) {
            for lj in list {
                let rec: Recurrence? = lj.recurrence.map { Recurrence(frequency: $0.frequency, endDate: $0.endDate) }
                let expenses = lj.expenses.map { Expense(description: $0.description, amount: $0.amount,
                                                          receiptPhotoData: $0.receiptPhotoData, date: $0.date) }
                context.insert(Job(id: lj.id, clientId: lj.clientId, title: lj.title, description: lj.description,
                                    address: lj.address, scheduledDate: lj.scheduledDate, startTime: lj.startTime,
                                    endTime: lj.endTime, price: lj.price, status: lj.status, isPaid: lj.isPaid,
                                    notes: lj.notes, createdAt: lj.createdAt, recurrence: rec,
                                    parentJobId: lj.parentJobId, photos: lj.photos, expenses: expenses,
                                    voiceNotes: lj.voiceNotes))
            }
        }

        // Migrate Invoices
        if let data = UserDefaults.standard.data(forKey: "invoices"),
           let list = try? decoder.decode([LegacyInvoice].self, from: data) {
            for li in list {
                let items = li.items.map { InvoiceItem(description: $0.description, quantity: $0.quantity, unitPrice: $0.unitPrice) }
                context.insert(Invoice(id: li.id, clientId: li.clientId, jobId: li.jobId, quoteId: li.quoteId,
                                        invoiceNumber: li.invoiceNumber, items: items, status: li.status,
                                        issueDate: li.issueDate, dueDate: li.dueDate, notes: li.notes,
                                        createdAt: li.createdAt, paymentMethod: li.paymentMethod,
                                        paidAmount: li.paidAmount, paidDate: li.paidDate))
            }
        }

        // Migrate Quotes
        if let data = UserDefaults.standard.data(forKey: "quotes"),
           let list = try? decoder.decode([LegacyQuote].self, from: data) {
            for lq in list {
                let items = lq.items.map { InvoiceItem(description: $0.description, quantity: $0.quantity, unitPrice: $0.unitPrice) }
                context.insert(Quote(clientId: lq.clientId, title: lq.title, description: lq.description,
                                      address: lq.address, items: items, status: lq.status,
                                      validUntil: lq.validUntil, notes: lq.notes, createdAt: lq.createdAt))
            }
        }

        try? context.save()
        UserDefaults.standard.set(true, forKey: migrationKey)
    }
}

// MARK: - Legacy Codable structs for migration

private struct LegacyUserProfile: Codable {
    var username: String
    var displayName: String
    var createdAt: Date
    var profileImageData: Data?
}

private struct LegacyClient: Codable {
    var id: UUID
    var name: String
    var phone: String
    var email: String
    var address: String
    var notes: String
    var createdAt: Date
}

private struct LegacyRecurrence: Codable {
    var frequency: RecurrenceFrequency
    var endDate: Date?
}

private struct LegacyExpense: Codable {
    var id: UUID
    var description: String
    var amount: Double
    var receiptPhotoData: Data?
    var date: Date
}

private struct LegacyJob: Codable {
    var id: UUID
    var clientId: UUID
    var title: String
    var description: String
    var address: String
    var scheduledDate: Date
    var startTime: String
    var endTime: String
    var price: Double
    var status: JobStatus
    var isPaid: Bool
    var notes: String
    var createdAt: Date
    var recurrence: LegacyRecurrence?
    var parentJobId: UUID?
    var photos: [Data]
    var expenses: [LegacyExpense]
    var voiceNotes: [Data]
}

private struct LegacyInvoiceItem: Codable {
    var id: UUID
    var description: String
    var quantity: Double
    var unitPrice: Double
}

private struct LegacyInvoice: Codable {
    var id: UUID
    var clientId: UUID
    var jobId: UUID?
    var quoteId: UUID?
    var invoiceNumber: String
    var items: [LegacyInvoiceItem]
    var status: InvoiceStatus
    var issueDate: Date
    var dueDate: Date
    var notes: String
    var createdAt: Date
    var paymentMethod: PaymentMethod?
    var paidAmount: Double
    var paidDate: Date?
}

private struct LegacyQuote: Codable {
    var id: UUID
    var clientId: UUID
    var title: String
    var description: String
    var address: String
    var items: [LegacyInvoiceItem]
    var status: QuoteStatus
    var validUntil: Date
    var notes: String
    var createdAt: Date
}
