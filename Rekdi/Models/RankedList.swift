import Foundation

struct RankedList: Codable, Identifiable {
    let id: UUID
    let userId: UUID
    var title: String
    let createdAt: Date

    enum CodingKeys: String, CodingKey {
        case id
        case userId    = "user_id"
        case title
        case createdAt = "created_at"
    }
}

struct RankedListItem: Codable, Identifiable {
    let id: UUID
    let listId: UUID
    let vendorId: UUID
    var rankPosition: Int
    let addedAt: Date
    var vendor: Vendor?

    enum CodingKeys: String, CodingKey {
        case id
        case listId       = "list_id"
        case vendorId     = "vendor_id"
        case rankPosition = "rank_position"
        case addedAt      = "added_at"
        case vendor
    }
}
