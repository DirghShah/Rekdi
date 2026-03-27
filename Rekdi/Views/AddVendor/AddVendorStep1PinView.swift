import SwiftUI
import MapKit

struct AddVendorStep1PinView: View {
    @ObservedObject var flow: AddVendorFlowState
    @StateObject private var locationManager = LocationManager.shared
    @State private var position: MapCameraPosition = .region(
        MKCoordinateRegion(
            center: CLLocationCoordinate2D(latitude: 19.0760, longitude: 72.8777),
            span: MKCoordinateSpan(latitudeDelta: 0.02, longitudeDelta: 0.02)
        )
    )
    @State private var pinCoordinate = CLLocationCoordinate2D(latitude: 19.0760, longitude: 72.8777)
    @State private var isDragging = false

    var body: some View {
        VStack(spacing: 0) {
            // Instructions
            VStack(alignment: .leading, spacing: RekdiSpacing.sm) {
                Text("Drop a Pin")
                    .font(RekdiFonts.title2)
                    .foregroundStyle(RekdiColors.textPrimary)
                Text("Drag the map or tap to place the vendor's location.")
                    .font(RekdiFonts.callout)
                    .foregroundStyle(RekdiColors.textSecondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, RekdiSpacing.xl)
            .padding(.bottom, RekdiSpacing.md)

            // Map with center pin
            ZStack {
                MapReader { proxy in
                    Map(position: $position) {
                        if locationManager.authorizationStatus == .authorizedWhenInUse {
                            UserAnnotation()
                        }
                    }
                    .mapStyle(.standard(elevation: .flat, emphasis: .muted, pointsOfInterest: .excludingAll))
                    .onTapGesture { screenPoint in
                        if let coord = proxy.convert(screenPoint, from: .local) {
                            pinCoordinate = coord
                            position = .region(MKCoordinateRegion(
                                center: coord,
                                span: MKCoordinateSpan(latitudeDelta: 0.005, longitudeDelta: 0.005)
                            ))
                        }
                    }
                }

                // Center crosshair pin
                VStack(spacing: 0) {
                    Image(systemName: "mappin.circle.fill")
                        .font(.system(size: 36))
                        .foregroundStyle(RekdiColors.accent)
                    Rectangle()
                        .fill(RekdiColors.accent)
                        .frame(width: 2, height: 8)
                }
                .shadow(radius: 4)
            }
            .frame(maxHeight: .infinity)
            .onAppear {
                locationManager.requestLocationPermission()
            }
            .onChange(of: position) { _, newPos in
                if case .region(let region) = newPos {
                    pinCoordinate = region.center
                }
            }

            // Use current location
            VStack(spacing: RekdiSpacing.md) {
                if let userLoc = locationManager.userLocation {
                    Button {
                        pinCoordinate = userLoc.coordinate
                        position = .region(MKCoordinateRegion(
                            center: userLoc.coordinate,
                            span: MKCoordinateSpan(latitudeDelta: 0.005, longitudeDelta: 0.005)
                        ))
                    } label: {
                        Label("Use My Location", systemImage: "location.fill")
                            .font(RekdiFonts.calloutMed)
                            .foregroundStyle(RekdiColors.accent)
                    }
                }

                RekdiButton("Next: Add Photo") {
                    flow.pinCoordinate = pinCoordinate
                    flow.nextStep()
                }
            }
            .padding(RekdiSpacing.xl)
        }
    }
}
