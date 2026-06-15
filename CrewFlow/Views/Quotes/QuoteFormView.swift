import SwiftUI

struct QuoteFormView: View {
    @EnvironmentObject var quoteVM: QuoteViewModel
    @EnvironmentObject var clientVM: ClientViewModel
    @Environment(\.dismiss) var dismiss
    var quote: Quote?

    @State private var title = ""
    @State private var desc = ""
    @State private var address = ""
    @State private var selectedClientId: UUID?
    @State private var validUntil = Calendar.current.date(byAdding: .day, value: 30, to: Date())!
    @State private var items: [InvoiceItem] = [InvoiceItem()]
    @State private var notes = ""

    var isEditing: Bool { quote != nil }
    var total: Double { items.reduce(0) { $0 + $1.total } }

    var body: some View {
        Form {
            Section {
                Picker("Client", selection: $selectedClientId) {
                    Text("Select...").tag(nil as UUID?)
                    ForEach(clientVM.clients) { c in Text(c.name).tag(c.id as UUID?) }
                }
                TextField("Quote Title", text: $title)
                TextField("Description", text: $desc, axis: .vertical).lineLimit(2...4)
                TextField("Address", text: $address)
                DatePicker("Valid Until", selection: $validUntil, displayedComponents: .date)
            }

            Section(header: HStack {
                Text("Line Items"); Spacer()
                Button { items.append(InvoiceItem()) } label: { Label("Add", systemImage: "plus").font(.caption) }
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
                    Text("Total").fontWeight(.semibold); Spacer()
                    Text(String(format: "$%.2f", total)).font(.title3.bold())
                }
            }

            Section { TextField("Notes", text: $notes, axis: .vertical).lineLimit(2...4) }
        }
        .navigationTitle(isEditing ? "Edit Quote" : "New Quote")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
            ToolbarItem(placement: .confirmationAction) { Button("Save") { saveQuote() }.fontWeight(.semibold) }
        }
        .onAppear {
            if let q = quote {
                title = q.title; desc = q.quoteDescription; address = q.address
                selectedClientId = q.clientId; validUntil = q.validUntil
                items = q.items; notes = q.notes
            }
        }
    }

    func saveQuote() {
        guard let cid = selectedClientId, !title.trimmingCharacters(in: .whitespaces).isEmpty else { return }
        let validItems = items.filter { !$0.description.isEmpty || $0.unitPrice > 0 }
        guard !validItems.isEmpty else { return }
        if let q = quote {
            q.clientId = cid; q.title = title; q.quoteDescription = desc; q.address = address
            q.validUntil = validUntil; q.items = validItems; q.notes = notes
            quoteVM.update(q)
        } else {
            quoteVM.add(Quote(clientId: cid, title: title, description: desc, address: address,
                             items: validItems, validUntil: validUntil, notes: notes))
        }
        dismiss()
    }
}
