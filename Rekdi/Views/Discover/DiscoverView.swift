import SwiftUI

struct DiscoverView: View {
    @StateObject private var viewModel = DiscoverViewModel()
    @State private var showingVendor: Vendor?

    var body: some View {
        NavigationStack {
            ZStack(alignment: .top) {
                if viewModel.viewMode == .map {
                    VendorMapView(
                        vendors: viewModel.filteredVendors,
                        selectedVendor: $showingVendor
                    )
                    .ignoresSafeArea(edges: .top)
                } else {
                    VendorListView(
                        vendors: viewModel.filteredVendors,
                        selectedVendor: $showingVendor
                    )
                }

                VStack(spacing: 0) {
                    // Top control bar
                    HStack {
                        Text("Discover")
                            .font(RekdiFonts.title)
                            .foregroundStyle(RekdiColors.textPrimary)
                        Spacer()
                        ViewModeToggle(mode: $viewModel.viewMode)
                    }
                    .padding(.horizontal, RekdiSpacing.lg)
                    .padding(.top, 56)
                    .padding(.bottom, RekdiSpacing.sm)
                    .background(.regularMaterial)

                    FilterBarView(
                        selectedCuisine: $viewModel.filterCuisine,
                        selectedLocality: $viewModel.filterLocality,
                        verifiedOnly: $viewModel.filterVerifiedOnly,
                        localities: viewModel.availableLocalities
                    )
                }
            }
            .navigationBarHidden(true)
            .sheet(item: $showingVendor) { vendor in
                VendorPreviewCard(vendor: vendor)
                    .presentationDetents([.height(320)])
                    .presentationDragIndicator(.visible)
            }
            .task { await viewModel.loadVendors() }
        }
    }
}

// MARK: - View Mode Toggle
struct ViewModeToggle: View {
    @Binding var mode: DiscoverViewModel.ViewMode

    var body: some View {
        HStack(spacing: 0) {
            ForEach(DiscoverViewModel.ViewMode.allCases, id: \.self) { m in
                Button {
                    mode = m
                } label: {
                    Image(systemName: m.icon)
                        .font(.system(size: 14, weight: .medium))
                        .foregroundStyle(mode == m ? .white : RekdiColors.textSecondary)
                        .frame(width: 36, height: 30)
                        .background(mode == m ? RekdiColors.accent : Color.clear)
                }
            }
        }
        .background(RekdiColors.surface)
        .clipShape(RoundedRectangle(cornerRadius: RekdiRadius.sm))
        .overlay(
            RoundedRectangle(cornerRadius: RekdiRadius.sm)
                .stroke(RekdiColors.separator, lineWidth: 1)
        )
    }
}

// MARK: - ViewModel
@MainActor
final class DiscoverViewModel: ObservableObject {
    enum ViewMode: CaseIterable { case map, list
        var icon: String { self == .map ? "map.fill" : "list.bullet" }
    }

    @Published var vendors: [Vendor] = []
    @Published var viewMode: ViewMode = .map
    @Published var filterCuisine: String? = nil
    @Published var filterLocality: String? = nil
    @Published var filterVerifiedOnly = false
    @Published var isLoading = false

    private let supabase = SupabaseManager.shared.client

    var availableLocalities: [String] {
        Array(Set(vendors.compactMap(\.locality))).sorted()
    }

    var filteredVendors: [Vendor] {
        vendors.filter { vendor in
            if filterVerifiedOnly && !vendor.isVerified { return false }
            if let cuisine = filterCuisine, vendor.cuisine != cuisine { return false }
            if let locality = filterLocality, vendor.locality != locality { return false }
            return true
        }
    }

    func loadVendors() async {
        isLoading = true
        do {
            vendors = try await supabase
                .from("vendors")
                .select()
                .order("created_at", ascending: false)
                .execute()
                .value
        } catch {
            print("Failed to load vendors: \(error)")
        }
        isLoading = false
    }
}
