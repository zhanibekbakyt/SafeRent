import SwiftUI

@main
struct SafeRentApp: App {
    @StateObject private var appState = AppState()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(appState)
        }
    }
}

// MARK: - ContentView
struct ContentView: View {
    @EnvironmentObject var appState: AppState

    var body: some View {
        Group {
            switch appState.appPhase {
            case .splash:      SplashView()
            case .onboarding:  OnboardingView()
            case .roleSelect:  RoleSelectView()
            case .auth:        AuthView()
            case .main:        MainTabView()
            }
        }
        .animation(.easeInOut(duration: 0.35), value: appState.appPhase)
    }
}
