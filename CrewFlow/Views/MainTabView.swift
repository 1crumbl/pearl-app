import SwiftUI

struct MainTabView: View {
    var body: some View {
        TabView {
            DashboardView()
                .tabItem { Label("Home", systemImage: "house") }
            CalendarTabView()
                .tabItem { Label("Calendar", systemImage: "calendar") }
            ClientListView()
                .tabItem { Label("Clients", systemImage: "person.2") }
            BillingTabView()
                .tabItem { Label("Billing", systemImage: "doc.text") }
            SettingsView()
                .tabItem { Label("Profile", systemImage: "person.circle") }
        }
        .tint(Color(hex: "3478F6"))
    }
}
