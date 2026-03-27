import Foundation

struct VendorConfirmation: Codable, Identifiable {
    let id: UUID
    let vendorId: UUID
    let userId: UUID
    let confirmedAt: Date

    enum CodingKeys: String, CodingKey {
        case id
        case vendorId    = "vendor_id"
        case userId      = "user_id"
        case confirmedAt = "confirmed_at"
    }
}
