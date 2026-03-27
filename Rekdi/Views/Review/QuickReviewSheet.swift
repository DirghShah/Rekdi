import SwiftUI
import PhotosUI
import Supabase

struct QuickReviewSheet: View {
    let vendor: Vendor
    let onComplete: () -> Void

    @EnvironmentObject var appState: AppState
    @Environment(\.dismiss) private var dismiss

    @State private var rating = 3
    @State private var dishTried = ""
    @State private var selectedTags: Set<ReviewTag> = []
    @State private var note = ""
    @State private var photoItem: PhotosPickerItem?
    @State private var photoImage: UIImage?
    @State private var isSubmitting = false
    @State private var errorMessage: String?

    private let supabase = SupabaseManager.shared.client

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: RekdiSpacing.xl) {
                    // Vendor name
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Review")
                            .font(RekdiFonts.title2)
                            .foregroundStyle(RekdiColors.textPrimary)
                        Text(vendor.displayName)
                            .font(RekdiFonts.callout)
                            .foregroundStyle(RekdiColors.textSecondary)
                    }

                    // Star Rating
                    VStack(alignment: .leading, spacing: RekdiSpacing.sm) {
                        Text("Rating")
                            .font(RekdiFonts.captionMed)
                            .foregroundStyle(RekdiColors.textSecondary)
                        HStack(spacing: RekdiSpacing.sm) {
                            ForEach(1...5, id: \.self) { star in
                                Button {
                                    rating = star
                                } label: {
                                    Image(systemName: star <= rating ? "star.fill" : "star")
                                        .font(.system(size: 32))
                                        .foregroundStyle(star <= rating ? RekdiColors.starFill : RekdiColors.separator)
                                }
                            }
                        }
                    }

                    // Dish tried
                    LabeledField(label: "Dish Tried", placeholder: "What did you eat?", text: $dishTried)

                    // Tags
                    VStack(alignment: .leading, spacing: RekdiSpacing.sm) {
                        Text("Tags")
                            .font(RekdiFonts.captionMed)
                            .foregroundStyle(RekdiColors.textSecondary)
                        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: RekdiSpacing.sm) {
                            ForEach(ReviewTag.allCases) { tag in
                                TagToggleButton(
                                    tag: tag,
                                    isSelected: selectedTags.contains(tag)
                                ) {
                                    if selectedTags.contains(tag) {
                                        selectedTags.remove(tag)
                                    } else {
                                        selectedTags.insert(tag)
                                    }
                                }
                            }
                        }
                    }

                    // Note
                    VStack(alignment: .leading, spacing: RekdiSpacing.xs) {
                        Text("Short Note (optional)")
                            .font(RekdiFonts.captionMed)
                            .foregroundStyle(RekdiColors.textSecondary)
                        TextField("What made it special?", text: $note, axis: .vertical)
                            .font(RekdiFonts.body)
                            .lineLimit(3...5)
                            .padding(RekdiSpacing.lg)
                            .background(RekdiColors.surface)
                            .clipShape(RoundedRectangle(cornerRadius: RekdiRadius.md))
                            .overlay(
                                RoundedRectangle(cornerRadius: RekdiRadius.md)
                                    .stroke(RekdiColors.separator, lineWidth: 1)
                            )
                    }

                    // Photo
                    VStack(alignment: .leading, spacing: RekdiSpacing.sm) {
                        Text("Photo (optional)")
                            .font(RekdiFonts.captionMed)
                            .foregroundStyle(RekdiColors.textSecondary)

                        PhotosPicker(selection: $photoItem, matching: .images) {
                            if let image = photoImage {
                                Image(uiImage: image)
                                    .resizable()
                                    .aspectRatio(contentMode: .fill)
                                    .frame(height: 120)
                                    .clipShape(RoundedRectangle(cornerRadius: RekdiRadius.sm))
                            } else {
                                ZStack {
                                    RoundedRectangle(cornerRadius: RekdiRadius.sm)
                                        .fill(RekdiColors.accentSoft)
                                        .frame(height: 80)
                                    Label("Add Photo", systemImage: "camera")
                                        .font(RekdiFonts.calloutMed)
                                        .foregroundStyle(RekdiColors.accent)
                                }
                            }
                        }
                        .onChange(of: photoItem) { _, newItem in
                            Task {
                                if let data = try? await newItem?.loadTransferable(type: Data.self) {
                                    photoImage = UIImage(data: data)
                                }
                            }
                        }
                    }

                    if let error = errorMessage {
                        Text(error)
                            .font(RekdiFonts.caption)
                            .foregroundStyle(RekdiColors.destructive)
                    }

                    RekdiButton("Submit Review", isLoading: isSubmitting) {
                        Task { await submitReview() }
                    }
                }
                .padding(RekdiSpacing.xl)
            }
            .background(RekdiColors.background)
            .navigationTitle("Quick Review")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
    }

    private func submitReview() async {
        isSubmitting = true
        errorMessage = nil
        do {
            let userId = try await supabase.auth.user().id

            // Upsert saved_vendor status to tried
            let savedRow: [String: String] = [
                "user_id": userId.uuidString,
                "vendor_id": vendor.id.uuidString,
                "status": SaveStatus.tried.rawValue
            ]
            try await supabase
                .from("saved_vendors")
                .upsert(savedRow, onConflict: "user_id,vendor_id")
                .execute()

            // Upload review photo if present
            var photoPath: String?
            if let image = photoImage, let data = image.jpegData(compressionQuality: 0.8) {
                let path = "\(userId)/reviews/\(vendor.id)_\(Date().timeIntervalSince1970).jpg"
                _ = try? await supabase.storage
                    .from("vendor-photos")
                    .upload(path, data: data, options: FileOptions(contentType: "image/jpeg"))
                photoPath = path
            }

            // Insert review
            struct ReviewInsert: Encodable {
                let vendorId: String
                let userId: String
                let rating: Int
                let dishTried: String?
                let tags: [String]?
                let note: String?
                let photoPath: String?

                enum CodingKeys: String, CodingKey {
                    case vendorId  = "vendor_id"
                    case userId    = "user_id"
                    case rating
                    case dishTried = "dish_tried"
                    case tags
                    case note
                    case photoPath = "photo_path"
                }
            }

            let review = ReviewInsert(
                vendorId: vendor.id.uuidString,
                userId: userId.uuidString,
                rating: rating,
                dishTried: dishTried.isEmpty ? nil : dishTried,
                tags: selectedTags.isEmpty ? nil : selectedTags.map(\.rawValue),
                note: note.isEmpty ? nil : note,
                photoPath: photoPath
            )
            try await supabase.from("reviews").insert(review).execute()

            onComplete()
            dismiss()
        } catch {
            errorMessage = "Could not submit review. Please try again."
        }
        isSubmitting = false
    }
}

struct TagToggleButton: View {
    let tag: ReviewTag
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Text(tag.emoji)
                Text(tag.displayName)
                    .font(RekdiFonts.captionMed)
                    .lineLimit(1)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 9)
            .foregroundStyle(isSelected ? .white : RekdiColors.textSecondary)
            .background(isSelected ? RekdiColors.accent : RekdiColors.surface)
            .clipShape(RoundedRectangle(cornerRadius: RekdiRadius.sm))
            .overlay(
                RoundedRectangle(cornerRadius: RekdiRadius.sm)
                    .stroke(isSelected ? Color.clear : RekdiColors.separator, lineWidth: 1)
            )
        }
    }
}
