import Foundation
import SwiftData

enum QuoteStatus: String, Codable, CaseIterable {
    case draft, sent, accepted, declined

    var label: String {
        switch self {
        case .draft: return "Draft"
        case .sent: return "Sent"
        case .accepted: return "Accepted"
        case .declined: return "Declined"
        }
    }
}

@Model
final class Quote {
    var id: UUID
    var clientId: UUID
    var title: String
    var quoteDescription: String
    var address: String
    var items: [InvoiceItem]
    var status: QuoteStatus
    var validUntil: Date
    var notes: String
    var createdAt: Date

    var total: Double { items.reduce(0) { $0 + $1.total } }

    init(id: UUID = UUID(), clientId: UUID, title: String, description: String = "", address: String = "",
         items: [InvoiceItem] = [], status: QuoteStatus = .draft,
         validUntil: Date = Calendar.current.date(byAdding: .day, value: 30, to: Date())!,
         notes: String = "", createdAt: Date = Date()) {
        self.id = id; self.clientId = clientId; self.title = title; self.quoteDescription = description
        self.address = address; self.items = items; self.status = status
        self.validUntil = validUntil; self.notes = notes; self.createdAt = createdAt
    }

    func toJob() -> Job {
        Job(clientId: clientId, title: title, description: quoteDescription, address: address,
            price: total)
    }

    func toInvoice(invoiceNumber: String) -> Invoice {
        Invoice(clientId: clientId, quoteId: id, invoiceNumber: invoiceNumber, items: items)
    }
}
