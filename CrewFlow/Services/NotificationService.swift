import UserNotifications
import Foundation

struct NotificationService {
    static func requestPermission() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { _, _ in }
    }

    static func scheduleJobReminder(job: Job, clientName: String) {
        let center = UNUserNotificationCenter.current()
        // Remove old notifications for this job
        center.removePendingNotificationRequests(withIdentifiers: [job.id.uuidString])

        guard job.status == .scheduled else { return }

        let content = UNMutableNotificationContent()
        content.title = "Job in 30 minutes"
        content.body = "\(job.title) with \(clientName)"
        if !job.address.isEmpty { content.body += " at \(job.address)" }
        content.sound = .default

        // Parse start time and schedule 30 min before
        let parts = job.startTime.split(separator: ":").compactMap { Int($0) }
        guard parts.count == 2 else { return }

        var dateComponents = Calendar.current.dateComponents([.year, .month, .day], from: job.scheduledDate)
        dateComponents.hour = parts[0]
        dateComponents.minute = parts[1]

        guard let jobDate = Calendar.current.date(from: dateComponents),
              let reminderDate = Calendar.current.date(byAdding: .minute, value: -30, to: jobDate),
              reminderDate > Date() else { return }

        let triggerComponents = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: reminderDate)
        let trigger = UNCalendarNotificationTrigger(dateMatching: triggerComponents, repeats: false)

        let request = UNNotificationRequest(identifier: job.id.uuidString, content: content, trigger: trigger)
        center.add(request)
    }

    static func scheduleOverdueReminder(invoice: Invoice, clientName: String) {
        guard invoice.status == .sent else { return }

        let content = UNMutableNotificationContent()
        content.title = "Invoice Overdue"
        content.body = "\(invoice.invoiceNumber) for \(clientName) — \(String(format: "$%.2f", invoice.total))"
        content.sound = .default

        let triggerComponents = Calendar.current.dateComponents([.year, .month, .day, .hour], from: invoice.dueDate)
        let trigger = UNCalendarNotificationTrigger(dateMatching: triggerComponents, repeats: false)

        let request = UNNotificationRequest(identifier: "invoice-\(invoice.id.uuidString)", content: content, trigger: trigger)
        UNUserNotificationCenter.current().add(request)
    }
}
