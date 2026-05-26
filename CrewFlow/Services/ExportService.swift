import Foundation

struct ExportService {
    static func jobsCSV(_ jobs: [Job], clients: [Client]) -> String {
        var csv = "Title,Client,Date,Start,End,Status,Price,Paid,Address,Expenses\n"
        for job in jobs {
            let clientName = clients.first { $0.id == job.clientId }?.name ?? "Unknown"
            let df = DateFormatter()
            df.dateStyle = .short
            let date = df.string(from: job.scheduledDate)
            let row = "\"\(job.title)\",\"\(clientName)\",\"\(date)\",\"\(job.startTime)\",\"\(job.endTime)\",\"\(job.status.label)\",\(job.price),\(job.isPaid),\"\(job.address)\",\(job.totalExpenses)"
            csv += row + "\n"
        }
        return csv
    }

    static func invoicesCSV(_ invoices: [Invoice], clients: [Client]) -> String {
        var csv = "Invoice #,Client,Total,Paid Amount,Status,Issue Date,Due Date\n"
        let df = DateFormatter()
        df.dateStyle = .short
        for inv in invoices {
            let clientName = clients.first { $0.id == inv.clientId }?.name ?? "Unknown"
            let row = "\"\(inv.invoiceNumber)\",\"\(clientName)\",\(inv.total),\(inv.paidAmount),\"\(inv.status.label)\",\"\(df.string(from: inv.issueDate))\",\"\(df.string(from: inv.dueDate))\""
            csv += row + "\n"
        }
        return csv
    }

    static func clientsCSV(_ clients: [Client]) -> String {
        var csv = "Name,Phone,Email,Address,Created\n"
        let df = DateFormatter()
        df.dateStyle = .short
        for c in clients {
            csv += "\"\(c.name)\",\"\(c.phone)\",\"\(c.email)\",\"\(c.address)\",\"\(df.string(from: c.createdAt))\"\n"
        }
        return csv
    }

    static func writeToFile(_ content: String, filename: String) -> URL? {
        guard let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first else { return nil }
        let url = docs.appendingPathComponent(filename)
        do {
            try content.write(to: url, atomically: true, encoding: .utf8)
            return url
        } catch {
            return nil
        }
    }
}
