import Foundation
import Supabase

@MainActor
final class AppState: ObservableObject {
    @Published var isAuthenticated = false
    @Published var isLoading = true
    @Published var needsDisplayName = false
    @Published var currentUser: UserProfile?

    private let supabase = SupabaseManager.shared.client

    init() {
        Task { await checkInitialAuthState() }
        listenToAuthChanges()
    }

    func checkInitialAuthState() async {
        defer { isLoading = false }
        do {
            let session = try await supabase.auth.session
            isAuthenticated = true
            await loadUserProfile(userId: session.user.id)
        } catch {
            isAuthenticated = false
        }
    }

    func loadUserProfile(userId: UUID) async {
        do {
            let profiles: [UserProfile] = try await supabase
                .from("users")
                .select()
                .eq("id", value: userId.uuidString)
                .limit(1)
                .execute()
                .value
            if let profile = profiles.first {
                currentUser = profile
                needsDisplayName = false
            } else {
                needsDisplayName = true
            }
        } catch {
            needsDisplayName = true
        }
    }

    func signOut() async {
        try? await supabase.auth.signOut()
        isAuthenticated = false
        currentUser = nil
        needsDisplayName = false
    }

    private func listenToAuthChanges() {
        Task {
            for await (event, session) in await supabase.auth.authStateChanges {
                switch event {
                case .signedIn:
                    if let session {
                        isAuthenticated = true
                        await loadUserProfile(userId: session.user.id)
                    }
                case .signedOut:
                    isAuthenticated = false
                    currentUser = nil
                    needsDisplayName = false
                default:
                    break
                }
            }
        }
    }
}
