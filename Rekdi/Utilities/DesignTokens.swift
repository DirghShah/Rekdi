import SwiftUI

// MARK: - Colors
enum RekdiColors {
    static let background     = Color("Background",      bundle: nil).fallback(Color(red: 0.980, green: 0.969, blue: 0.953))
    static let surface        = Color("Surface",         bundle: nil).fallback(Color.white)
    static let surfaceElevated = Color("SurfaceElevated", bundle: nil).fallback(Color(red: 0.996, green: 0.992, blue: 0.984))
    static let accent         = Color("AccentColor")
    static let accentSoft     = Color(red: 0.827, green: 0.600, blue: 0.129).opacity(0.15)
    static let textPrimary    = Color(red: 0.133, green: 0.106, blue: 0.082)
    static let textSecondary  = Color(red: 0.467, green: 0.424, blue: 0.376)
    static let textTertiary   = Color(red: 0.667, green: 0.631, blue: 0.592)
    static let separator      = Color(red: 0.886, green: 0.871, blue: 0.847)
    static let verified       = Color(red: 0.204, green: 0.659, blue: 0.325)
    static let unverified     = Color(red: 0.667, green: 0.631, blue: 0.592)
    static let destructive    = Color(red: 0.839, green: 0.247, blue: 0.200)
    static let starFill       = Color(red: 0.984, green: 0.729, blue: 0.098)
}

private extension Color {
    func fallback(_ color: Color) -> Color { self }
}

// MARK: - Typography
enum RekdiFonts {
    static let largeTitle  = Font.system(size: 28, weight: .bold,     design: .default)
    static let title       = Font.system(size: 22, weight: .semibold, design: .default)
    static let title2      = Font.system(size: 18, weight: .semibold, design: .default)
    static let headline    = Font.system(size: 16, weight: .semibold, design: .default)
    static let body        = Font.system(size: 15, weight: .regular,  design: .default)
    static let bodyMedium  = Font.system(size: 15, weight: .medium,   design: .default)
    static let callout     = Font.system(size: 14, weight: .regular,  design: .default)
    static let calloutMed  = Font.system(size: 14, weight: .medium,   design: .default)
    static let caption     = Font.system(size: 13, weight: .regular,  design: .default)
    static let captionMed  = Font.system(size: 13, weight: .medium,   design: .default)
    static let small       = Font.system(size: 11, weight: .medium,   design: .default)
}

// MARK: - Spacing
enum RekdiSpacing {
    static let xs:  CGFloat = 4
    static let sm:  CGFloat = 8
    static let md:  CGFloat = 12
    static let lg:  CGFloat = 16
    static let xl:  CGFloat = 20
    static let xxl: CGFloat = 24
    static let xxxl: CGFloat = 32
}

// MARK: - Corner Radius
enum RekdiRadius {
    static let sm:   CGFloat = 8
    static let md:   CGFloat = 12
    static let lg:   CGFloat = 16
    static let xl:   CGFloat = 20
    static let full: CGFloat = 999
}

// MARK: - Reusable Components

struct RekdiCard<Content: View>: View {
    let content: () -> Content

    init(@ViewBuilder content: @escaping () -> Content) {
        self.content = content
    }

    var body: some View {
        content()
            .background(RekdiColors.surface)
            .clipShape(RoundedRectangle(cornerRadius: RekdiRadius.lg))
            .shadow(color: .black.opacity(0.06), radius: 8, x: 0, y: 2)
    }
}

struct VerificationBadge: View {
    let isVerified: Bool

    var body: some View {
        HStack(spacing: 3) {
            Image(systemName: isVerified ? "checkmark.seal.fill" : "clock.fill")
                .font(.system(size: 9, weight: .semibold))
            Text(isVerified ? "Verified" : "Unverified")
                .font(RekdiFonts.small)
        }
        .foregroundStyle(isVerified ? RekdiColors.verified : RekdiColors.unverified)
        .padding(.horizontal, 7)
        .padding(.vertical, 3)
        .background(
            (isVerified ? RekdiColors.verified : RekdiColors.unverified).opacity(0.1)
        )
        .clipShape(Capsule())
    }
}

struct RekdiButton: View {
    let title: String
    let style: ButtonStyle
    let isLoading: Bool
    let action: () -> Void

    enum ButtonStyle { case primary, secondary, ghost }

    init(_ title: String, style: ButtonStyle = .primary, isLoading: Bool = false, action: @escaping () -> Void) {
        self.title = title
        self.style = style
        self.isLoading = isLoading
        self.action = action
    }

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                if isLoading {
                    ProgressView()
                        .progressViewStyle(.circular)
                        .tint(style == .primary ? .white : RekdiColors.accent)
                        .scaleEffect(0.85)
                }
                Text(title)
                    .font(RekdiFonts.bodyMedium)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(buttonBackground)
            .foregroundStyle(buttonForeground)
            .clipShape(RoundedRectangle(cornerRadius: RekdiRadius.md))
            .overlay(
                RoundedRectangle(cornerRadius: RekdiRadius.md)
                    .stroke(style == .secondary ? RekdiColors.accent : .clear, lineWidth: 1.5)
            )
        }
        .disabled(isLoading)
    }

    @ViewBuilder
    private var buttonBackground: some View {
        switch style {
        case .primary:   RekdiColors.accent
        case .secondary: Color.clear
        case .ghost:     Color.clear
        }
    }

    private var buttonForeground: Color {
        switch style {
        case .primary:   .white
        case .secondary: RekdiColors.accent
        case .ghost:     RekdiColors.textSecondary
        }
    }
}

struct RekdiTextField: View {
    let placeholder: String
    @Binding var text: String
    var keyboardType: UIKeyboardType = .default

    var body: some View {
        TextField(placeholder, text: $text)
            .keyboardType(keyboardType)
            .font(RekdiFonts.body)
            .padding(RekdiSpacing.lg)
            .background(RekdiColors.surface)
            .clipShape(RoundedRectangle(cornerRadius: RekdiRadius.md))
            .overlay(
                RoundedRectangle(cornerRadius: RekdiRadius.md)
                    .stroke(RekdiColors.separator, lineWidth: 1)
            )
    }
}

struct VendorTypeBadge: View {
    let type: String

    var body: some View {
        Text(type.replacingOccurrences(of: "_", with: " ").capitalized)
            .font(RekdiFonts.small)
            .foregroundStyle(RekdiColors.textSecondary)
            .padding(.horizontal, 8)
            .padding(.vertical, 3)
            .background(RekdiColors.separator.opacity(0.5))
            .clipShape(Capsule())
    }
}

struct StarRatingView: View {
    let rating: Int
    let maxRating: Int = 5

    var body: some View {
        HStack(spacing: 2) {
            ForEach(1...maxRating, id: \.self) { star in
                Image(systemName: star <= rating ? "star.fill" : "star")
                    .font(.system(size: 12))
                    .foregroundStyle(star <= rating ? RekdiColors.starFill : RekdiColors.separator)
            }
        }
    }
}
