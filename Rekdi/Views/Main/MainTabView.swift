import SwiftUI

struct MainTabView: View {
    @State private var selectedTab: Tab = .discover

    enum Tab: Int {
        case discover = 0
        case add      = 1
        case rankings = 2
        case profile  = 3
    }

    var body: some View {
        TabView(selection: $selectedTab) {
            DiscoverView()
                .tabItem {
                    Label("Discover", systemImage: "map.fill")
                }
                .tag(Tab.discover)

            AddVendorFlowView()
                .tabItem {
                    Label("Add", systemImage: "plus.circle.fill")
                }
                .tag(Tab.add)

            RankingsView()
                .tabItem {
                    Label("Rankings", systemImage: "list.number")
                }
                .tag(Tab.rankings)

            ProfileView()
                .tabItem {
                    Label("Profile", systemImage: "person.fill")
                }
                .tag(Tab.profile)
        }
        .tint(RekdiColors.accent)
    }
}
