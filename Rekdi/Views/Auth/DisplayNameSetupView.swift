import SwiftUI
import Supabase

struct DisplayNameSetupView: View {
    @EnvironmentObject var appState: AppState
    @State private var displayName = ""
    @State private var isLoading = false
    @State private var errorMessage: String?

    private let supabase = SupabaseManager.shared.client

    var isValid: Bool { displayName.trimmingCharacters(in: .whitespaces).count >= 2 }

    var body: some View {
        ZStack {
            RekdiColors.background.ignoresSafeArea()

            VStack(spacing: 0) {
                Spacer()

                VStack(alignment: .leading, spacing: RekdiSpacing.xxl) {
                    VStack(alignment: .leading, spacing: RekdiSpacing.sm) {
                        Text("What should we call you?")
                            .font(RekdiFonts.largeTitle)
                            .foregroundStyle(RekdiColors.textPrimary)
                        Text("Pick a display name for your Rekdi profile.")
                            .font(RekdiFonts.body)
                            .foregroundStyle(RekdiColors.textSecondary)
                    }

                    VStack(alignment: .leading, spacing: RekdiSpacing.sm) {
                        Text("Display Name")
                            .font(RekdiFonts.captionMed)
                            .foregroundStyle(RekdiColors.textSecondary)

                        RekdiTextField(placeholder: "e.g. Priya S.", text: $displayName)

                        if let error = errorMessage {
                            Text(error)
                                .font(RekdiFonts.caption)
                                .foregroundStyle(RekdiColors.destructive)
                        }
                    }

                    RekdiButton("Continue", isLoading: isLoading) {
                        Task { await saveDisplayName() }
                    }
                    .disabled(!isValid)
                    .opacity(isValid ? 1 : 0.5)
                }
                .padding(.horizontal, RekdiSpacing.xl)

                Spacer()
            }
        }
    }

    private func saveDisplayName() async {
        isLoading = true
        errorMessage = nil
        do {
            let user = try await supabase.auth.user()
            let profile = UserProfile(
                id: user.id,
                displayName: displayName.trimmingCharacters(in: .whitespaces),
                phone: user.phone,
                createdAt: Date()
            )
            try await supabase
                .from("users")
                .upsert(profile)
                .execute()
            await appState.loadUserProfile(userId: user.id)
        } catch {
            errorMessage = "Could not save name. Please try again."
        }
        isLoading = false
    }
}
