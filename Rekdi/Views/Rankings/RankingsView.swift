import SwiftUI
import Supabase

struct RankingsView: View {
    @EnvironmentObject var appState: AppState
    @StateObject private var viewModel = RankingsViewModel()
    @State private var showCreateList = false
    @State private var newListTitle = ""

    var body: some View {
        NavigationStack {
            Group {
                if viewModel.lists.isEmpty && !viewModel.isLoading {
                    ContentUnavailableView(
                        "No Rankings Yet",
                        systemImage: "list.number",
                        description: Text("Create your first ranked list to start comparing your favourite spots.")
                    )
                } else {
                    List {
                        ForEach(viewModel.lists) { list in
                            NavigationLink(destination: RankedListDetailView(list: list)) {
                                RankedListRow(list: list)
                            }
                        }
                        .onDelete { offsets in
                            Task { await viewModel.deleteList(at: offsets) }
                        }
                    }
                    .listStyle(.insetGrouped)
                    .scrollContentBackground(.hidden)
                    .background(RekdiColors.background)
                }
            }
            .navigationTitle("Rankings")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        showCreateList = true
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .alert("New List", isPresented: $showCreateList) {
                TextField("List title", text: $newListTitle)
                Button("Create") {
                    Task { await viewModel.createList(title: newListTitle) }
                    newListTitle = ""
                }
                Button("Cancel", role: .cancel) { newListTitle = "" }
            } message: {
                Text("Give your ranked list a title.")
            }
            .task { await viewModel.load() }
        }
        .tint(RekdiColors.accent)
    }
}

struct RankedListRow: View {
    let list: RankedList

    var body: some View {
        VStack(alignment: .leading, spacing: RekdiSpacing.xs) {
            Text(list.title)
                .font(RekdiFonts.headline)
                .foregroundStyle(RekdiColors.textPrimary)
            Text(list.createdAt, style: .date)
                .font(RekdiFonts.caption)
                .foregroundStyle(RekdiColors.textTertiary)
        }
        .padding(.vertical, 4)
    }
}

@MainActor
final class RankingsViewModel: ObservableObject {
    @Published var lists: [RankedList] = []
    @Published var isLoading = false

    private let supabase = SupabaseManager.shared.client

    func load() async {
        isLoading = true
        do {
            let userId = try await supabase.auth.user().id
            lists = try await supabase
                .from("ranked_lists")
                .select()
                .eq("user_id", value: userId.uuidString)
                .order("created_at", ascending: false)
                .execute()
                .value
        } catch { }
        isLoading = false
    }

    func createList(title: String) async {
        guard !title.trimmingCharacters(in: .whitespaces).isEmpty else { return }
        do {
            let userId = try await supabase.auth.user().id
            let row: [String: String] = [
                "user_id": userId.uuidString,
                "title": title.trimmingCharacters(in: .whitespaces)
            ]
            try await supabase.from("ranked_lists").insert(row).execute()
            await load()
        } catch { }
    }

    func deleteList(at offsets: IndexSet) async {
        for index in offsets {
            let list = lists[index]
            do {
                try await supabase
                    .from("ranked_lists")
                    .delete()
                    .eq("id", value: list.id.uuidString)
                    .execute()
            } catch { }
        }
        await load()
    }
}
