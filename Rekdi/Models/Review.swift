import Foundation

struct Review: Codable, Identifiable {
    let id: UUID
    let vendorId: UUID
    let userId: UUID
    var rating: Int
    var dishTried: String?
    var tags: [String]?
    var note: String?
    var photoPath: String?
    let createdAt: Date

    enum CodingKeys: String, CodingKey {
        case id
        case vendorId   = "vendor_id"
        case userId     = "user_id"
        case rating
        case dishTried  = "dish_tried"
        case tags
        case note
        case photoPath  = "photo_path"
        case createdAt  = "created_at"
    }
}

enum ReviewTag: String, CaseIterable, Identifiable {
    case worthIt    = "worth_it"
    case skipIt     = "skip_it"
    case iconic     = "iconic"
    case hiddenGem  = "hidden_gem"
    case overrated  = "overrated"
    case cheapEats  = "cheap_eats"
    case lateNight  = "late_night"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .worthIt:   return "Worth It"
        case .skipIt:    return "Skip It"
        case .iconic:    return "Iconic"
        case .hiddenGem: return "Hidden Gem"
        case .overrated: return "Overrated"
        case .cheapEats: return "Cheap Eats"
        case .lateNight: return "Late Night"
        }
    }

    var emoji: String {
        switch self {
        case .worthIt:   return "✅"
        case .skipIt:    return "❌"
        case .iconic:    return "🏆"
        case .hiddenGem: return "💎"
        case .overrated: return "😑"
        case .cheapEats: return "💰"
        case .lateNight: return "🌙"
        }
    }
}
