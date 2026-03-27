import Foundation
import CoreLocation

struct Vendor: Codable, Identifiable, Hashable {
    let id: UUID
    var name: String?
    var alternateNames: [String]?
    var vendorType: String
    var cuisine: String?
    var specialtyDishes: [String]?
    var latitude: Double
    var longitude: Double
    var locality: String?
    var landmark: String?
    var operatingHours: String?
    var priceRange: String?
    var isVerified: Bool
    var confirmationCount: Int
    let createdAt: Date
    let createdBy: UUID?

    enum CodingKeys: String, CodingKey {
        case id
        case name
        case alternateNames    = "alternate_names"
        case vendorType        = "vendor_type"
        case cuisine
        case specialtyDishes   = "specialty_dishes"
        case latitude
        case longitude
        case locality
        case landmark
        case operatingHours    = "operating_hours"
        case priceRange        = "price_range"
        case isVerified        = "is_verified"
        case confirmationCount = "confirmation_count"
        case createdAt         = "created_at"
        case createdBy         = "created_by"
    }

    var displayName: String {
        name ?? "Street Vendor"
    }

    var coordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }

    var vendorTypeDisplay: String {
        vendorType.replacingOccurrences(of: "_", with: " ").capitalized
    }
}

// MARK: - Vendor Types & Cuisines
enum VendorType: String, CaseIterable {
    case cart          = "cart"
    case stall         = "stall"
    case truck         = "truck"
    case popup         = "popup"
    case semiPermanent = "semi_permanent"

    var displayName: String {
        switch self {
        case .cart:          return "Cart"
        case .stall:         return "Stall"
        case .truck:         return "Truck"
        case .popup:         return "Pop-up"
        case .semiPermanent: return "Semi-Permanent"
        }
    }

    var icon: String {
        switch self {
        case .cart:          return "cart.fill"
        case .stall:         return "storefront.fill"
        case .truck:         return "truck.box.fill"
        case .popup:         return "tent.fill"
        case .semiPermanent: return "building.2.fill"
        }
    }
}

enum CuisineType: String, CaseIterable {
    case vada      = "Vada Pav"
    case pav       = "Pav Bhaji"
    case bhel      = "Bhel Puri"
    case sev       = "Sev Puri"
    case dahi      = "Dahi Puri"
    case pani      = "Pani Puri"
    case samosa    = "Samosa"
    case misal     = "Misal Pav"
    case sandwich  = "Sandwich"
    case juice     = "Juice / Drinks"
    case chaat     = "Chaat"
    case rolls     = "Kathi Rolls"
    case dosa      = "Dosa"
    case idli      = "Idli / Vada"
    case chinese   = "Chinese"
    case kebab     = "Kebab / Rolls"
    case frankie   = "Frankie"
    case grilled   = "Grilled / BBQ"
    case ice       = "Ice Cream / Kulfi"
    case other     = "Other"
}

enum PriceRange: String, CaseIterable {
    case cheap    = "₹"
    case moderate = "₹₹"
    case mid      = "₹₹₹"

    var description: String {
        switch self {
        case .cheap:    return "Under ₹50"
        case .moderate: return "₹50–₹150"
        case .mid:      return "₹150+"
        }
    }
}
