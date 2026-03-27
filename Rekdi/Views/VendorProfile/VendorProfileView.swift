import SwiftUI
import Supabase

struct VendorProfileView: View {
    let vendor: Vendor

    @EnvironmentObject var appState: AppState
    @StateObject private var viewModel: VendorProfileViewModel
    @State private var showQuickReview = false
    @State private var showAddToList = false

    init(vendor: Vendor) {
        self.vendor = vendor
        _viewModel = StateObject(wrappedValue: VendorProfileViewModel(vendor: vendor))
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                // Photo carousel
                PhotoCarouselView(photos: viewModel.photos)
                    .frame(height: 240)

                VStack(alignment: .leading, spacing: RekdiSpacing.xl) {
                    // Header
                    VStack(alignment: .leading, spacing: RekdiSpacing.sm) {
                        HStack(alignment: .top) {
                            VStack(alignment: .leading, spacing: RekdiSpacing.xs) {
                                Text(vendor.displayName)
                                    .font(RekdiFonts.largeTitle)
                                    .foregroundStyle(RekdiColors.textPrimary)

                                if let altNames = vendor.alternateNames, !altNames.isEmpty {
                                    Text("Also: \(altNames.joined(separator: ", "))")
                                        .font(RekdiFonts.caption)
                                        .foregroundStyle(RekdiColors.textTertiary)
                                }
                            }
                            Spacer()
                            VendorTypeBadge(type: vendor.vendorType)
                        }

                        HStack(spacing: RekdiSpacing.sm) {
                            VerificationBadge(isVerified: vendor.isVerified)
                            if vendor.confirmationCount > 0 {
                                Text("\(vendor.confirmationCount) confirmations")
                                    .font(RekdiFonts.caption)
                                    .foregroundStyle(RekdiColors.textTertiary)
                            }
                        }
                    }

                    // Meta info
                    VStack(spacing: RekdiSpacing.sm) {
                        if let cuisine = vendor.cuisine {
                            InfoRow(icon: "fork.knife", label: "Cuisine", value: cuisine)
                        }
                        if let locality = vendor.locality {
                            InfoRow(icon: "mappin.and.ellipse", label: "Area", value: locality)
                        }
                        if let landmark = vendor.landmark {
                            InfoRow(icon: "building.columns", label: "Landmark", value: landmark)
                        }
                        if let hours = vendor.operatingHours {
                            InfoRow(icon: "clock", label: "Hours", value: hours)
                        }
                        if let price = vendor.priceRange {
                            InfoRow(icon: "indianrupeesign.circle", label: "Price", value: price)
                        }
                        if let dishes = vendor.specialtyDishes, !dishes.isEmpty {
                            InfoRow(icon: "star.fill", label: "Known for", value: dishes.joined(separator: ", "))
                        }
                    }

                    Divider()

                    // Action buttons
                    VStack(spacing: RekdiSpacing.sm) {
                        HStack(spacing: RekdiSpacing.sm) {
                            ActionButton(
                                title: viewModel.saveStatus == .wantToTry ? "Saved" : "Want to Try",
                                icon: viewModel.saveStatus == .wantToTry ? "bookmark.fill" : "bookmark",
                                isActive: viewModel.saveStatus != nil
                            ) {
                                Task { await viewModel.toggleSave() }
                            }

                            ActionButton(
                                title: viewModel.saveStatus == .tried ? "Tried ✓" : "Mark as Tried",
                                icon: viewModel.saveStatus == .tried ? "checkmark.circle.fill" : "checkmark.circle",
                                isActive: viewModel.saveStatus == .tried
                            ) {
                                if viewModel.saveStatus != .tried {
                                    showQuickReview = true
                                }
                            }
                        }

                        HStack(spacing: RekdiSpacing.sm) {
                            ActionButton(
                                title: "Seen Here",
                                icon: "eye",
                                isActive: false
                            ) {
                                Task { await viewModel.confirmVendor() }
                            }

                            ActionButton(
                                title: "Add to List",
                                icon: "list.number",
                                isActive: false
                            ) {
                                showAddToList = true
                            }
                        }
                    }

                    Divider()

                    // Reviews
                    ReviewsSection(reviews: viewModel.reviews, vendorId: vendor.id)
                }
                .padding(RekdiSpacing.xl)
            }
        }
        .background(RekdiColors.background)
        .navigationTitle("")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showQuickReview) {
            QuickReviewSheet(vendor: vendor) {
                Task { await viewModel.reload() }
            }
        }
        .sheet(isPresented: $showAddToList) {
            AddToListSheet(vendor: vendor)
        }
        .task { await viewModel.reload() }
    }
}

// MARK: - Supporting Views

struct InfoRow: View {
    let icon: String
    let label: String
    let value: String

    var body: some View {
        HStack(alignment: .top, spacing: RekdiSpacing.md) {
            Image(systemName: icon)
                .font(.system(size: 13))
                .foregroundStyle(RekdiColors.textTertiary)
                .frame(width: 16)
            Text(label)
                .font(RekdiFonts.callout)
                .foregroundStyle(RekdiColors.textTertiary)
                .frame(width: 72, alignment: .leading)
            Text(value)
                .font(RekdiFonts.callout)
                .foregroundStyle(RekdiColors.textPrimary)
        }
    }
}

