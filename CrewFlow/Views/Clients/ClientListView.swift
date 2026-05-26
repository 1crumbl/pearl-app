import SwiftUI

struct ClientListView: View {
    @EnvironmentObject var clientVM: ClientViewModel
    @State private var showAdd = false
    @State private var search = ""

    var filtered: [Client] {
        let sorted = clientVM.clients.sorted { $0.name < $1.name }
        if search.isEmpty { return sorted }
        return sorted.filter { $0.name.localizedCaseInsensitiveContains(search) }
    }

    var body: some View {
        NavigationStack {
            List {
                ForEach(filtered) { client in
                    NavigationLink {
                        ClientDetailView(client: client)
                    } label: {
                        HStack(spacing: 12) {
                            RoundedRectangle(cornerRadius: 8)
                                .fill(clientColor(client).opacity(0.12))
                                .frame(width: 34, height: 34)
                                .overlay(Text(String(client.name.prefix(1)).uppercased())
                                    .font(.system(size: 15, weight: .semibold))
                                    .foregroundStyle(clientColor(client)))
                            VStack(alignment: .leading, spacing: 2) {
                                Text(client.name).font(.body)
                                if !client.phone.isEmpty {
                                    Text(client.phone).font(.caption).foregroundStyle(.secondary)
                                }
                            }
                        }
                    }
                }
                .onDelete { indices in
                    indices.forEach { clientVM.delete(filtered[$0]) }
                }
            }
            .searchable(text: $search, prompt: "Search clients")
            .navigationTitle("Clients")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button { showAdd = true } label: { Image(systemName: "plus") }
                }
            }
            .sheet(isPresented: $showAdd) {
                NavigationStack { ClientFormView() }
            }
            .overlay {
                if filtered.isEmpty {
                    EmptyStateView(icon: "person.2.fill", title: "No clients yet", subtitle: "Tap + to add your first client")
                }
            }
        }
    }

    func clientColor(_ client: Client) -> Color {
        let colors: [Color] = [.blue, .orange, .green, .purple, .pink, .teal, .yellow]
        return colors[abs(client.name.hashValue) % colors.count]
    }
}
