import SwiftUI

struct PhotoCarouselView: View {
    let photos: [VendorPhoto]
    @State private var currentIndex = 0

    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            if photos.isEmpty {
                ZStack {
                    RekdiColors.accentSoft
                    VStack(spacing: 8) {
                        Image(systemName: "photo.on.rectangle.angled")
                            .font(.system(size: 40))
                            .foregroundStyle(RekdiColors.accent.opacity(0.5))
                        Text("No photos yet")
                            .font(RekdiFonts.caption)
                            .foregroundStyle(RekdiColors.textTertiary)
                    }
                }
            } else {
                TabView(selection: $currentIndex) {
                    ForEach(Array(photos.enumerated()), id: \.offset) { index, photo in
                        AsyncImage(url: photo.publicURL) { phase in
                            switch phase {
                            case .success(let image):
                                image
                                    .resizable()
                                    .aspectRatio(contentMode: .fill)
                            case .failure:
                                ZStack {
                                    RekdiColors.accentSoft
                                    Image(systemName: "photo")
                                        .foregroundStyle(RekdiColors.textTertiary)
                                }
                            case .empty:
                                ZStack {
                                    RekdiColors.separator
                                    ProgressView()
                                }
                            @unknown default:
                                EmptyView()
                            }
                        }
                        .clipped()
                        .tag(index)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))

                // Page indicator
                if photos.count > 1 {
                    HStack(spacing: 5) {
                        ForEach(0..<photos.count, id: \.self) { i in
                            Circle()
                                .fill(i == currentIndex ? Color.white : Color.white.opacity(0.5))
                                .frame(width: i == currentIndex ? 7 : 5, height: i == currentIndex ? 7 : 5)
                        }
                    }
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(.black.opacity(0.3))
                    .clipShape(Capsule())
                    .padding(.bottom, 12)
                    .padding(.trailing, 12)
                }
            }
        }
        .clipShape(Rectangle())
    }
}
