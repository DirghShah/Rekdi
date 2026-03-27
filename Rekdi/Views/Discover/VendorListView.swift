import SwiftUI

struct VendorListView: View {
    let vendors: [Vendor]
    @Binding var selectedVendor: Vendor?

    @StateObject private var locationManager = LocationManager.shared

    var sortedVendors: [Vendor] {
        guard locationManager.userLocation != nil else { return vendors }
        return vendors.sorted { a, b in
            let distA = locationManager.distance(to: a.coordinate) ?? .infinity
            let distB = locationManager.distance(to: b.coordinate) ?? .infinity
            return distA < distB
        }
    }

    var body: some View {
        ScrollView {
            LazyVStack(spacing: RekdiSpacing.sm) {
                ForEach(sortedVendors) { vendor in
                    NavigationLink(destination: VendorProfileView(vendor: vendor)) {
                        VendorListCard(vendor: vendor)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, RekdiSpacing.lg)
            .padding(.top, 130)
            .padding(.bottom, RekdiSpacing.xl)
        }
        .background(RekdiColors.background)
    }
}

struct VendorListCard: View {
    let vendor: Vendor
    @StateObject private var locationManager = LocationManager.shared

    var body: some View {
        RekdiCard {
            HStack(alignment: .top, spacing: RekdiSpacing.md) {
                // Placeholder image / icon
                ZStack {
                    RoundedRectangle(cornerRadius: RekdiRadius.sm)
                        .fill(RekdiColors.accentSoft)
                        .frame(width: 60, height: 60)
                    Image(systemName: "fork.knife")
                        .font(.system(size: 22))
                        .foregroundStyle(RekdiColors.accent)
                }

                VStack(alignment: .leading, spacing: RekdiSpacing.xs) {
                    HStack(alignment: .top) {
                        Text(vendor.displayName)
                            .font(RekdiFonts.headline)
                            .foregroundStyle(RekdiColors.textPrimary)
                            .lineLimit(1)
                        Spacer()
                        if let dist = locationManager.formattedDistance(to: vendor.coordinate) {
                            Text(dist)
                                .font(RekdiFonts.caption)
                                .foregroundStyle(RekdiColors.textTertiary)
                        }
                    }

                    HStack(spacing: RekdiSpacing.xs) {
                        if let cuisine = vendor.cuisine {
                            Text(cuisine)
                                .font(RekdiFonts.callout)
                                .foregroundStyle(RekdiColors.textSecondary)
                        }
                        if vendor.cuisine != nil && vendor.locality != nil {
                            Text("·")
                                .foregroundStyle(RekdiColors.textTertiary)
                        }
                        if let locality = vendor.locality {
                            Text(locality)
                                .font(RekdiFonts.callout)
                                .foregroundStyle(RekdiColors.textSecondary)
                        }
                    }
                    .lineLimit(1)

                    HStack(spacing: RekdiSpacing.sm) {
                        VerificationBadge(isVerified: vendor.isVerified)
                        VendorTypeBadge(type: vendor.vendorType)
                    }
                }
            }
            .padding(RekdiSpacing.lg)
        }
    }
}
