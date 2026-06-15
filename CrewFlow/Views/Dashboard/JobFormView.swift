import SwiftUI

struct JobFormView: View {
    @EnvironmentObject var jobVM: JobViewModel
    @EnvironmentObject var clientVM: ClientViewModel
    @Environment(\.dismiss) var dismiss
    var job: Job?

    @State private var title = ""
    @State private var desc = ""
    @State private var address = ""
    @State private var selectedClientId: UUID?
    @State private var scheduledDate = Date()
    @State private var startTime = Calendar.current.date(from: DateComponents(hour: 9, minute: 0))!
    @State private var endTime = Calendar.current.date(from: DateComponents(hour: 10, minute: 0))!
    @State private var price = ""
    @State private var notes = ""
    @State private var repeatFrequency: RecurrenceFrequency?
    @State private var repeatEndDate = Calendar.current.date(byAdding: .month, value: 3, to: Date())!
    @State private var hasEndDate = false

    var isEditing: Bool { job != nil }

    var body: some View {
        Form {
            Section {
                HStack {
                    Picker("Client", selection: $selectedClientId) {
                        Text("Select...").tag(nil as UUID?)
                        ForEach(clientVM.clients) { c in Text(c.name).tag(c.id as UUID?) }
                    }
                    Text("*").foregroundStyle(.red).font(.caption)
                }
                HStack {
                    TextField("Job Title", text: $title)
                    Text("*").foregroundStyle(.red).font(.caption)
                }
                TextField("Description", text: $desc, axis: .vertical).lineLimit(2...4)
                TextField("Address", text: $address)
            }

            Section {
                DatePicker("Date", selection: $scheduledDate, displayedComponents: .date)
                DatePicker("Start", selection: $startTime, displayedComponents: .hourAndMinute)
                DatePicker("End", selection: $endTime, displayedComponents: .hourAndMinute)
            }

            Section("Repeat") {
                Picker("Frequency", selection: $repeatFrequency) {
                    Text("Never").tag(nil as RecurrenceFrequency?)
                    ForEach(RecurrenceFrequency.allCases, id: \.self) { f in
                        Text(f.label).tag(f as RecurrenceFrequency?)
                    }
                }
                if repeatFrequency != nil {
                    Toggle("End Date", isOn: $hasEndDate)
                    if hasEndDate {
                        DatePicker("Ends", selection: $repeatEndDate, displayedComponents: .date)
                    }
                }
            }

            Section {
                HStack {
                    Text("$")
                    TextField("Price", text: $price).keyboardType(.decimalPad)
                }
                TextField("Notes", text: $notes, axis: .vertical).lineLimit(2...4)
            }
        }
        .navigationTitle(isEditing ? "Edit Job" : "New Job")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
            ToolbarItem(placement: .confirmationAction) {
                Button("Save") { saveJob() }.fontWeight(.semibold)
            }
        }
        .onAppear {
            if let j = job {
                title = j.title; desc = j.jobDescription; address = j.address; selectedClientId = j.clientId
                scheduledDate = j.scheduledDate; price = j.price > 0 ? String(format: "%.2f", j.price) : ""
                notes = j.notes
                if let rec = j.recurrence {
                    repeatFrequency = rec.frequency
                    if let end = rec.endDate { repeatEndDate = end; hasEndDate = true }
                }
                let sp = j.startTime.split(separator: ":").compactMap { Int($0) }
                let ep = j.endTime.split(separator: ":").compactMap { Int($0) }
                if sp.count == 2 { startTime = Calendar.current.date(from: DateComponents(hour: sp[0], minute: sp[1]))! }
                if ep.count == 2 { endTime = Calendar.current.date(from: DateComponents(hour: ep[0], minute: ep[1]))! }
            }
        }
    }

    func saveJob() {
        guard !title.trimmingCharacters(in: .whitespaces).isEmpty, let cid = selectedClientId else { return }
        let st = startTime.formatted(.dateTime.hour(.twoDigits(amPM: .omitted)).minute(.twoDigits))
        let et = endTime.formatted(.dateTime.hour(.twoDigits(amPM: .omitted)).minute(.twoDigits))
        let p = Double(price) ?? 0
        let rec: Recurrence? = repeatFrequency.map { Recurrence(frequency: $0, endDate: hasEndDate ? repeatEndDate : nil) }

        let clientName = clientVM.getById(cid)?.name ?? ""
        if let j = job {
            j.clientId = cid; j.title = title; j.jobDescription = desc; j.address = address
            j.scheduledDate = scheduledDate; j.startTime = st; j.endTime = et; j.price = p
            j.notes = notes; j.recurrence = rec
            jobVM.update(j, clientName: clientName)
        } else {
            jobVM.add(Job(clientId: cid, title: title, description: desc, address: address,
                         scheduledDate: scheduledDate, startTime: st, endTime: et, price: p,
                         notes: notes, recurrence: rec), clientName: clientName)
        }
        dismiss()
    }
}
