import SwiftUI

struct DuplicateCheckView: View {
    @ObservedObject var flow: AddVendorFlowState
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: RekdiSpacing.xl) {
                if flow.isComplete {
                    SuccessView { dismiss() }
                } else if flow.nearbyVendors.isEmpty {
                    // No duplicates — submit directly
                    VStack(alignment: .leading, spacing: RekdiSpacing.md) {
                        Text("No Nearby Vendors Found")
                            .font(RekdiFonts.title2)
                            .foregroundStyle(RekdiColors.textPrimary)
                        Text("No existing vendors were found within 50 meters of your pin. Ready to submit!")
                            .font(RekdiFonts.callout)
                            .foregroundStyle(RekdiColors.textSecondary)
                    }

                    if let error = flow.submissionError {
                        Text(error)
                            .font(RekdiFonts.caption)
                            .foregroundStyle(RekdiColors.destructive)
                    }

                    RekdiButton("Submit Vendor", isLoading: flow.isSubmitting) {
                        Task { await flow.submitNewVendor() }
                    }

                    RekdiButton("Back", style: .ghost) { flow.prevStep() }
                } else {
                    // Show nearby vendors
                    VStack(alignment: .leading, spacing: RekdiSpacing.sm) {
                        Text("Similar Vendors Nearby")
                            .font(RekdiFonts.title2)
                            .foregroundStyle(RekdiColors.textPrimary)
                        Text("We found \(flow.nearbyVendors.count) vendor(s) within 50 meters. Is this the same place?")
                            .font(RekdiFonts.callout)
                            .foregroundStyle(RekdiColors.textSecondary)
                    }

                    ForEach(flow.nearbyVendors) { vendor in
                        NavigationLink(destination: VendorProfileView(vendor: vendor)) {
                            DuplicateVendorCard(vendor: vendor)
                        }
                        .buttonStyle(.plain)
                    }

                    Divider()

                    Text("Not the same place?")
                        .font(RekdiFonts.bodyMedium)
                        .foregroundStyle(RekdiColors.textPrimary)

                    if let error = flow.submissionError {
                        Text(error)
                            .font(RekdiFonts.caption)
                            .foregroundStyle(RekdiColors.destructive)
                    }

                    RekdiButton("Submit as New Vendor", isLoading: flow.isSubmitting) {
                        Task { await flow.submitNewVendor() }
                    }

                    RekdiButton("Back", style: .ghost) { flow.prevStep() }
                }
            }
            .padding(RekdiSpacing.xl)
        }
        .background(RekdiColors.background)
    }
}

struct DuplicateVendorCard: View {
    let vendor: Vendor

    var body: some View {
        HStack(spacing: RekdiSpacing.md) {
            ZStack {
                RoundedRectangle(cornerRadius: RekdiRadius.sm)
                    .fill(RekdiColors.accentSoft)
                    .frame(width: 52, height: 52)
                Image(systemName: "fork.knife")
                    .foregroundStyle(RekdiColors.accent)
            }

            VStack(alignment: .leading, spacing: RekdiSpacing.xs) {
                Text(vendor.displayName)
                    .font(RekdiFonts.headline)
                    .foregroundStyle(RekdiColors.textPrimary)
                HStack(spacing: 6) {
                    if let cuisine = vendor.cuisine {
                        Text(cuisine).font(RekdiFonts.caption)
                    }
                    if let locality = vendor.locality {
                        Text("· \(locality)").font(RekdiFonts.caption)
                    }
                }
                .foregroundStyle(RekdiColors.textSecondary)
                VerificationBadge(isVerified: vendor.isVerified)
            }
            Spacer()
            Image(systemName: "chevron.right")
                .font(.system(size: 12))
                .foregroundStyle(RekdiColors.textTertiary)
        }
        .padding(RekdiSpacing.lg)
        .background(RekdiColors.surface)
        .clipShape(RoundedRectangle(cornerRadius: RekdiRadius.md))
        .overlay(
            RoundedRectangle(cornerRadius: RekdiRadius.md)
                .stroke(RekdiColors.separator, lineWidth: 1)
        )
    }
}

struct SuccessView: View {
    let onDone: () -> Void

    var body: some View {
        VStack(spacing: RekdiSpacing.xl) {
            Spacer()
            VStack(spacing: RekdiSpacing.lg) {
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 64))
                    .foregroundStyle(RekdiColors.verified)
                Text("Vendor Added!")
                    .font(RekdiFonts.largeTitle)
                    .foregroundStyle(RekdiColors.textPrimary)
                Text("Thanks for contributing to Rekdi. Your vendor will appear on the map shortly.")
                    .font(RekdiFonts.callout)
                    .foregroundStyle(RekdiColors.textSecondary)
                    .multilineTextAlignment(.center)
            }
            Spacer()
            RekdiButton("Done") { onDone() }
        }
    }
}
