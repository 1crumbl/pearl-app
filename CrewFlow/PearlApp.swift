import SwiftUI
import SwiftData

@main
struct PearlApp: App {
    let modelContainer: ModelContainer

    @StateObject private var userVM: UserViewModel
    @StateObject private var clientVM: ClientViewModel
    @StateObject private var jobVM: JobViewModel
    @StateObject private var invoiceVM: InvoiceViewModel
    @StateObject private var quoteVM: QuoteViewModel
    @StateObject private var subVM: SubscriptionViewModel

    @State private var showLaunch = true
    @AppStorage("hasSeenValueProp") private var hasSeenValueProp = false
    @Environment(\.scenePhase) private var scenePhase

    init() {
        let schema = Schema([UserProfile.self, Client.self, Job.self, Invoice.self, Quote.self])
        let config = ModelConfiguration(schema: schema)
        let container = try! ModelContainer(for: schema, configurations: [config])
        self.modelContainer = container

        let context = ModelContext(container)
        MigrationService.migrateFromUserDefaults(context: context)

        _userVM = StateObject(wrappedValue: UserViewModel(modelContext: context))
        _clientVM = StateObject(wrappedValue: ClientViewModel(modelContext: context))
        _jobVM = StateObject(wrappedValue: JobViewModel(modelContext: context))
        _invoiceVM = StateObject(wrappedValue: InvoiceViewModel(modelContext: context))
        _quoteVM = StateObject(wrappedValue: QuoteViewModel(modelContext: context))
        _subVM = StateObject(wrappedValue: SubscriptionViewModel(modelContext: context))
    }

    var body: some Scene {
        WindowGroup {
            ZStack {
                Group {
                    if !hasSeenValueProp {
                        ValuePropView { hasSeenValueProp = true }
                    } else if !userVM.isOnboarded {
                        OnboardingView()
                            .environmentObject(userVM)
                    } else if subVM.shouldShowPaywall {
                        PaywallView()
                            .environmentObject(subVM)
                    } else {
                        MainTabView()
                            .environmentObject(userVM)
                            .environmentObject(clientVM)
                            .environmentObject(jobVM)
                            .environmentObject(invoiceVM)
                            .environmentObject(quoteVM)
                            .environmentObject(subVM)
                    }
                }
                .onChange(of: userVM.isOnboarded) {
                    subVM.updateTrialStatus()
                }

                if showLaunch {
                    ZStack {
                        Color(.systemBackground)
                            .ignoresSafeArea()
                        VStack(spacing: 20) {
                            Image(systemName: "star.fill")
                                .font(.system(size: 60))
                                .foregroundStyle(Color.pearlAccent)
                            Text("Pearl")
                                .font(.system(size: 36, weight: .heavy, design: .rounded))
                                .foregroundStyle(.primary)
                            Text("For Contractors")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .transition(.opacity)
                    .zIndex(1)
                }
            }
            .onChange(of: scenePhase) { _, newPhase in
                if newPhase == .active {
                    invoiceVM.markOverdueInvoices()
                }
            }
            .onAppear {
                if userVM.isOnboarded && !hasSeenValueProp {
                    hasSeenValueProp = true
                }
                NotificationService.requestPermission()
                DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                    withAnimation(.easeOut(duration: 0.4)) {
                        showLaunch = false
                    }
                }
            }
        }
        .modelContainer(modelContainer)
    }
}
