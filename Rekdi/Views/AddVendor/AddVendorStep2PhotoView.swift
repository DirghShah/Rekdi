import SwiftUI
import PhotosUI

struct AddVendorStep2PhotoView: View {
    @ObservedObject var flow: AddVendorFlowState
    @State private var selectedItems: [PhotosPickerItem] = []

    var body: some View {
        VStack(spacing: RekdiSpacing.xl) {
            // Header
            VStack(alignment: .leading, spacing: RekdiSpacing.sm) {
                Text("Add Photos")
                    .font(RekdiFonts.title2)
                    .foregroundStyle(RekdiColors.textPrimary)
                Text("At least 1 photo is required. Good photos help others find the spot.")
                    .font(RekdiFonts.callout)
                    .foregroundStyle(RekdiColors.textSecondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            // Photo grid
            if flow.selectedImages.isEmpty {
                PhotosPickerButton(selectedItems: $selectedItems) {
                    ZStack {
                        RoundedRectangle(cornerRadius: RekdiRadius.lg)
                            .fill(RekdiColors.accentSoft)
                            .frame(height: 200)
                        VStack(spacing: RekdiSpacing.sm) {
                            Image(systemName: "camera.fill")
                                .font(.system(size: 36))
                                .foregroundStyle(RekdiColors.accent)
                            Text("Tap to add photos")
                                .font(RekdiFonts.calloutMed)
                                .foregroundStyle(RekdiColors.accent)
                        }
                    }
                }
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: RekdiSpacing.sm) {
                        ForEach(Array(flow.selectedImages.enumerated()), id: \.offset) { index, image in
                            ZStack(alignment: .topTrailing) {
                                Image(uiImage: image)
                                    .resizable()
                                    .aspectRatio(contentMode: .fill)
                                    .frame(width: 110, height: 110)
                                    .clipShape(RoundedRectangle(cornerRadius: RekdiRadius.sm))

                                Button {
                                    flow.selectedImages.remove(at: index)
                                } label: {
                                    Image(systemName: "xmark.circle.fill")
                                        .foregroundStyle(.white, .black.opacity(0.6))
                                        .font(.system(size: 20))
                                }
                                .offset(x: 6, y: -6)
                            }
                        }

                        PhotosPickerButton(selectedItems: $selectedItems) {
                            ZStack {
                                RoundedRectangle(cornerRadius: RekdiRadius.sm)
                                    .fill(RekdiColors.accentSoft)
                                    .frame(width: 110, height: 110)
                                Image(systemName: "plus")
                                    .font(.system(size: 28, weight: .medium))
                                    .foregroundStyle(RekdiColors.accent)
                            }
                        }
                    }
                    .padding(.horizontal, 2)
                    .padding(.vertical, 4)
                }
            }

            Spacer()

            // Navigation
            HStack(spacing: RekdiSpacing.md) {
                RekdiButton("Back", style: .secondary) { flow.prevStep() }
                RekdiButton("Next: Vendor Type") {
                    flow.nextStep()
                }
                .disabled(flow.selectedImages.isEmpty)
                .opacity(flow.selectedImages.isEmpty ? 0.5 : 1)
            }
        }
        .padding(RekdiSpacing.xl)
        .onChange(of: selectedItems) { _, newItems in
            Task {
                for item in newItems {
                    if let data = try? await item.loadTransferable(type: Data.self),
                       let image = UIImage(data: data) {
                        flow.selectedImages.append(image)
                    }
                }
                selectedItems = []
            }
        }
    }
}

struct PhotosPickerButton<Label: View>: View {
    @Binding var selectedItems: [PhotosPickerItem]
    let label: () -> Label

    var body: some View {
        PhotosPicker(
            selection: $selectedItems,
            maxSelectionCount: 5,
            matching: .images,
            photoLibrary: .shared()
        ) {
            label()
        }
    }
}
