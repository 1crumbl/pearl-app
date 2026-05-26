import SwiftUI

struct QuoteListView: View {
    @EnvironmentObject var quoteVM: QuoteViewModel
    @EnvironmentObject var clientVM: ClientViewModel
    @State private var showAdd = false

    var body: some View {
        NavigationStack {
            List {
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
            }
            .navigationTitle("Quotes")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button { showAdd = true } label: { Image(systemName: "plus") }
                }
            }
            .sheet(isPresented: $showAdd) { NavigationStack { QuoteFormView() } }
            .overlay {
                if quoteVM.quotes.isEmpty {
                    ContentUnavailableView("No quotes yet", systemImage: "doc.plaintext", description: Text("Tap + to create a quote"))
                }
            }
        }
    }

    func quoteColor(_ status: QuoteStatus) -> Color {
        switch status {
        case .draft: return .gray; case .sent: return .blue; case .accepted: return .green; case .declined: return .red
        }
    }
}
