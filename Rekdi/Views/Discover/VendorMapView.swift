import SwiftUI
import MapKit

struct VendorMapView: View {
    let vendors: [Vendor]
    @Binding var selectedVendor: Vendor?

    @StateObject private var locationManager = LocationManager.shared
    @State private var position: MapCameraPosition = .region(
        MKCoordinateRegion(
            center: CLLocationCoordinate2D(latitude: 19.0760, longitude: 72.8777),
            span: MKCoordinateSpan(latitudeDelta: 0.08, longitudeDelta: 0.08)
        )
    )

    var body: some View {
        Map(position: $position) {
            ForEach(vendors) { vendor in
                Annotation("", coordinate: vendor.coordinate) {
                    VendorPin(vendor: vendor, isSelected: selectedVendor?.id == vendor.id)
                        .onTapGesture {
                            withAnimation(.spring(duration: 0.3)) {
                                selectedVendor = vendor
                            }
                        }
                }
            }

            if locationManager.authorizationStatus == .authorizedWhenInUse ||
               locationManager.authorizationStatus == .authorizedAlways {
                UserAnnotation()
            }
        }
        .mapStyle(.standard(elevation: .flat, emphasis: .muted, pointsOfInterest: .excludingAll))
        .mapControls {
            MapUserLocationButton()
            MapCompass()
        }
        .onAppear {
            locationManager.requestLocationPermission()
            locationManager.startUpdating()
        }
    }
}

struct VendorPin: View {
    let vendor: Vendor
    let isSelected: Bool

    var body: some View {
        ZStack {
            Circle()
                .fill(vendor.isVerified ? RekdiColors.verified : RekdiColors.accent)
                .frame(width: isSelected ? 44 : 32, height: isSelected ? 44 : 32)
                .shadow(color: .black.opacity(0.2), radius: 4, x: 0, y: 2)

            Image(systemName: cuisineIcon(for: vendor.cuisine))
                .font(.system(size: isSelected ? 16 : 12, weight: .semibold))
                .foregroundStyle(.white)
        }
        .animation(.spring(duration: 0.2), value: isSelected)
    }

    private func cuisineIcon(for cuisine: String?) -> String {
        switch cuisine {
        case "Vada Pav", "Pav Bhaji", "Misal Pav":  return "fork.knife"
        case "Juice / Drinks":                        return "cup.and.saucer.fill"
        case "Ice Cream / Kulfi":                     return "snowflake"
        default:                                      return "fork.knife"
        }
    }
}