struct ActionButton: View {
    let title: String
    let icon: String
    let isActive: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.system(size: 13, weight: .medium))
                Text(title)
                    .font(RekdiFonts.calloutMed)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 11)
            .foregroundStyle(isActive ? RekdiColors.accent : RekdiColors.textSecondary)
            .background(isActive ? RekdiColors.accentSoft : RekdiColors.surface)
            .clipShape(RoundedRectangle(cornerRadius: RekdiRadius.md))
            .overlay(
                RoundedRectangle(cornerRadius: RekdiRadius.md)
                    .stroke(isActive ? RekdiColors.accent.opacity(0.3) : RekdiColors.separator, lineWidth: 1)
            )
        }
    }
}

// MARK: - Add to List Sheet
struct AddToListSheet: View {
    let vendor: Vendor
    @EnvironmentObject var appState: AppState
    @Environment(\.dismiss) private var dismiss
    @State private var lists: [RankedList] = []
    @State private var isLoading = false

    private let supabase = SupabaseManager.shared.client

    var body: some View {
        NavigationStack {
            List {
                if lists.isEmpty {
                    ContentUnavailableView(
                        "No Lists Yet",
                        systemImage: "list.number",
                        description: Text("Create a list in the Rankings tab first.")
                    )
                } else {
                    ForEach(lists) { list in
                        Button(list.title) {
                            Task { await addToList(list) }
                        }
                    }
                }
            }
            .navigationTitle("Add to List")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
            .task { await loadLists() }
        }
    }

    private func loadLists() async {
        guard let userId = appState.currentUser?.id else { return }
        do {
            lists = try await supabase
                .from("ranked_lists")
                .select()
                .eq("user_id", value: userId.uuidString)
                .order("created_at", ascending: false)
                .execute()
                .value
        } catch { }
    }

    private func addToList(_ list: RankedList) async {
        do {
            let existing: [RankedListItem] = try await supabase
                .from("ranked_list_items")
                .select()
                .eq("list_id", value: list.id.uuidString)
                .order("rank_position", ascending: false)
                .limit(1)
                .execute()
                .value
            let nextRank = (existing.first?.rankPosition ?? 0) + 1
            let item = RankedListItem(
                id: UUID(),
                listId: list.id,
                vendorId: vendor.id,
                rankPosition: nextRank,
                addedAt: Date()
            )
            try await supabase.from("ranked_list_items").insert(item).execute()
            dismiss()
        } catch { }
    }
}

// MARK: - ViewModel
@MainActor
final class VendorProfileViewModel: ObservableObject {
    @Published var photos: [VendorPhoto] = []
    @Published var reviews: [Review] = []
    @Published var saveStatus: SaveStatus?
    @Published var isConfirming = false

    let vendor: Vendor
    private let supabase = SupabaseManager.shared.client

    init(vendor: Vendor) {
        self.vendor = vendor
    }

    func reload() async {
        async let photosTask = loadPhotos()
        async let reviewsTask = loadReviews()
        async let saveTask = loadSaveStatus()
        _ = await (photosTask, reviewsTask, saveTask)
    }

    private func loadPhotos() async {
        do {
            photos = try await supabase
                .from("vendor_photos")
                .select()
                .eq("vendor_id", value: vendor.id.uuidString)
                .order("created_at", ascending: true)
                .execute()
                .value
        } catch { }
    }

    private func loadReviews() async {
        do {
            reviews = try await supabase
                .from("reviews")
                .select()
                .eq("vendor_id", value: vendor.id.uuidString)
                .order("created_at", ascending: false)
                .execute()
                .value
        } catch { }
    }

    private func loadSaveStatus() async {
        do {
            guard let userId = try? await supabase.auth.user().id else { return }
            let saved: [SavedVendor] = try await supabase
                .from("saved_vendors")
                .select()
                .eq("vendor_id", value: vendor.id.uuidString)
                .eq("user_id", value: userId.uuidString)
                .limit(1)
                .execute()
                .value
            saveStatus = saved.first?.status
        } catch { }
    }

    func toggleSave() async {
        do {
            let userId = try await supabase.auth.user().id
            if saveStatus != nil {
                try await supabase
                    .from("saved_vendors")
                    .delete()
                    .eq("vendor_id", value: vendor.id.uuidString)
                    .eq("user_id", value: userId.uuidString)
                    .execute()
                saveStatus = nil
            } else {
                let row: [String: String] = [
                    "user_id": userId.uuidString,
                    "vendor_id": vendor.id.uuidString,
                    "status": SaveStatus.wantToTry.rawValue
                ]
                try await supabase.from("saved_vendors").insert(row).execute()
                saveStatus = .wantToTry
            }
        } catch { }
    }

    func confirmVendor() async {
        guard !isConfirming else { return }
        isConfirming = true
        do {
            let userId = try await supabase.auth.user().id
            let row: [String: String] = [
                "vendor_id": vendor.id.uuidString,
                "user_id": userId.uuidString
            ]
            try await supabase.from("vendor_confirmations").insert(row).execute()
        } catch { }
        isConfirming = false
    }
}
