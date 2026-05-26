import SwiftUI

struct ClientFormView: View {
    @EnvironmentObject var clientVM: ClientViewModel
    @Environment(\.dismiss) var dismiss
    var client: Client?

    @State private var name = ""
    @State private var phone = ""
    @State private var email = ""
    @State private var address = ""
    @State private var notes = ""

    var isEditing: Bool { client != nil }

    var body: some View {
        Form {
            Section {
                TextField("Name", text: $name)
                TextField("Phone", text: $phone).keyboardType(.phonePad)
                TextField("Email", text: $email).keyboardType(.emailAddress).textInputAutocapitalization(.never)
            }
            Section {
                TextField("Address", text: $address)
                TextField("Notes", text: $notes, axis: .vertical).lineLimit(3...6)
            }
        }
        .navigationTitle(isEditing ? "Edit Client" : "New Client")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
            ToolbarItem(placement: .confirmationAction) {
                Button("Save") {
                    guard !name.trimmingCharacters(in: .whitespaces).isEmpty else { return }
                    if var c = client {
                        c.name = name; c.phone = phone; c.email = email; c.address = address; c.notes = notes
                        clientVM.update(c)
                    } else {
                        clientVM.add(Client(name: name, phone: phone, email: email, address: address, notes: notes))
                    }
                    dismiss()
                }.fontWeight(.semibold)
            }
        }
        .onAppear {
            if let c = client { name = c.name; phone = c.phone; email = c.email; address = c.address; notes = c.notes }
        }
    }
}
