import Foundation
import SwiftData

enum JobStatus: String, Codable, CaseIterable {
    case scheduled, inProgress, completed, cancelled

    var label: String {
        switch self {
        case .scheduled: return "Scheduled"
        case .inProgress: return "In Progress"
        case .completed: return "Completed"
        case .cancelled: return "Cancelled"
        }
    }
}

enum RecurrenceFrequency: String, Codable, CaseIterable {
    case daily, weekly, biweekly, monthly

    var label: String {
        switch self {
        case .daily: return "Daily"
        case .weekly: return "Weekly"
        case .biweekly: return "Every 2 Weeks"
        case .monthly: return "Monthly"
        }
    }
}

struct Recurrence: Codable {
    var frequency: RecurrenceFrequency
    var endDate: Date?
}

struct Expense: Identifiable, Codable {
    var id: UUID = UUID()
    var description: String
    var amount: Double
    var receiptPhotoData: Data?
    var date: Date

    init(description: String = "", amount: Double = 0, receiptPhotoData: Data? = nil, date: Date = Date()) {
        self.description = description; self.amount = amount
        self.receiptPhotoData = receiptPhotoData; self.date = date
    }
}

@Model
final class Job {
    var id: UUID
    var clientId: UUID
    var title: String
    var jobDescription: String
    var address: String
    var scheduledDate: Date
    var startTime: String
    var endTime: String
    var price: Double
    var status: JobStatus
    var isPaid: Bool
    var notes: String
    var createdAt: Date

    var recurrence: Recurrence?
    var parentJobId: UUID?
    @Attribute(.externalStorage) var photos: [Data]
    var expenses: [Expense]
    @Attribute(.externalStorage) var voiceNotes: [Data]

    var totalExpenses: Double { expenses.reduce(0) { $0 + $1.amount } }
    var profit: Double { price - totalExpenses }

    init(id: UUID = UUID(), clientId: UUID, title: String, description: String = "", address: String = "",
         scheduledDate: Date = Date(), startTime: String = "09:00", endTime: String = "10:00",
         price: Double = 0, status: JobStatus = .scheduled, isPaid: Bool = false, notes: String = "",
         createdAt: Date = Date(), recurrence: Recurrence? = nil, parentJobId: UUID? = nil,
         photos: [Data] = [], expenses: [Expense] = [], voiceNotes: [Data] = []) {
        self.id = id; self.clientId = clientId; self.title = title; self.jobDescription = description
        self.address = address; self.scheduledDate = scheduledDate; self.startTime = startTime
        self.endTime = endTime; self.price = price; self.status = status; self.isPaid = isPaid
        self.notes = notes; self.createdAt = createdAt; self.recurrence = recurrence
        self.parentJobId = parentJobId; self.photos = photos; self.expenses = expenses
        self.voiceNotes = voiceNotes
    }
}
