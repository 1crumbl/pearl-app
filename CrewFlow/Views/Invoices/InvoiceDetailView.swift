import SwiftUI

struct InvoiceDetailView: View {
    let invoice: Invoice
    @EnvironmentObject var invoiceVM: InvoiceViewModel
    @EnvironmentObject var clientVM: ClientViewModel
    @EnvironmentObject var userVM: UserViewModel
    @State private var showPayment = false
    @State private var paymentAmount = ""
    @State private var selectedMethod: PaymentMethod = .bankTransfer

    private var client: Client? { clientVM.getById(invoice.clientId) }

    var body: some View {
        List {
            Section {
                HStack {
                    VStack(alignment: .leading) {
                        Text(invoice.invoiceNumber).font(.title2.bold())
                        Text(client?.name ?? "Unknown").foregroundStyle(.secondary)
                    }
                    Spacer()
                    StatusBadgeView(text: invoice.status.label, color: statusColor)
                }
            }

            Section {
                HStack {
                    VStack(alignment: .leading) {
                        Text("Issued").font(.caption).foregroundStyle(.secondary)
                        Text(invoice.issueDate.formatted(.dateTime.month(.abbreviated).day().year()))
                    }
                    Spacer()
                    VStack(alignment: .leading) {
                        Text("Due").font(.caption).foregroundStyle(.secondary)
                        Text(invoice.dueDate.formatted(.dateTime.month(.abbreviated).day().year()))
                    }
                }
            }

            Section("Items") {
                ForEach(invoice.items) { item in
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
                    Text(String(format: "$%.2f", invoice.total)).font(.title3.bold())
                }
            }

            // Payment tracking
            Section("Payment") {
                HStack {
                    Text("Paid"); Spacer()
                    Text(String(format: "$%.2f", invoice.paidAmount)).foregroundStyle(.green)
                }
                if invoice.remainingBalance > 0 {
                    HStack {
                        Text("Remaining"); Spacer()
                        Text(String(format: "$%.2f", invoice.remainingBalance)).foregroundStyle(.red)
                    }
                }
                if let method = invoice.paymentMethod {
                    HStack { Text("Method"); Spacer(); Text(method.label).foregroundStyle(.secondary) }
                }
                if let date = invoice.paidDate {
                    HStack { Text("Paid On"); Spacer(); Text(date.formatted(.dateTime.month(.abbreviated).day().year())).foregroundStyle(.secondary) }
                }
                Button { showPayment = true } label: {
                    Label("Record Payment", systemImage: "creditcard")
                }
            }

            if !invoice.notes.isEmpty { Section("Notes") { Text(invoice.notes) } }

            Section("Status") {
                ForEach(InvoiceStatus.allCases, id: \.self) { status in
                    Button {
                        invoice.status = status; invoiceVM.update(invoice, clientName: client?.name ?? "")
                    } label: {
                        HStack {
                            Text(status.label).foregroundStyle(.primary); Spacer()
                            if invoice.status == status { Image(systemName: "checkmark").foregroundStyle(.blue) }
                        }
                    }
                }
            }

            // Share PDF
            Section {
                ShareLink(item: pdfData, preview: SharePreview(invoice.invoiceNumber, image: Image(systemName: "doc.text"))) {
                    Label("Share Invoice PDF", systemImage: "square.and.arrow.up")
                }
            }
        }
        .navigationTitle(invoice.invoiceNumber)
        .sheet(isPresented: $showPayment) {
            NavigationStack {
                Form {
                    Section {
                        HStack {
                            Text("$")
                            TextField("Amount", text: $paymentAmount).keyboardType(.decimalPad)
                        }
                        Picker("Method", selection: $selectedMethod) {
                            ForEach(PaymentMethod.allCases, id: \.self) { m in Text(m.label).tag(m) }
                        }
                    }
                }
                .navigationTitle("Record Payment")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) { Button("Cancel") { showPayment = false } }
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Save") {
                            if let amt = Double(paymentAmount) {
                                invoice.paidAmount += amt
                                invoice.paymentMethod = selectedMethod
                                invoice.paidDate = Date()
                                if invoice.paidAmount >= invoice.total { invoice.status = .paid }
                                invoiceVM.update(invoice, clientName: client?.name ?? "")
                            }
                            showPayment = false
                        }.fontWeight(.semibold)
                    }
                }
            }
            .presentationDetents([.medium])
        }
    }

    var pdfData: Data {
        PDFService.generateInvoicePDF(invoice: invoice, clientName: client?.name ?? "Unknown", userName: userVM.displayName)
    }

    var statusColor: Color {
        switch invoice.status {
        case .draft: return .gray; case .sent: return .blue; case .paid: return .green; case .overdue: return .red
        }
    }
}
