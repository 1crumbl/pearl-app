import SwiftUI

struct BillingTabView: View {
    @EnvironmentObject var quoteVM: QuoteViewModel
    @EnvironmentObject var invoiceVM: InvoiceViewModel
    @EnvironmentObject var clientVM: ClientViewModel
    @State private var showAddQuote = false
    @State private var showAddInvoice = false

    var body: some View {
        NavigationStack {
            List {
                // Quotes section
                Section {
                    ForEach(quoteVM.quotes.sorted { $0.createdAt > $1.createdAt }) { quote in
                        NavigationLink { QuoteDetailView(quote: quote) } label: {
                            HStack {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(quote.title).font(.body.weight(.medium))
                                    Text(clientVM.getById(quote.clientId)?.name ?? "Unknown").font(.caption).foregroundStyle(.secondary)
                                }
                                Spacer()
                                Text(String(format: "$%.2f", quote.total)).font(.body.weight(.semibold))
                                StatusBadgeView(text: quote.status.label, color: quoteColor(quote.status))
                            }
                        }
                    }
                    .onDelete { indices in
                        let sorted = quoteVM.quotes.sorted { $0.createdAt > $1.createdAt }
                        indices.forEach { quoteVM.delete(sorted[$0]) }
                    }
                    if quoteVM.quotes.isEmpty {
                        HStack {
                            Spacer()
                            VStack(spacing: 8) {
                                Image(systemName: "doc.plaintext").font(.title2).foregroundStyle(Color(.systemGray3))
                                Text("No quotes yet").font(.subheadline).foregroundStyle(.secondary)
                            }
                            .padding(.vertical, 20)
                            Spacer()
                        }
                    }
                } header: {
                    HStack {
                        Text("Quotes")
                        Spacer()
                        Button { showAddQuote = true } label: {
                            Image(systemName: "plus").font(.caption)
                        }
                    }
                }

                // Invoices section
                Section {
                    ForEach(invoiceVM.invoices.sorted { $0.createdAt > $1.createdAt }) { inv in
                        NavigationLink { InvoiceDetailView(invoice: inv) } label: {
                            HStack {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(inv.invoiceNumber).font(.body.weight(.medium))
                                    Text(clientVM.getById(inv.clientId)?.name ?? "Unknown").font(.caption).foregroundStyle(.secondary)
                                }
                                Spacer()
                                Text(String(format: "$%.2f", inv.total)).font(.body.weight(.semibold))
                                StatusBadgeView(text: inv.status.label, color: invoiceColor(inv.status))
                            }
                        }
                    }
                    .onDelete { indices in
                        let sorted = invoiceVM.invoices.sorted { $0.createdAt > $1.createdAt }
                        indices.forEach { invoiceVM.delete(sorted[$0]) }
                    }
                    if invoiceVM.invoices.isEmpty {
                        HStack {
                            Spacer()
                            VStack(spacing: 8) {
                                Image(systemName: "doc.text").font(.title2).foregroundStyle(Color(.systemGray3))
                                Text("No invoices yet").font(.subheadline).foregroundStyle(.secondary)
                            }
                            .padding(.vertical, 20)
                            Spacer()
                        }
                    }
                } header: {
                    HStack {
                        Text("Invoices")
                        Spacer()
                        Button { showAddInvoice = true } label: {
                            Image(systemName: "plus").font(.caption)
                        }
                    }
                }
            }
            .navigationTitle("Billing")
            .sheet(isPresented: $showAddQuote) { NavigationStack { QuoteFormView() } }
            .sheet(isPresented: $showAddInvoice) { NavigationStack { InvoiceFormView() } }
        }
    }

    func quoteColor(_ status: QuoteStatus) -> Color {
        switch status {
        case .draft: return .gray; case .sent: return .blue; case .accepted: return .green; case .declined: return .red
        }
    }

    func invoiceColor(_ status: InvoiceStatus) -> Color {
        switch status {
        case .draft: return .gray; case .sent: return .blue; case .paid: return .green; case .overdue: return .red
        }
    }
}
