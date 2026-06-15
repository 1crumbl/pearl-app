import SwiftUI
import PhotosUI

struct SettingsView: View {
    @EnvironmentObject var userVM: UserViewModel
    @EnvironmentObject var jobVM: JobViewModel
    @EnvironmentObject var invoiceVM: InvoiceViewModel
    @EnvironmentObject var clientVM: ClientViewModel
    @EnvironmentObject var subVM: SubscriptionViewModel
    @Environment(\.openURL) private var openURL
    @State private var showPaywall = false
    @State private var editingName = false
    @State private var newName = ""
    @State private var showDeleteConfirm = false
    @State private var selectedPhoto: PhotosPickerItem?
    @State private var notificationsEnabled = false
    @State private var showExportShare = false
    @State private var exportURL: URL?

    private let accent = Color.pearlAccent
    private let manageSubURL = URL(string: "https://apps.apple.com/account/subscriptions")!
    // TODO: Replace with your actual URLs before submitting to App Store
    private let privacyURL = URL(string: "https://yourwebsite.com/privacy")!
    private let termsURL = URL(string: "https://yourwebsite.com/terms")!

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

                // Subscription
                Section {
                    if subVM.isPro {
                        HStack {
                            Label("Pearl Pro", systemImage: "checkmark.seal.fill")
                                .foregroundStyle(accent)
                                .fontWeight(.semibold)
                            Spacer()
                            Text("Active").foregroundStyle(.green).font(.subheadline)
                        }
                        Button { openURL(manageSubURL) } label: {
                            HStack {
                                Label("Manage Subscription", systemImage: "creditcard")
                                Spacer()
                                Image(systemName: "arrow.up.right").font(.caption).foregroundStyle(.tertiary)
                            }
                        }
                    } else {
                        Button { showPaywall = true } label: {
                            HStack {
                                Label("Pearl Pro", systemImage: "star.fill")
                                    .foregroundStyle(accent)
                                    .fontWeight(.semibold)
                                Spacer()
                                if subVM.trialDaysLeft > 0 {
                                    Text("\(subVM.trialDaysLeft) days left")
                                        .font(.subheadline)
                                        .foregroundStyle(.orange)
                                } else {
                                    Text("Subscribe")
                                        .font(.subheadline)
                                        .foregroundStyle(accent)
                                }
                                Image(systemName: "chevron.right").font(.caption).foregroundStyle(.tertiary)
                            }
                        }
                    }
                }

                Section {
                    Label("All data is saved locally to this device", systemImage: "iphone")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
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

                Section("Legal") {
                    Button { openURL(privacyURL) } label: {
                        HStack {
                            Label("Privacy Policy", systemImage: "hand.raised")
                            Spacer()
                            Image(systemName: "arrow.up.right").font(.caption).foregroundStyle(.tertiary)
                        }
                    }
                    Button { openURL(termsURL) } label: {
                        HStack {
                            Label("Terms of Use", systemImage: "doc.text")
                            Spacer()
                            Image(systemName: "arrow.up.right").font(.caption).foregroundStyle(.tertiary)
                        }
                    }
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
            .sheet(isPresented: $showPaywall) {
                PaywallView()
                    .environmentObject(subVM)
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
