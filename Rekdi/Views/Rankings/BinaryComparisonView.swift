import SwiftUI

struct BinaryComparisonView: View {
    let newVendor: Vendor
    let existingItems: [RankedListItem]
    let listId: UUID
    let onComplete: () -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var low = 0
    @State private var high: Int
    @State private var mid: Int
    @State private var isSubmitting = false
    @State private var isDone = false

    private let supabase = SupabaseManager.shared.client

    init(newVendor: Vendor, existingItems: [RankedListItem], listId: UUID, onComplete: @escaping () -> Void) {
        self.newVendor = newVendor
        self.existingItems = existingItems
        self.listId = listId
        self.onComplete = onComplete
        _high = State(initialValue: existingItems.count)
        _mid = State(initialValue: existingItems.count / 2)
    }

    var currentOpponent: RankedListItem? {
        guard !existingItems.isEmpty && mid < existingItems.count else { return nil }
        return existingItems[mid]
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                if existingItems.isEmpty || isDone {
                    // No comparisons needed or done
                    VStack(spacing: RekdiSpacing.xl) {
                        Spacer()
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 64))
                            .foregroundStyle(RekdiColors.verified)
                        Text("Rank Assigned!")
                            .font(RekdiFonts.largeTitle)
                            .foregroundStyle(RekdiColors.textPrimary)
                        Text("\(newVendor.displayName) has been ranked at position #\(low + 1).")
                            .font(RekdiFonts.callout)
                            .foregroundStyle(RekdiColors.textSecondary)
                            .multilineTextAlignment(.center)
                        Spacer()
                        RekdiButton("Done") {
                            onComplete()
                            dismiss()
                        }
                        .padding(.horizontal, RekdiSpacing.xl)
                    }
                } else if let opponent = currentOpponent, let opVendor = opponent.vendor {
                    VStack(spacing: RekdiSpacing.xxl) {
                        Text("Which is better?")
                            .font(RekdiFonts.title)
                            .foregroundStyle(RekdiColors.textPrimary)
                            .padding(.top, RekdiSpacing.xxl)

                        // Side by side comparison
                        HStack(spacing: RekdiSpacing.lg) {
                            ComparisonCard(vendor: newVendor, label: "NEW") {
                                // New vendor wins — it ranks above mid
                                high = mid
                                advance()
                            }

                            Text("VS")
                                .font(RekdiFonts.captionMed)
                                .foregroundStyle(RekdiColors.textTertiary)

                            ComparisonCard(vendor: opVendor, label: nil) {
                                // Opponent wins — new vendor ranks below mid
                                low = mid + 1
                                advance()
                            }
                        }
                        .padding(.horizontal, RekdiSpacing.lg)

                        Text("Tap the one you prefer")
                            .font(RekdiFonts.caption)
                            .foregroundStyle(RekdiColors.textTertiary)

                        Spacer()
                    }
                } else {
                    ProgressView()
                }
            }
            .navigationTitle("Rank Vendor")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
        .onAppear {
            if existingItems.isEmpty {
                Task { await insertAtPosition(0) }
            }
        }
    }

    private func advance() {
        if low >= high {
            Task { await insertAtPosition(low) }
        } else {
            mid = (low + high) / 2
        }
    }

    private func insertAtPosition(_ position: Int) async {
        isSubmitting = true
        do {
            // Shift existing items down to make room
            for i in position..<existingItems.count {
                let item = existingItems[i]
                try await supabase
                    .from("ranked_list_items")
                    .update(["rank_position": i + 2])
                    .eq("id", value: item.id.uuidString)
                    .execute()
            }

            // Insert new item at position
            let row: [String: Any] = [
                "list_id": listId.uuidString,
                "vendor_id": newVendor.id.uuidString,
                "rank_position": position + 1
            ]
            try await supabase.from("ranked_list_items").insert(row).execute()
        } catch { }
        isDone = true
        isSubmitting = false
    }
}

struct ComparisonCard: View {
    let vendor: Vendor
    let label: String?
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            VStack(spacing: RekdiSpacing.md) {
                if let label {
                    Text(label)
                        .font(RekdiFonts.small)
                        .foregroundStyle(.white)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        .background(RekdiColors.accent)
                        .clipShape(Capsule())
                }

                ZStack {
                    RoundedRectangle(cornerRadius: RekdiRadius.sm)
                        .fill(RekdiColors.accentSoft)
                        .frame(width: 60, height: 60)
                    Image(systemName: "fork.knife")
                        .font(.system(size: 24))
                        .foregroundStyle(RekdiColors.accent)
                }

                Text(vendor.displayName)
                    .font(RekdiFonts.headline)
                    .foregroundStyle(RekdiColors.textPrimary)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)

                if let cuisine = vendor.cuisine {
                    Text(cuisine)
                        .font(RekdiFonts.caption)
                        .foregroundStyle(RekdiColors.textSecondary)
                }
            }
            .padding(RekdiSpacing.lg)
            .frame(maxWidth: .infinity)
            .background(RekdiColors.surface)
            .clipShape(RoundedRectangle(cornerRadius: RekdiRadius.lg))
            .shadow(color: .black.opacity(0.06), radius: 8, x: 0, y: 2)
        }
    }
}
