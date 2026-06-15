import SwiftUI

struct QuoteDetailView: View {
    let quote: Quote
    @EnvironmentObject var quoteVM: QuoteViewModel
    @EnvironmentObject var clientVM: ClientViewModel
    @EnvironmentObject var jobVM: JobViewModel
    @EnvironmentObject var invoiceVM: InvoiceViewModel
    @State private var showEdit = false

    var body: some View {
        List {
            Section {
                HStack {
                    VStack(alignment: .leading) {
                        Text(quote.title).font(.title3.bold())
                        Text(clientVM.getById(quote.clientId)?.name ?? "Unknown").foregroundStyle(.secondary)
                    }
                    Spacer()
                    StatusBadgeView(text: quote.status.label, color: statusColor)
                }
            }

            Section {
                row("Valid Until", quote.validUntil.formatted(.dateTime.month(.abbreviated).day().year()))
                if !quote.address.isEmpty { row("Address", quote.address) }
                if !quote.quoteDescription.isEmpty { row("Description", quote.quoteDescription) }
            }

            Section("Items") {
                ForEach(quote.items) { item in
                    HStack {
                        VStack(alignment: .leading) {
                            Text(item.description)
                            Text(String(format: "%.0f x $%.2f", item.quantity, item.unitPrice))
                                .font(.caption).foregroundStyle(.secondary)
                        }
                        Spacer()
                        Text(String(format: "$%.2f", item.total)).fontWeight(.medium)
                    }
                }
                HStack {
                    Text("Total").fontWeight(.semibold); Spacer()
                    Text(String(format: "$%.2f", quote.total)).font(.title3.bold())
                }
            }

            if !quote.notes.isEmpty { Section("Notes") { Text(quote.notes) } }

            Section("Status") {
                ForEach(QuoteStatus.allCases, id: \.self) { status in
                    Button {
                        quote.status = status; quoteVM.update(quote)
                    } label: {
                        HStack {
                            Text(status.label).foregroundStyle(.primary)
                            Spacer()
                            if quote.status == status { Image(systemName: "checkmark").foregroundStyle(.blue) }
                        }
                    }
                }
            }

            if quote.status == .accepted {
                Section {
                    Button {
                        let clientName = clientVM.getById(quote.clientId)?.name ?? ""
                        let job = quote.toJob()
                        jobVM.add(job, clientName: clientName)
                        quote.status = .accepted; quoteVM.update(quote)
                    } label: { Label("Convert to Job", systemImage: "briefcase.fill") }

                    Button {
                        let clientName = clientVM.getById(quote.clientId)?.name ?? ""
                        let inv = quote.toInvoice(invoiceNumber: invoiceVM.nextInvoiceNumber)
                        invoiceVM.add(inv, clientName: clientName)
                    } label: { Label("Generate Invoice", systemImage: "doc.text.fill") }
                }
            }
        }
        .navigationTitle("Quote")
        .toolbar { Button("Edit") { showEdit = true } }
        .sheet(isPresented: $showEdit) { NavigationStack { QuoteFormView(quote: quote) } }
    }

    var statusColor: Color {
        switch quote.status {
        case .draft: return .gray; case .sent: return .blue; case .accepted: return .green; case .declined: return .red
        }
    }

    func row(_ label: String, _ value: String) -> some View {
        HStack {
            Text(label).foregroundStyle(.secondary).frame(width: 90, alignment: .leading)
            Text(value)
        }.font(.subheadline)
    }
}
