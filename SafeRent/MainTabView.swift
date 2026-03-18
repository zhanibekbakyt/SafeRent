import SwiftUI

struct MainTabView: View {
    @EnvironmentObject var appState: AppState
    @State private var selectedTab = 0

    var isLandlord: Bool { appState.currentUser.role == .landlord }

    var body: some View {
        TabView(selection: $selectedTab) {
            if isLandlord {
                // LANDLORD TABS
                LandlordDashboardView()
                    .tabItem { Label("Главная", systemImage: "house.fill") }.tag(0)

                LandlordApartmentsView()
                    .tabItem { Label("Объекты", systemImage: "building.2.fill") }.tag(1)

                RequestsView()
                    .tabItem { Label("Заявки", systemImage: "person.badge.plus.fill") }.tag(2)

                ChatListView()
                    .tabItem { Label("Чат", systemImage: "bubble.left.fill") }.tag(3)

                ContractsView()
                    .tabItem { Label("Договоры", systemImage: "doc.text.fill") }.tag(4)

            } else {
                // RENTER TABS
                HomeView()
                    .tabItem { Label("Поиск", systemImage: "magnifyingglass") }.tag(0)

                DistrictMapView()
                    .tabItem { Label("Карта", systemImage: "map.fill") }.tag(1)

                ChatListView()
                    .tabItem { Label("Чат", systemImage: "bubble.left.fill") }.tag(2)

                ContractsView()
                    .tabItem { Label("Договоры", systemImage: "doc.text.fill") }.tag(3)

                ProfileView()
                    .tabItem { Label("Профиль", systemImage: "person.fill") }.tag(4)
            }
        }
        .accentColor(isLandlord ? Color(hex: "1ABC9C") : Color(hex: "1A5276"))
        .overlay(alignment: .top) {
            if appState.unreadCount > 0 {
                // Subtle top notification bar handled via tab badge
                EmptyView()
            }
        }
        .onAppear {
            let appearance = UITabBarAppearance()
            appearance.configureWithOpaqueBackground()
            UITabBar.appearance().standardAppearance = appearance
            UITabBar.appearance().scrollEdgeAppearance = appearance
        }
    }
}
