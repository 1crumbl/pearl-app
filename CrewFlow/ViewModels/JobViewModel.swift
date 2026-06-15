import Foundation
import SwiftData

@MainActor
class JobViewModel: ObservableObject {
    @Published var jobs: [Job] = []
    private var modelContext: ModelContext

    init(modelContext: ModelContext) {
        self.modelContext = modelContext
        load()
        generateRecurringJobs()
    }

    func load() {
        let descriptor = FetchDescriptor<Job>(sortBy: [SortDescriptor(\.scheduledDate)])
        jobs = (try? modelContext.fetch(descriptor)) ?? []
    }

    func add(_ job: Job, clientName: String = "") {
        modelContext.insert(job)
        try? modelContext.save()
        load()
        generateRecurringJobs()
        NotificationService.scheduleJobReminder(job: job, clientName: clientName)
    }

    func update(_ job: Job, clientName: String = "") {
        try? modelContext.save()
        load()
        generateRecurringJobs()
        if !clientName.isEmpty {
            NotificationService.scheduleJobReminder(job: job, clientName: clientName)
        }
    }

    func delete(_ job: Job) {
        modelContext.delete(job)
        try? modelContext.save()
        load()
    }

    func getById(_ id: UUID) -> Job? { jobs.first { $0.id == id } }
    func getByClient(_ clientId: UUID) -> [Job] { jobs.filter { $0.clientId == clientId } }

    func getByDate(_ date: Date) -> [Job] {
        jobs.filter { Calendar.current.isDate($0.scheduledDate, inSameDayAs: date) }
    }

    func getByStatus(_ status: JobStatus) -> [Job] { jobs.filter { $0.status == status } }

    var todayJobs: [Job] { getByDate(Date()) }
    var completedToday: Int { todayJobs.filter { $0.status == .completed }.count }

    // Stats
    func earnings(in range: ClosedRange<Date>) -> Double {
        jobs.filter { $0.status == .completed && range.contains($0.scheduledDate) }
            .reduce(0) { $0 + $1.price }
    }

    func totalExpenses(in range: ClosedRange<Date>) -> Double {
        jobs.filter { range.contains($0.scheduledDate) }
            .reduce(0) { $0 + $1.totalExpenses }
    }

    func jobsCompleted(in range: ClosedRange<Date>) -> Int {
        jobs.filter { $0.status == .completed && range.contains($0.scheduledDate) }.count
    }

    var thisWeekRange: ClosedRange<Date> {
        let cal = Calendar.current
        let start = cal.dateInterval(of: .weekOfYear, for: Date())!.start
        let end = cal.date(byAdding: .day, value: 7, to: start)!
        return start...end
    }

    var thisMonthRange: ClosedRange<Date> {
        let cal = Calendar.current
        let start = cal.dateInterval(of: .month, for: Date())!.start
        let end = cal.dateInterval(of: .month, for: Date())!.end
        return start...end
    }

    // Recurring jobs
    func generateRecurringJobs() {
        let recurring = jobs.filter { $0.recurrence != nil && $0.parentJobId == nil }
        let cal = Calendar.current
        let today = cal.startOfDay(for: Date())
        let lookAhead = cal.date(byAdding: .day, value: 365, to: today)!

        for parent in recurring {
            guard let rec = parent.recurrence else { continue }
            if let endDate = rec.endDate, endDate < today { continue }

            var nextDate = parent.scheduledDate
            while nextDate <= lookAhead {
                switch rec.frequency {
                case .daily: nextDate = cal.date(byAdding: .day, value: 1, to: nextDate)!
                case .weekly: nextDate = cal.date(byAdding: .weekOfYear, value: 1, to: nextDate)!
                case .biweekly: nextDate = cal.date(byAdding: .weekOfYear, value: 2, to: nextDate)!
                case .monthly: nextDate = cal.date(byAdding: .month, value: 1, to: nextDate)!
                }

                if nextDate < today { continue }
                if let endDate = rec.endDate, nextDate > endDate { break }

                let alreadyExists = jobs.contains { $0.parentJobId == parent.id && cal.isDate($0.scheduledDate, inSameDayAs: nextDate) }
                if !alreadyExists {
                    let child = Job(clientId: parent.clientId, title: parent.title,
                                    description: parent.jobDescription, address: parent.address,
                                    scheduledDate: nextDate, startTime: parent.startTime,
                                    endTime: parent.endTime, price: parent.price,
                                    notes: parent.notes, parentJobId: parent.id)
                    modelContext.insert(child)
                }
            }
        }
        try? modelContext.save()
        // Reload to include newly generated jobs
        let descriptor = FetchDescriptor<Job>(sortBy: [SortDescriptor(\.scheduledDate)])
        jobs = (try? modelContext.fetch(descriptor)) ?? []
    }
}
