import SwiftUI

struct InvoiceFormView: View {
    @EnvironmentObject var invoiceVM: InvoiceViewModel
    @EnvironmentObject var clientVM: ClientViewModel
    @Environment(\.dismiss) var dismiss
    var invoice: Invoice?

    @State private var selectedClientId: UUID?
    @State private var issueDate = Date()
    @State private var dueDate = Calendar.current.date(byAdding: .day, value: 30, to: Date())!
    @State private var items: [InvoiceItem] = [InvoiceItem()]
    @State private var notes = ""

    var isEditing: Bool { invoice != nil }
    var total: Double { items.reduce(0) { $0 + $1.total } }

    var body: some View {
        Form {
            Section {
                Picker("Client", selection: $selectedClientId) {
                    Text("Select...").tag(nil as UUID?)
                    ForEach(clientVM.clients) { c in Text(c.name).tag(c.id as UUID?) }
                }
                DatePicker("Issue Date", selection: $issueDate, displayedComponents: .date)
                DatePicker("Due Date", selection: $dueDate, displayedComponents: .date)
            }

            Section(header: HStack {
                Text("Line Items")
                Spacer()
                Button { items.append(InvoiceItem()) } label: {
                    Label("Add", systemImage: "plus").font(.caption)
                }
            }) {
                ForEach($items) { $item in
                    VStack(spacing: 8) {
                        TextField("Description", text: $item.description)
                        HStack {
                            TextField("Qty", value: $item.quantity, format: .number).keyboardType(.decimalPad).frame(width: 50)
                            Text("x  $")
                            TextField("Price", value: $item.unitPrice, format: .number).keyboardType(.decimalPad)
                            Spacer()
                            Text(String(format: "$%.2f", item.total)).fontWeight(.semibold)
                        }.font(.subheadline)
                    }
                }
                .onDelete { items.remove(atOffsets: $0) }

                HStack {
                    Text("Total").fontWeight(.semibold)
                    Spacer()
                    Text(String(format: "$%.2f", total)).font(.title3.bold())
                }
            }

            Section { TextField("Notes", text: $notes, axis: .vertical).lineLimit(2...4) }
        }
        .navigationTitle(isEditing ? "Edit Invoice" : "New Invoice")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
            ToolbarItem(placement: .confirmationAction) {
                Button("Save") { save() }.fontWeight(.semibold)
            }
        }
        .onAppear {
            if let inv = invoice {
                selectedClientId = inv.clientId; issueDate = inv.issueDate; dueDate = inv.dueDate
                items = inv.items; notes = inv.notes
            }
        }
    }

    func save() {
        guard let cid = selectedClientId else { return }
        let validItems = items.filter { !$0.description.isEmpty || $0.unitPrice > 0 }
        guard !validItems.isEmpty else { return }

        let clientName = clientVM.getById(cid)?.name ?? ""
        if let inv = invoice {
            inv.clientId = cid; inv.items = validItems; inv.issueDate = issueDate; inv.dueDate = dueDate; inv.notes = notes
            invoiceVM.update(inv, clientName: clientName)
        } else {
            invoiceVM.add(Invoice(clientId: cid, invoiceNumber: invoiceVM.nextInvoiceNumber,
                                  items: validItems, issueDate: issueDate, dueDate: dueDate, notes: notes), clientName: clientName)
        }
        dismiss()
    }
}
