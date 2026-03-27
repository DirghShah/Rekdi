import Foundation

struct VendorPhoto: Codable, Identifiable {
    let id: UUID
    let vendorId: UUID
    let storagePath: String
    let uploadedBy: UUID
    let createdAt: Date

    enum CodingKeys: String, CodingKey {
        case id
        case vendorId    = "vendor_id"
        case storagePath = "storage_path"
        case uploadedBy  = "uploaded_by"
        case createdAt   = "created_at"
    }

    var publicURL: URL? {
        let base = "https://murhzcotftkuakupneie.supabase.co/storage/v1/object/public/vendor-photos/"
        return URL(string: base + storagePath)
    }
}
