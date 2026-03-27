import SwiftUI

@main
struct RekdiApp: App {
    @StateObject private var appState = AppState()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(appState)
        }
    }
}

struct RootView: View {
    @EnvironmentObject var appState: AppState

    var body: some View {
        Group {
            if appState.isLoading {
                SplashView()
            } else if !appState.isAuthenticated {
                AuthCoordinatorView()
            } else if appState.needsDisplayName {
                DisplayNameSetupView()
            } else {
                MainTabView()
            }
        }
        .animation(.easeInOut(duration: 0.3), value: appState.isAuthenticated)
        .animation(.easeInOut(duration: 0.3), value: appState.needsDisplayName)
    }
}

struct SplashView: View {
    var body: some View {
        ZStack {
            RekdiColors.background.ignoresSafeArea()
            VStack(spacing: 12) {
                Text("rekdi")
                    .font(.system(size: 48, weight: .bold, design: .rounded))
                    .foregroundStyle(RekdiColors.accent)
                Text("Mumbai street food, rediscovered")
                    .font(RekdiFonts.caption)
                    .foregroundStyle(RekdiColors.textSecondary)
            }
        }
    }
}
