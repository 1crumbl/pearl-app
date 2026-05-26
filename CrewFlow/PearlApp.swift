import SwiftUI

@main
struct PearlApp: App {
    @StateObject private var userVM = UserViewModel()
    @StateObject private var clientVM = ClientViewModel()
    @StateObject private var jobVM = JobViewModel()
    @StateObject private var invoiceVM = InvoiceViewModel()
    @StateObject private var quoteVM = QuoteViewModel()

    var body: some Scene {
        WindowGroup {
            if userVM.isOnboarded {
                MainTabView()
                    .environmentObject(userVM)
                    .environmentObject(clientVM)
                    .environmentObject(jobVM)
                    .environmentObject(invoiceVM)
                    .environmentObject(quoteVM)
            } else {
                OnboardingView()
                    .environmentObject(userVM)
            }
        }
    }
}
