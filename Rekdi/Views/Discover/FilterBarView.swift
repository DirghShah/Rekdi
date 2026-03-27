import SwiftUI

struct FilterBarView: View {
    @Binding var selectedCuisine: String?
    @Binding var selectedLocality: String?
    @Binding var verifiedOnly: Bool
    let localities: [String]

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: RekdiSpacing.sm) {
                // Verified toggle
                FilterChip(
                    title: "Verified",
                    icon: "checkmark.seal.fill",
                    isActive: verifiedOnly
                ) {
                    verifiedOnly.toggle()
                }

                // Cuisine picker
                Menu {
                    Button("All Cuisines") { selectedCuisine = nil }
                    Divider()
                    ForEach(CuisineType.allCases, id: \.rawValue) { c in
                        Button(c.rawValue) { selectedCuisine = c.rawValue }
                    }
                } label: {
                    FilterChip(
                        title: selectedCuisine ?? "Cuisine",
                        icon: "fork.knife",
                        isActive: selectedCuisine != nil,
                        hasChevron: true
                    ) {}
                }

                // Locality picker
                if !localities.isEmpty {
                    Menu {
                        Button("All Areas") { selectedLocality = nil }
                        Divider()
                        ForEach(localities, id: \.self) { loc in
                            Button(loc) { selectedLocality = loc }
                        }
                    } label: {
                        FilterChip(
                            title: selectedLocality ?? "Area",
                            icon: "mappin",
                            isActive: selectedLocality != nil,
                            hasChevron: true
                        ) {}
                    }
                }

                // Clear all
                if verifiedOnly || selectedCuisine != nil || selectedLocality != nil {
                    Button("Clear") {
                        verifiedOnly = false
                        selectedCuisine = nil
                        selectedLocality = nil
                    }
                    .font(RekdiFonts.captionMed)
                    .foregroundStyle(RekdiColors.destructive)
                    .padding(.horizontal, RekdiSpacing.md)
                    .padding(.vertical, 7)
                    .background(RekdiColors.destructive.opacity(0.08))
                    .clipShape(Capsule())
                }
            }
            .padding(.horizontal, RekdiSpacing.lg)
            .padding(.vertical, RekdiSpacing.sm)
        }
        .background(.regularMaterial)
    }
}

struct FilterChip: View {
    let title: String
    let icon: String
    let isActive: Bool
    var hasChevron: Bool = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.system(size: 11, weight: .semibold))
                Text(title)
                    .font(RekdiFonts.captionMed)
                    .lineLimit(1)
                if hasChevron {
                    Image(systemName: "chevron.down")
                        .font(.system(size: 9, weight: .semibold))
                }
            }
            .foregroundStyle(isActive ? .white : RekdiColors.textSecondary)
            .padding(.horizontal, RekdiSpacing.md)
            .padding(.vertical, 7)
            .background(isActive ? RekdiColors.accent : RekdiColors.surface)
            .clipShape(Capsule())
            .overlay(Capsule().stroke(isActive ? Color.clear : RekdiColors.separator, lineWidth: 1))
        }
    }
}
