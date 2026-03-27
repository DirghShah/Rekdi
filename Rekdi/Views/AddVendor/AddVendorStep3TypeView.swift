import SwiftUI

struct AddVendorStep3TypeView: View {
    @ObservedObject var flow: AddVendorFlowState

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: RekdiSpacing.xl) {
                // Vendor Type
                VStack(alignment: .leading, spacing: RekdiSpacing.md) {
                    Text("Vendor Type")
                        .font(RekdiFonts.title2)
                        .foregroundStyle(RekdiColors.textPrimary)

                    ForEach(VendorType.allCases, id: \.rawValue) { type in
                        SelectionRow(
                            icon: type.icon,
                            title: type.displayName,
                            isSelected: flow.vendorType == type
                        ) {
                            flow.vendorType = type
                        }
                    }
                }

                Divider()

                // Cuisine
                VStack(alignment: .leading, spacing: RekdiSpacing.md) {
                    Text("Cuisine")
                        .font(RekdiFonts.title2)
                        .foregroundStyle(RekdiColors.textPrimary)

                    LazyVGrid(columns: [
                        GridItem(.flexible()),
                        GridItem(.flexible())
                    ], spacing: RekdiSpacing.sm) {
                        ForEach(CuisineType.allCases, id: \.rawValue) { cuisine in
                            CuisineChip(
                                name: cuisine.rawValue,
                                isSelected: flow.cuisine == cuisine.rawValue
                            ) {
                                flow.cuisine = cuisine.rawValue
                            }
                        }
                    }
                }

                // Navigation
                HStack(spacing: RekdiSpacing.md) {
                    RekdiButton("Back", style: .secondary) { flow.prevStep() }
                    RekdiButton("Next: Details") { flow.nextStep() }
                }
            }
            .padding(RekdiSpacing.xl)
        }
        .background(RekdiColors.background)
    }
}

struct SelectionRow: View {
    let icon: String
    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: RekdiSpacing.md) {
                Image(systemName: icon)
                    .font(.system(size: 16))
                    .foregroundStyle(isSelected ? RekdiColors.accent : RekdiColors.textSecondary)
                    .frame(width: 24)
                Text(title)
                    .font(RekdiFonts.bodyMedium)
                    .foregroundStyle(isSelected ? RekdiColors.accent : RekdiColors.textPrimary)
                Spacer()
                if isSelected {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundStyle(RekdiColors.accent)
                }
            }
            .padding(RekdiSpacing.lg)
            .background(isSelected ? RekdiColors.accentSoft : RekdiColors.surface)
            .clipShape(RoundedRectangle(cornerRadius: RekdiRadius.md))
            .overlay(
                RoundedRectangle(cornerRadius: RekdiRadius.md)
                    .stroke(isSelected ? RekdiColors.accent.opacity(0.4) : RekdiColors.separator, lineWidth: 1)
            )
        }
    }
}

struct CuisineChip: View {
    let name: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(name)
                .font(RekdiFonts.captionMed)
                .foregroundStyle(isSelected ? .white : RekdiColors.textSecondary)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 10)
                .background(isSelected ? RekdiColors.accent : RekdiColors.surface)
                .clipShape(RoundedRectangle(cornerRadius: RekdiRadius.sm))
                .overlay(
                    RoundedRectangle(cornerRadius: RekdiRadius.sm)
                        .stroke(isSelected ? Color.clear : RekdiColors.separator, lineWidth: 1)
                )
        }
    }
}
