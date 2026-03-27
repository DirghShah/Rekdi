import SwiftUI

struct AddVendorStep4DetailsView: View {
    @ObservedObject var flow: AddVendorFlowState

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: RekdiSpacing.xl) {
                VStack(alignment: .leading, spacing: RekdiSpacing.sm) {
                    Text("Details")
                        .font(RekdiFonts.title2)
                        .foregroundStyle(RekdiColors.textPrimary)
                    Text("All fields are optional but help others find this place.")
                        .font(RekdiFonts.callout)
                        .foregroundStyle(RekdiColors.textSecondary)
                }

                VStack(spacing: RekdiSpacing.lg) {
                    LabeledField(label: "Vendor Name", placeholder: "e.g. Arun Bhaiya's Vada Pav", text: $flow.name)
                    LabeledField(label: "Locality / Area", placeholder: "e.g. Dadar, Andheri West", text: $flow.locality)
                    LabeledField(label: "Landmark", placeholder: "e.g. Near station exit gate 2", text: $flow.landmark)
                    LabeledField(label: "Timings", placeholder: "e.g. 7am–2pm, Mon–Sat", text: $flow.operatingHours)

                    // Price Range
                    VStack(alignment: .leading, spacing: RekdiSpacing.sm) {
                        Text("Price Range")
                            .font(RekdiFonts.captionMed)
                            .foregroundStyle(RekdiColors.textSecondary)
                        HStack(spacing: RekdiSpacing.sm) {
                            ForEach(PriceRange.allCases, id: \.rawValue) { range in
                                Button {
                                    flow.priceRange = range.rawValue
                                } label: {
                                    VStack(spacing: 2) {
                                        Text(range.rawValue)
                                            .font(RekdiFonts.headline)
                                        Text(range.description)
                                            .font(RekdiFonts.small)
                                    }
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 10)
                                    .foregroundStyle(flow.priceRange == range.rawValue ? .white : RekdiColors.textSecondary)
                                    .background(flow.priceRange == range.rawValue ? RekdiColors.accent : RekdiColors.surface)
                                    .clipShape(RoundedRectangle(cornerRadius: RekdiRadius.sm))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: RekdiRadius.sm)
                                            .stroke(flow.priceRange == range.rawValue ? Color.clear : RekdiColors.separator, lineWidth: 1)
                                    )
                                }
                            }
                        }
                    }
                }

                if let error = flow.submissionError {
                    Text(error)
                        .font(RekdiFonts.caption)
                        .foregroundStyle(RekdiColors.destructive)
                }

                HStack(spacing: RekdiSpacing.md) {
                    RekdiButton("Back", style: .secondary) { flow.prevStep() }
                    RekdiButton("Check for Duplicates", isLoading: flow.isSubmitting) {
                        Task { await flow.checkForDuplicates() }
                    }
                }
            }
            .padding(RekdiSpacing.xl)
        }
        .background(RekdiColors.background)
    }
}

struct LabeledField: View {
    let label: String
    let placeholder: String
    @Binding var text: String

    var body: some View {
        VStack(alignment: .leading, spacing: RekdiSpacing.xs) {
            Text(label)
                .font(RekdiFonts.captionMed)
                .foregroundStyle(RekdiColors.textSecondary)
            RekdiTextField(placeholder: placeholder, text: $text)
        }
    }
}
