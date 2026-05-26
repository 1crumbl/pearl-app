import SwiftUI

struct ClientDetailView: View {
    let client: Client
    @EnvironmentObject var jobVM: JobViewModel
    @EnvironmentObject var invoiceVM: InvoiceViewModel
    @State private var showEdit = false
    @State private var showUnavailable = false

    var body: some View {
        List {
            // Quick actions
            Section {
                HStack(spacing: 0) {
                    if !client.phone.isEmpty {
                        actionButton("phone.fill", "Call") { openURL("tel:\(client.phone)") }
                        actionButton("message.fill", "Text") { openURL("sms:\(client.phone)") }
                    }
                    if !client.email.isEmpty {
                        actionButton("envelope.fill", "Email") { openURL("mailto:\(client.email)") }
                    }
                    if !client.address.isEmpty {
                        actionButton("map.fill", "Directions") {
                            let encoded = client.address.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
                            openURL("maps://?daddr=\(encoded)")
                        }
                    }
                }
            }

            Section {
                if !client.phone.isEmpty { Label(client.phone, systemImage: "phone").font(.subheadline) }
                if !client.email.isEmpty { Label(client.email, systemImage: "envelope").font(.subheadline) }
                if !client.address.isEmpty { Label(client.address, systemImage: "location").font(.subheadline) }
                if !client.notes.isEmpty { Text(client.notes).foregroundStyle(.secondary).font(.subheadline) }
            }

            let jobs = jobVM.getByClient(client.id).sorted { $0.scheduledDate > $1.scheduledDate }
            if !jobs.isEmpty {
                Section("Jobs (\(jobs.count))") {
                    ForEach(jobs) { job in
                        NavigationLink { JobDetailView(job: job) } label: {
                            HStack {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(job.title)
                                    Text(job.scheduledDate.formatted(.dateTime.month(.abbreviated).day().year()))
                                        .font(.caption).foregroundStyle(.secondary)
                                }
                                Spacer()
                                StatusBadgeView(text: job.status.label, color: jobColor(job.status))
                            }
                        }
                    }
                }
            }

            let invoices = invoiceVM.getByClient(client.id).sorted { $0.createdAt > $1.createdAt }
            if !invoices.isEmpty {
                Section("Invoices (\(invoices.count))") {
                    ForEach(invoices) { inv in
                        NavigationLink { InvoiceDetailView(invoice: inv) } label: {
                            HStack {
                                Text(inv.invoiceNumber)
                                Spacer()
                                Text(String(format: "$%.2f", inv.total)).foregroundStyle(.secondary)
                                StatusBadgeView(text: inv.status.label, color: invoiceColor(inv.status))
                            }
                        }
                    }
                }
            }
        }
        .navigationTitle(client.name)
        .toolbar { Button("Edit") { showEdit = true } }
        .sheet(isPresented: $showEdit) { NavigationStack { ClientFormView(client: client) } }
        .alert("Not Available", isPresented: $showUnavailable) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("This action isn't available on the simulator. It will work on a real device.")
        }
    }

    func actionButton(_ icon: String, _ label: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Image(systemName: icon).font(.system(size: 20))
                Text(label).font(.caption2)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 8)
        }
    }

    func openURL(_ string: String) {
        guard let url = URL(string: string) else { return }
        if UIApplication.shared.canOpenURL(url) {
            UIApplication.shared.open(url)
        } else {
            showUnavailable = true
        }
    }

    func jobColor(_ status: JobStatus) -> Color {
        switch status {
        case .scheduled: return .blue; case .inProgress: return Color(hex: "3478F6")
        case .completed: return .green; case .cancelled: return .gray
        }
    }

    func invoiceColor(_ status: InvoiceStatus) -> Color {
        switch status {
        case .draft: return .gray; case .sent: return .blue; case .paid: return .green; case .overdue: return .red
        }
    }
}
