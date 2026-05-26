import SwiftUI
import PhotosUI

struct SettingsView: View {
    @EnvironmentObject var userVM: UserViewModel
    @EnvironmentObject var jobVM: JobViewModel
    @EnvironmentObject var invoiceVM: InvoiceViewModel
    @EnvironmentObject var clientVM: ClientViewModel
    @State private var editingName = false
    @State private var newName = ""
    @State private var showDeleteConfirm = false
    @State private var selectedPhoto: PhotosPickerItem?
    @State private var notificationsEnabled = false
    @State private var showExportShare = false
    @State private var exportURL: URL?

    private let accent = Color(hex: "3478F6")

    var body: some View {
        NavigationStack {
            List {
                Section {
                    HStack(spacing: 16) {
                        PhotosPicker(selection: $selectedPhoto, matching: .images) {
                            profileAvatar(size: 60)
                        }
                        .onChange(of: selectedPhoto) { _, item in
                            Task {
                                if let data = try? await item?.loadTransferable(type: Data.self),
                                   let img = UIImage(data: data) {
                                    userVM.updateProfileImage(img)
                                }
                            }
                        }
                        VStack(alignment: .leading, spacing: 2) {
                            Text(userVM.displayName).font(.system(size: 18, weight: .semibold))
                            Text("@\(userVM.username)").font(.subheadline).foregroundStyle(.secondary)
                        }
                    }
                    .padding(.vertical, 4)
                }

                Section("Account") {
                    Button {
                        newName = userVM.displayName; editingName = true
                    } label: {
                        HStack {
                            Text("Display Name").foregroundStyle(.primary); Spacer()
                            Text(userVM.displayName).foregroundStyle(.secondary)
                            Image(systemName: "chevron.right").font(.caption).foregroundStyle(.tertiary)
                        }
                    }
                    HStack {
                        Text("Username"); Spacer()
                        Text("@\(userVM.username)").foregroundStyle(.secondary)
                        Image(systemName: "lock.fill").font(.caption2).foregroundStyle(.tertiary)
                    }
                    if let date = userVM.createdAt {
                        HStack {
                            Text("Member since"); Spacer()
                            Text(date.formatted(.dateTime.month(.abbreviated).day().year())).foregroundStyle(.secondary)
                        }
                    }
                    PhotosPicker(selection: $selectedPhoto, matching: .images) {
                        HStack {
                            Text("Profile Photo").foregroundStyle(.primary); Spacer()
                            Text(userVM.profileImage != nil ? "Change" : "Add").foregroundStyle(.secondary)
                            Image(systemName: "chevron.right").font(.caption).foregroundStyle(.tertiary)
                        }
                    }
                }

                Section("Notifications") {
                    Toggle("Job Reminders", isOn: $notificationsEnabled)
                        .onChange(of: notificationsEnabled) { _, on in
                            if on { NotificationService.requestPermission() }
                        }
                }

                Section("Export Data") {
                    Button {
                        let csv = ExportService.jobsCSV(jobVM.jobs, clients: clientVM.clients)
                        exportURL = ExportService.writeToFile(csv, filename: "pearl_jobs.csv")
                        showExportShare = true
                    } label: { Label("Export Jobs (CSV)", systemImage: "arrow.down.doc") }

                    Button {
                        let csv = ExportService.invoicesCSV(invoiceVM.invoices, clients: clientVM.clients)
                        exportURL = ExportService.writeToFile(csv, filename: "pearl_invoices.csv")
                        showExportShare = true
                    } label: { Label("Export Invoices (CSV)", systemImage: "arrow.down.doc") }

                    Button {
                        let csv = ExportService.clientsCSV(clientVM.clients)
                        exportURL = ExportService.writeToFile(csv, filename: "pearl_clients.csv")
                        showExportShare = true
                    } label: { Label("Export Clients (CSV)", systemImage: "arrow.down.doc") }
                }

                Section("App") {
                    HStack { Text("Version"); Spacer(); Text("1.0.0").foregroundStyle(.secondary) }
                }

                Section {
                    Button(role: .destructive) { userVM.logout() } label: {
                        Label("Sign Out", systemImage: "arrow.right.square")
                    }
                }

                Section {
                    Button(role: .destructive) { showDeleteConfirm = true } label: {
                        Label("Delete Account & All Data", systemImage: "trash")
                    }
                }
            }
            .navigationTitle("Settings")
            .alert("Edit Display Name", isPresented: $editingName) {
                TextField("Name", text: $newName)
                Button("Cancel", role: .cancel) {}
                Button("Save") { if !newName.isEmpty { userVM.updateDisplayName(newName) } }
            }
            .alert("Delete Account?", isPresented: $showDeleteConfirm) {
                Button("Cancel", role: .cancel) {}
                Button("Delete Everything", role: .destructive) { userVM.deleteAccount() }
            } message: {
                Text("This will permanently erase all your data including jobs, clients, invoices, and your profile. This cannot be undone.")
            }
            .sheet(isPresented: $showExportShare) {
                if let url = exportURL {
                    ShareSheet(items: [url])
                }
            }
        }
    }

    func profileAvatar(size: CGFloat) -> some View {
        Group {
            if let img = userVM.profileImage {
                Image(uiImage: img).resizable().scaledToFill()
                    .frame(width: size, height: size)
                    .clipShape(RoundedRectangle(cornerRadius: size * 0.3))
            } else {
                RoundedRectangle(cornerRadius: size * 0.3)
                    .fill(accent.opacity(0.12))
                    .frame(width: size, height: size)
                    .overlay(Text(String(userVM.displayName.prefix(1)).uppercased())
                        .font(.system(size: size * 0.4, weight: .bold)).foregroundStyle(accent))
            }
        }
    }
}

struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]
    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }
    func updateUIViewController(_ vc: UIActivityViewController, context: Context) {}
}
