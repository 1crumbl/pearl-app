import SwiftUI
import PhotosUI

struct JobDetailView: View {
    let job: Job
    @EnvironmentObject var jobVM: JobViewModel
    @EnvironmentObject var clientVM: ClientViewModel
    @EnvironmentObject var invoiceVM: InvoiceViewModel
    @State private var showEdit = false
    @State private var selectedPhoto: PhotosPickerItem?
    @State private var showExpenseForm = false
    @State private var newExpenseDesc = ""
    @State private var newExpenseAmount = ""
    @State private var showUnavailable = false

    private var client: Client? { clientVM.getById(job.clientId) }

    var body: some View {
        List {
            // Quick Actions
            if let c = client {
                Section {
                    HStack(spacing: 0) {
                        if !c.phone.isEmpty {
                            actionButton("phone.fill", "Call") { openURL("tel:\(c.phone)") }
                            actionButton("message.fill", "Text") { openURL("sms:\(c.phone)") }
                        }
                        if !c.email.isEmpty {
                            actionButton("envelope.fill", "Email") { openURL("mailto:\(c.email)") }
                        }
                        if !job.address.isEmpty {
                            actionButton("map.fill", "Directions") {
                                let encoded = job.address.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
                                openURL("maps://?daddr=\(encoded)")
                            }
                        }
                    }
                }
            }

            Section {
                HStack {
                    StatusBadgeView(text: job.status.label, color: statusColor)
                    if job.isPaid { StatusBadgeView(text: "Paid", color: .green) }
                    if job.recurrence != nil {
                        StatusBadgeView(text: "Recurring", color: .purple)
                    }
                }

                row("Client", client?.name ?? "Unknown")
                row("Date", job.scheduledDate.formatted(.dateTime.weekday(.wide).month(.abbreviated).day().year()))
                row("Time", "\(job.startTime) - \(job.endTime)")
                if !job.address.isEmpty { row("Address", job.address) }
                if job.price > 0 { row("Price", String(format: "$%.2f", job.price)) }
                if !job.jobDescription.isEmpty { row("Description", job.jobDescription) }
                if !job.notes.isEmpty { row("Notes", job.notes) }
            }

            // Photos
            Section("Photos") {
                if !job.photos.isEmpty {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(job.photos.indices, id: \.self) { i in
                                if let img = UIImage(data: job.photos[i]) {
                                    Image(uiImage: img)
                                        .resizable().scaledToFill()
                                        .frame(width: 80, height: 80)
                                        .clipShape(RoundedRectangle(cornerRadius: 8))
                                }
                            }
                        }
                    }
                    .listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 8, trailing: 16))
                }
                PhotosPicker(selection: $selectedPhoto, matching: .images) {
                    Label("Add Photo", systemImage: "camera")
                }
                .onChange(of: selectedPhoto) { _, item in
                    Task {
                        if let data = try? await item?.loadTransferable(type: Data.self),
                           let img = UIImage(data: data),
                           let jpeg = img.jpegData(compressionQuality: 0.6) {
                            job.photos.append(jpeg)
                            jobVM.update(job, clientName: client?.name ?? "")
                        }
                    }
                }
            }

            // Expenses
            Section("Expenses") {
                ForEach(job.expenses) { expense in
                    HStack {
                        Text(expense.description)
                        Spacer()
                        Text(String(format: "$%.2f", expense.amount)).foregroundStyle(.secondary)
                    }
                }
                if !job.expenses.isEmpty {
                    HStack {
                        Text("Total Expenses").fontWeight(.medium)
                        Spacer()
                        Text(String(format: "$%.2f", job.totalExpenses)).fontWeight(.semibold)
                    }
                    if job.price > 0 {
                        HStack {
                            Text("Profit").fontWeight(.medium)
                            Spacer()
                            Text(String(format: "$%.2f", job.profit))
                                .fontWeight(.semibold)
                                .foregroundStyle(job.profit >= 0 ? .green : .red)
                        }
                    }
                }
                Button { showExpenseForm = true } label: {
                    Label("Add Expense", systemImage: "plus.circle")
                }
            }

            // Status
            Section("Status") {
                ForEach(JobStatus.allCases, id: \.self) { status in
                    Button {
                        Haptics.light()
                        job.status = status; jobVM.update(job, clientName: client?.name ?? "")
                    } label: {
                        HStack {
                            Text(status.label).foregroundStyle(.primary)
                            Spacer()
                            if job.status == status { Image(systemName: "checkmark").foregroundStyle(.blue) }
                        }
                    }
                }
            }

            Section {
                Toggle("Paid", isOn: Binding(
                    get: { job.isPaid },
                    set: { Haptics.success(); job.isPaid = $0; jobVM.update(job, clientName: client?.name ?? "") }
                ))
            }

            // Generate Invoice
            Section {
                Button {
                    let inv = Invoice(clientId: job.clientId, jobId: job.id,
                                     invoiceNumber: invoiceVM.nextInvoiceNumber,
                                     items: [InvoiceItem(description: job.title, unitPrice: job.price)])
                    invoiceVM.add(inv, clientName: client?.name ?? "")
                } label: {
                    Label("Generate Invoice", systemImage: "doc.text.fill")
                }
            }
        }
        .navigationTitle(job.title)
        .toolbar { Button("Edit") { showEdit = true } }
        .sheet(isPresented: $showEdit) { NavigationStack { JobFormView(job: job) } }
        .alert("Not Available", isPresented: $showUnavailable) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("This action isn't available on the simulator. It will work on a real device.")
        }
        .alert("Add Expense", isPresented: $showExpenseForm) {
            TextField("Description", text: $newExpenseDesc)
            TextField("Amount", text: $newExpenseAmount).keyboardType(.decimalPad)
            Button("Cancel", role: .cancel) { newExpenseDesc = ""; newExpenseAmount = "" }
            Button("Add") {
                if let amt = Double(newExpenseAmount), !newExpenseDesc.isEmpty {
                    job.expenses.append(Expense(description: newExpenseDesc, amount: amt))
                    jobVM.update(job, clientName: client?.name ?? "")
                }
                newExpenseDesc = ""; newExpenseAmount = ""
            }
        }
    }

    var statusColor: Color {
        switch job.status {
        case .scheduled: return .blue; case .inProgress: return .pearlAccent
        case .completed: return .green; case .cancelled: return .gray
        }
    }

    func row(_ label: String, _ value: String) -> some View {
        HStack {
            Text(label).foregroundStyle(.secondary).frame(width: 90, alignment: .leading)
            Text(value)
        }.font(.subheadline)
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
}
