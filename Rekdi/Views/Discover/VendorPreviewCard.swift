import SwiftUI

struct VendorPreviewCard: View {
    let vendor: Vendor
    @StateObject private var locationManager = LocationManager.shared
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 0) {
                // Header
                HStack(alignment: .top, spacing: RekdiSpacing.md) {
                    ZStack {
                        RoundedRectangle(cornerRadius: RekdiRadius.sm)
                            .fill(RekdiColors.accentSoft)
                            .frame(width: 64, height: 64)
                        Image(systemName: "fork.knife")
                            .font(.system(size: 24))
                            .foregroundStyle(RekdiColors.accent)
                    }

                    VStack(alignment: .leading, spacing: RekdiSpacing.xs) {
                        Text(vendor.displayName)
                            .font(RekdiFonts.title2)
                            .foregroundStyle(RekdiColors.textPrimary)
                            .lineLimit(1)

                        if let cuisine = vendor.cuisine {
                            Text(cuisine)
                                .font(RekdiFonts.callout)
                                .foregroundStyle(RekdiColors.textSecondary)
                        }

                        HStack(spacing: RekdiSpacing.sm) {
                            VerificationBadge(isVerified: vendor.isVerified)
                            if let dist = locationManager.formattedDistance(to: vendor.coordinate) {
                                Text(dist)
                                    .font(RekdiFonts.caption)
                                    .foregroundStyle(RekdiColors.textTertiary)
                            }
                        }
                    }
                    Spacer()
                }
                .padding(RekdiSpacing.xl)

                Divider().padding(.horizontal, RekdiSpacing.xl)

                // Details row
                HStack(spacing: RekdiSpacing.xl) {
                    if let locality = vendor.locality {
                        Label(locality, systemImage: "mappin.and.ellipse")
                    }
                    if let price = vendor.priceRange {
                        Label(price, systemImage: "indianrupeesign.circle")
                    }
                    if vendor.confirmationCount > 0 {
                        Label("\(vendor.confirmationCount) seen", systemImage: "eye.fill")
                    }
                }
                .font(RekdiFonts.caption)
                .foregroundStyle(RekdiColors.textSecondary)
                .padding(.horizontal, RekdiSpacing.xl)
                .padding(.vertical, RekdiSpacing.md)

                Spacer()

                // CTA
                NavigationLink(destination: VendorProfileView(vendor: vendor)) {
                    Text("View Full Profile")
                        .font(RekdiFonts.bodyMedium)
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(RekdiColors.accent)
                        .clipShape(RoundedRectangle(cornerRadius: RekdiRadius.md))
                }
                .simultaneousGesture(TapGesture().onEnded { dismiss() })
                .padding(.horizontal, RekdiSpacing.xl)
                .padding(.bottom, RekdiSpacing.xl)
            }
            .background(RekdiColors.background)
        }
    }
}
