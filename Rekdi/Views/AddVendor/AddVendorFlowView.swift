import SwiftUI
import CoreLocation

struct AddVendorFlowView: View {
    @StateObject private var flow = AddVendorFlowState()

    var body: some View {
        NavigationStack {
            ZStack {
                RekdiColors.background.ignoresSafeArea()

                VStack(spacing: 0) {
                    // Progress bar
                    if flow.currentStep < 4 {
                        StepProgressBar(currentStep: flow.currentStep, totalSteps: 4)
                            .padding(RekdiSpacing.xl)
                    }

                    switch flow.currentStep {
                    case 0: AddVendorStep1PinView(flow: flow)
                    case 1: AddVendorStep2PhotoView(flow: flow)
                    case 2: AddVendorStep3TypeView(flow: flow)
                    case 3: AddVendorStep4DetailsView(flow: flow)
                    case 4: DuplicateCheckView(flow: flow)
                    default: AddVendorStep1PinView(flow: flow)
                    }
                }
            }
            .navigationTitle("Add Vendor")
            .navigationBarTitleDisplayMode(.inline)
        }
        .tint(RekdiColors.accent)
    }
}

struct StepProgressBar: View {
    let currentStep: Int
    let totalSteps: Int

    var body: some View {
        HStack(spacing: RekdiSpacing.sm) {
            ForEach(0..<totalSteps, id: \.self) { i in
                Capsule()
                    .fill(i <= currentStep ? RekdiColors.accent : RekdiColors.separator)
                    .frame(height: 4)
                    .animation(.easeInOut, value: currentStep)
            }
        }
    }
}

// MARK: - Shared Flow State
@MainActor
final class AddVendorFlowState: ObservableObject {
    @Published var currentStep = 0

    // Step 1
    @Published var pinCoordinate: CLLocationCoordinate2D?

    // Step 2
    @Published var selectedImages: [UIImage] = []
    @Published var uploadedPhotoPaths: [String] = []

    // Step 3
    @Published var vendorType: VendorType = .cart
    @Published var cuisine: String = CuisineType.vada.rawValue

    // Step 4
    @Published var name = ""
    @Published var landmark = ""
    @Published var locality = ""
    @Published var operatingHours = ""
    @Published var priceRange = PriceRange.cheap.rawValue

    // Duplicate check
    @Published var nearbyVendors: [Vendor] = []
    @Published var isSubmitting = false
    @Published var submissionError: String?
    @Published var isComplete = false

    private let supabase = SupabaseManager.shared.client

    func nextStep() {
        withAnimation(.easeInOut(duration: 0.25)) {
            currentStep += 1
        }
    }

    func prevStep() {
        guard currentStep > 0 else { return }
        withAnimation(.easeInOut(duration: 0.25)) {
            currentStep -= 1
        }
    }

    func checkForDuplicates() async {
        guard let coord = pinCoordinate else { return }
        do {
            let all: [Vendor] = try await supabase
                .from("vendors")
                .select()
                .execute()
                .value

            // Filter to within ~50m using Haversine approximation
            nearbyVendors = all.filter { vendor in
                let d = haversineDistance(
                    lat1: coord.latitude, lon1: coord.longitude,
                    lat2: vendor.latitude, lon2: vendor.longitude
                )
                return d <= 50
            }

            currentStep = 4
        } catch {
            submissionError = "Could not check for duplicates."
        }
    }

    func submitNewVendor() async {
        guard let coord = pinCoordinate else { return }
        isSubmitting = true
        submissionError = nil

        do {
            let userId = try await supabase.auth.user().id
            var vendor = NewVendorPayload(
                vendorType: vendorType.rawValue,
                cuisine: cuisine,
                latitude: coord.latitude,
                longitude: coord.longitude,
                isVerified: false,
                confirmationCount: 0,
                createdBy: userId.uuidString
            )
            if !name.trimmingCharacters(in: .whitespaces).isEmpty {
                vendor.name = name.trimmingCharacters(in: .whitespaces)
            }
            if !landmark.trimmingCharacters(in: .whitespaces).isEmpty {
                vendor.landmark = landmark.trimmingCharacters(in: .whitespaces)
            }
            if !locality.trimmingCharacters(in: .whitespaces).isEmpty {
                vendor.locality = locality.trimmingCharacters(in: .whitespaces)
            }
            if !operatingHours.trimmingCharacters(in: .whitespaces).isEmpty {
                vendor.operatingHours = operatingHours.trimmingCharacters(in: .whitespaces)
            }
            vendor.priceRange = priceRange

            let inserted: [Vendor] = try await supabase
                .from("vendors")
                .insert(vendor)
                .select()
                .execute()
                .value

            if let newVendor = inserted.first {
                // Upload photos to storage and insert vendor_photos rows
                for (index, image) in selectedImages.enumerated() {
                    await uploadPhoto(image: image, vendorId: newVendor.id, userId: userId, index: index)
                }
            }

            isComplete = true
        } catch {
            submissionError = "Could not submit vendor. Please try again."
        }
        isSubmitting = false
    }

    private func uploadPhoto(image: UIImage, vendorId: UUID, userId: UUID, index: Int) async {
        guard let data = image.jpegData(compressionQuality: 0.8) else { return }
        let path = "\(userId)/\(vendorId)/photo_\(index)_\(Date().timeIntervalSince1970).jpg"
        do {
            _ = try await supabase.storage
                .from("vendor-photos")
                .upload(path, data: data, options: FileOptions(contentType: "image/jpeg"))

            let photoRow: [String: String] = [
                "vendor_id": vendorId.uuidString,
                "storage_path": path,
                "uploaded_by": userId.uuidString
            ]
            try await supabase.from("vendor_photos").insert(photoRow).execute()
        } catch { }
    }

    private func haversineDistance(lat1: Double, lon1: Double, lat2: Double, lon2: Double) -> Double {
        let R = 6371000.0
        let dLat = (lat2 - lat1) * .pi / 180
        let dLon = (lon2 - lon1) * .pi / 180
        let a = sin(dLat/2) * sin(dLat/2) +
                cos(lat1 * .pi / 180) * cos(lat2 * .pi / 180) *
                sin(dLon/2) * sin(dLon/2)
        return R * 2 * atan2(sqrt(a), sqrt(1-a))
    }
}

struct NewVendorPayload: Encodable {
    var name: String?
    var vendorType: String
    var cuisine: String
    var latitude: Double
    var longitude: Double
    var locality: String?
    var landmark: String?
    var operatingHours: String?
    var priceRange: String?
    var isVerified: Bool
    var confirmationCount: Int
    var createdBy: String

    enum CodingKeys: String, CodingKey {
        case name
        case vendorType        = "vendor_type"
        case cuisine
        case latitude
        case longitude
        case locality
        case landmark
        case operatingHours    = "operating_hours"
        case priceRange        = "price_range"
        case isVerified        = "is_verified"
        case confirmationCount = "confirmation_count"
        case createdBy         = "created_by"
    }
}
