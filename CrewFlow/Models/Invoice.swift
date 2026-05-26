import Foundation

enum InvoiceStatus: String, Codable, CaseIterable {
    case draft, sent, paid, overdue

    var label: String {
        switch self {
        case .draft: return "Draft"
        case .sent: return "Sent"
        case .paid: return "Paid"
        case .overdue: return "Overdue"
        }
    }
}

enum PaymentMethod: String, Codable, CaseIterable {
    case cash, bankTransfer, card, cheque, other

    var label: String {
        switch self {
        case .cash: return "Cash"
        case .bankTransfer: return "Bank Transfer"
        case .card: return "Card"
        case .cheque: return "Cheque"
        case .other: return "Other"
        }
    }
}

struct InvoiceItem: Identifiable, Codable {
    var id: UUID = UUID()
    var description: String
    var quantity: Double
    var unitPrice: Double

    var total: Double { quantity * unitPrice }

    init(description: String = "", quantity: Double = 1, unitPrice: Double = 0) {
        self.description = description; self.quantity = quantity; self.unitPrice = unitPrice
    }
}

struct Invoice: Identifiable, Codable {
    var id: UUID
    var clientId: UUID
    var jobId: UUID?
    var quoteId: UUID?
    var invoiceNumber: String
    var items: [InvoiceItem]
    var status: InvoiceStatus
    var issueDate: Date
    var dueDate: Date
    var notes: String
    var createdAt: Date

    // Payment tracking
    var paymentMethod: PaymentMethod?
    var paidAmount: Double
    var paidDate: Date?

    var total: Double { items.reduce(0) { $0 + $1.total } }
    var remainingBalance: Double { total - paidAmount }
    var isFullyPaid: Bool { paidAmount >= total }

    init(id: UUID = UUID(), clientId: UUID, jobId: UUID? = nil, quoteId: UUID? = nil, invoiceNumber: String,
         items: [InvoiceItem] = [], status: InvoiceStatus = .draft,
         issueDate: Date = Date(), dueDate: Date = Calendar.current.date(byAdding: .day, value: 30, to: Date())!,
         notes: String = "", createdAt: Date = Date(),
         paymentMethod: PaymentMethod? = nil, paidAmount: Double = 0, paidDate: Date? = nil) {
        self.id = id; self.clientId = clientId; self.jobId = jobId; self.quoteId = quoteId
        self.invoiceNumber = invoiceNumber; self.items = items; self.status = status
        self.issueDate = issueDate; self.dueDate = dueDate; self.notes = notes
        self.createdAt = createdAt; self.paymentMethod = paymentMethod
        self.paidAmount = paidAmount; self.paidDate = paidDate
    }
}
