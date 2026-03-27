import Foundation

struct SavedVendor: Codable, Identifiable {
    let id: UUID
    let userId: UUID
    let vendorId: UUID
    var status: SaveStatus
    let savedAt: Date
    var vendor: Vendor?

    enum CodingKeys: String, CodingKey {
        case id
        case userId   = "user_id"
        case vendorId = "vendor_id"
        case status
        case savedAt  = "saved_at"
        case vendor
    }
}

enum SaveStatus: String, Codable {
    case wantToTry = "want_to_try"
    case tried     = "tried"
}
