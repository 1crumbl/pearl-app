import SwiftUI

struct InvoiceListView: View {
    @EnvironmentObject var invoiceVM: InvoiceViewModel
    @EnvironmentObject var clientVM: ClientViewModel
    @State private var showAdd = false

    var body: some View {
        NavigationStack {
            List {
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
            }
            .navigationTitle("Invoices")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button { showAdd = true } label: { Image(systemName: "plus") }
                }
            }
            .sheet(isPresented: $showAdd) {
                NavigationStack { InvoiceFormView() }
            }
            .overlay {
                if invoiceVM.invoices.isEmpty {
                    ContentUnavailableView("No invoices yet", systemImage: "doc.text", description: Text("Tap + to create your first invoice"))
                }
            }
        }
    }

    func invoiceColor(_ status: InvoiceStatus) -> Color {
        switch status {
        case .draft: return .gray; case .sent: return .blue; case .paid: return .green; case .overdue: return .red
        }
    }
}
