import Foundation

struct UserProfile: Codable, Identifiable {
    let id: UUID
    var displayName: String
    var phone: String?
    let createdAt: Date

    enum CodingKeys: String, CodingKey {
        case id
        case displayName = "display_name"
        case phone
        case createdAt   = "created_at"
    }
}
