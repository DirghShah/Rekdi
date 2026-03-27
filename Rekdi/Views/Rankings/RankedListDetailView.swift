import SwiftUI

struct RankedListDetailView: View {
    let list: RankedList
    @StateObject private var viewModel: RankedListDetailViewModel
    @State private var vendorToAdd: Vendor?
    @State private var showBinaryComparison = false
    @State private var showPickVendor = false

    init(list: RankedList) {
        self.list = list
        _viewModel = StateObject(wrappedValue: RankedListDetailViewModel(list: list))
    }

    var body: some View {
        List {
            if viewModel.items.isEmpty {
                ContentUnavailableView(
                    "Empty List",
                    systemImage: "plus.circle",
                    description: Text("Add tried vendors to start ranking.")
                )
                .listRowBackground(Color.clear)
            } else {
                ForEach(Array(viewModel.items.enumerated()), id: \.element.id) { index, item in
                    if let vendor = item.vendor {
                        HStack(spacing: RekdiSpacing.md) {
                            Text("#\(index + 1)")
                                .font(.system(size: 20, weight: .bold, design: .rounded))
                                .foregroundStyle(index == 0 ? RekdiColors.accent : RekdiColors.textTertiary)
                                .frame(width: 36)

                            VStack(alignment: .leading, spacing: 3) {
                                Text(vendor.displayName)
                                    .font(RekdiFonts.headline)
                                    .foregroundStyle(RekdiColors.textPrimary)
                                if let cuisine = vendor.cuisine {
                                    Text(cuisine)
                                        .font(RekdiFonts.caption)
                                        .foregroundStyle(RekdiColors.textSecondary)
                                }
                            }
                            Spacer()
                        }
                        .padding(.vertical, 4)
                    }
                }
                .onDelete { offsets in
                    Task { await viewModel.removeItem(at: offsets) }
                }
            }
        }
        .listStyle(.insetGrouped)
        .scrollContentBackground(.hidden)
        .background(RekdiColors.background)
        .navigationTitle(list.title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button {
                    showPickVendor = true
                } label: {
                    Image(systemName: "plus")
                }
            }
        }
        .sheet(isPresented: $showPickVendor) {
            PickTriedVendorSheet(listId: list.id) { vendor in
                vendorToAdd = vendor
                showPickVendor = false
                showBinaryComparison = true
            }
        }
        .sheet(isPresented: $showBinaryComparison) {
            if let vendor = vendorToAdd {
                BinaryComparisonView(
                    newVendor: vendor,
                    existingItems: viewModel.items,
                    listId: list.id
                ) {
                    Task { await viewModel.loadItems() }
                }
            }
        }
        .task { await viewModel.loadItems() }
    }
}

// MARK: - Pick Tried Vendor Sheet
struct PickTriedVendorSheet: View {
    let listId: UUID
    let onSelect: (Vendor) -> Void

    @State private var triedVendors: [Vendor] = []
    @Environment(\.dismiss) private var dismiss
    private let supabase = SupabaseManager.shared.client

    var body: some View {
        NavigationStack {
            List(triedVendors) { vendor in
                Button(vendor.displayName) {
                    onSelect(vendor)
                }
            }
            .navigationTitle("Choose Vendor")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
            .task { await loadTriedVendors() }
        }
    }

    private func loadTriedVendors() async {
        do {
            let userId = try await supabase.auth.user().id
            struct SavedWithVendor: Decodable {
                let vendor: Vendor?
                enum CodingKeys: String, CodingKey { case vendor }
            }
            let rows: [SavedWithVendor] = try await supabase
                .from("saved_vendors")
                .select("vendor:vendors(*)")
                .eq("user_id", value: userId.uuidString)
                .eq("status", value: SaveStatus.tried.rawValue)
                .execute()
                .value
            triedVendors = rows.compactMap(\.vendor)
        } catch { }
    }
}

// MARK: - ViewModel
@MainActor
final class RankedListDetailViewModel: ObservableObject {
    @Published var items: [RankedListItem] = []
    let list: RankedList
    private let supabase = SupabaseManager.shared.client

    init(list: RankedList) { self.list = list }

    func loadItems() async {
        do {
            struct ItemWithVendor: Decodable {
                let id: UUID
                let listId: UUID
                let vendorId: UUID
                let rankPosition: Int
                let addedAt: Date
                let vendor: Vendor?

                enum CodingKeys: String, CodingKey {
                    case id
                    case listId       = "list_id"
                    case vendorId     = "vendor_id"
                    case rankPosition = "rank_position"
                    case addedAt      = "added_at"
                    case vendor
                }
            }
            let rows: [ItemWithVendor] = try await supabase
                .from("ranked_list_items")
                .select("*, vendor:vendors(*)")
                .eq("list_id", value: list.id.uuidString)
                .order("rank_position", ascending: true)
                .execute()
                .value
            items = rows.map { row in
                RankedListItem(
                    id: row.id,
                    listId: row.listId,
                    vendorId: row.vendorId,
                    rankPosition: row.rankPosition,
                    addedAt: row.addedAt,
                    vendor: row.vendor
                )
            }
        } catch { }
    }

    func removeItem(at offsets: IndexSet) async {
        for index in offsets {
            let item = items[index]
            do {
                try await supabase
                    .from("ranked_list_items")
                    .delete()
                    .eq("id", value: item.id.uuidString)
                    .execute()
            } catch { }
        }
        await loadItems()
    }
}
