import Foundation
import Supabase

final class SupabaseManager {
    static let shared = SupabaseManager()

    let client: SupabaseClient

    private init() {
        client = SupabaseClient(
            supabaseURL: URL(string: "https://murhzcotftkuakupneie.supabase.co")!,
            supabaseKey: "sb_publishable_dS1OAEkLP_eBYHnu0CtetQ_jGlrM07R"
        )
    }
}
