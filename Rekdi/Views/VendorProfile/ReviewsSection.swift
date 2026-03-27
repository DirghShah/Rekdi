import SwiftUI

struct ReviewsSection: View {
    let reviews: [Review]
    let vendorId: UUID

    var averageRating: Double {
        guard !reviews.isEmpty else { return 0 }
        return Double(reviews.reduce(0) { $0 + $1.rating }) / Double(reviews.count)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: RekdiSpacing.lg) {
            // Header
            HStack {
                Text("Reviews")
                    .font(RekdiFonts.title2)
                    .foregroundStyle(RekdiColors.textPrimary)
                Spacer()
                if !reviews.isEmpty {
                    HStack(spacing: 4) {
                        Image(systemName: "star.fill")
                            .font(.system(size: 13))
                            .foregroundStyle(RekdiColors.starFill)
                        Text(String(format: "%.1f", averageRating))
                            .font(RekdiFonts.calloutMed)
                            .foregroundStyle(RekdiColors.textPrimary)
                        Text("(\(reviews.count))")
                            .font(RekdiFonts.caption)
                            .foregroundStyle(RekdiColors.textTertiary)
                    }
                }
            }

            if reviews.isEmpty {
                Text("No reviews yet. Be the first!")
                    .font(RekdiFonts.callout)
                    .foregroundStyle(RekdiColors.textTertiary)
                    .padding(.vertical, RekdiSpacing.md)
            } else {
                ForEach(reviews) { review in
                    ReviewCard(review: review)
                }
            }
        }
    }
}

struct ReviewCard: View {
    let review: Review

    var body: some View {
        VStack(alignment: .leading, spacing: RekdiSpacing.sm) {
            HStack {
                StarRatingView(rating: review.rating)
                Spacer()
                Text(review.createdAt, style: .date)
                    .font(RekdiFonts.caption)
                    .foregroundStyle(RekdiColors.textTertiary)
            }

            if let dish = review.dishTried, !dish.isEmpty {
                Text("Tried: \(dish)")
                    .font(RekdiFonts.calloutMed)
                    .foregroundStyle(RekdiColors.textPrimary)
            }

            if let tags = review.tags, !tags.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 6) {
                        ForEach(tags, id: \.self) { tag in
                            if let reviewTag = ReviewTag(rawValue: tag) {
                                Text("\(reviewTag.emoji) \(reviewTag.displayName)")
                                    .font(RekdiFonts.small)
                                    .foregroundStyle(RekdiColors.textSecondary)
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 3)
                                    .background(RekdiColors.separator.opacity(0.5))
                                    .clipShape(Capsule())
                            }
                        }
                    }
                }
            }

            if let note = review.note, !note.isEmpty {
                Text(note)
                    .font(RekdiFonts.callout)
                    .foregroundStyle(RekdiColors.textSecondary)
                    .lineLimit(3)
            }
        }
        .padding(RekdiSpacing.lg)
        .background(RekdiColors.surface)
        .clipShape(RoundedRectangle(cornerRadius: RekdiRadius.md))
    }
}
