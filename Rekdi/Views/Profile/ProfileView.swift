import SwiftUI

struct ProfileView: View {
    @EnvironmentObject var appState: AppState
    @StateObject private var viewModel = ProfileViewModel()

    var body: some View {
        NavigationStack {
            List {
                // Profile header
                Section {
                    VStack(spacing: RekdiSpacing.md) {
                        ZStack {
                            Circle()
                                .fill(RekdiColors.accentSoft)
                                .frame(width: 72, height: 72)
                            Text(String(appState.currentUser?.displayName.prefix(1) ?? "?").uppercased())
                                .font(.system(size: 32, weight: .semibold))
                                .foregroundStyle(RekdiColors.accent)
                        }
                        Text(appState.currentUser?.displayName ?? "")
                            .font(RekdiFonts.title2)
                            .foregroundStyle(RekdiColors.textPrimary)
                        if let phone = appState.currentUser?.phone {
                            Text(phone)
                                .font(RekdiFonts.caption)
                                .foregroundStyle(RekdiColors.textTertiary)
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, RekdiSpacing.md)
                }
                .listRowBackground(Color.clear)

                // Stats
                Section("Stats") {
                    StatRow(icon: "fork.knife.circle.fill", label: "Tried", value: "\(viewModel.triedCount)")
                    StatRow(icon: "bookmark.fill", label: "Saved", value: "\(viewModel.savedCount)")
                    StatRow(icon: "list.number", label: "Ranked Lists", value: "\(viewModel.listCount)")
                }

                // Tried vendors
                if !viewModel.triedVendors.isEmpty {
                    Section("Tried") {
                        ForEach(viewModel.triedVendors) { vendor in
                            NavigationLink(destination: VendorProfileView(vendor: vendor)) {
                                HStack {
                                    Text(vendor.displayName)
                                        .font(RekdiFonts.callout)
                                        .foregroundStyle(RekdiColors.textPrimary)
                                    Spacer()
                                    if let cuisine = vendor.cuisine {
                                        Text(cuisine)
                                            .font(RekdiFonts.caption)
                                            .foregroundStyle(RekdiColors.textTertiary)
                                    }
                                }
                            }
                        }
                    }
                }

                // Ranked lists preview
                if !viewModel.rankedLists.isEmpty {
                    Section("Ranked Lists") {
                        ForEach(viewModel.rankedLists) { list in
                            NavigationLink(destination: RankedListDetailView(list: list)) {
                                Text(list.title)
                                    .font(RekdiFonts.callout)
                                    .foregroundStyle(RekdiColors.textPrimary)
                            }
                        }
                    }
                }

                // Sign out
                Section {
                    Button(role: .destructive) {
                        Task { await appState.signOut() }
                    } label: {
                        Label("Sign Out", systemImage: "rectangle.portrait.and.arrow.right")
                    }
                }
            }
            .listStyle(.insetGrouped)
            .scrollContentBackground(.hidden)
            .background(RekdiColors.background)
            .navigationTitle("Profile")
            .task { await viewModel.load() }
        }
        .tint(RekdiColors.accent)
    }
}

struct StatRow: View {
    let icon: String
    let label: String
    let value: String

    var body: some View {
        HStack {
            Label(label, systemImage: icon)
                .font(RekdiFonts.callout)
                .foregroundStyle(RekdiColors.textPrimary)
            Spacer()
            Text(value)
                .font(RekdiFonts.calloutMed)
                .foregroundStyle(RekdiColors.textSecondary)
        }
    }
}

@MainActor
final class ProfileViewModel: ObservableObject {
    @Published var triedVendors: [Vendor] = []
    @Published var rankedLists: [RankedList] = []
    @Published var triedCount = 0
    @Published var savedCount = 0
    @Published var listCount = 0

    private let supabase = SupabaseManager.shared.client

    func load() async {
        do {
            let userId = try await supabase.auth.user().id

            // Saved vendors
            struct SavedWithVendor: Decodable {
                let status: String
                let vendor: Vendor?
                enum CodingKeys: String, CodingKey { case status, vendor }
            }
            let saved: [SavedWithVendor] = try await supabase
                .from("saved_vendors")
                .select("status, vendor:vendors(*)")
                .eq("user_id", value: userId.uuidString)
                .execute()
                .value

            triedVendors = saved.filter { $0.status == SaveStatus.tried.rawValue }.compactMap(\.vendor)
            triedCount = saved.filter { $0.status == SaveStatus.tried.rawValue }.count
            savedCount = saved.count

            // Ranked lists
            rankedLists = try await supabase
                .from("ranked_lists")
                .select()
                .eq("user_id", value: userId.uuidString)
                .order("created_at", ascending: false)
                .execute()
                .value
            listCount = rankedLists.count
        } catch { }
    }
}
