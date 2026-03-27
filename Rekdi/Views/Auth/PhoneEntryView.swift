import SwiftUI
import Supabase

struct PhoneEntryView: View {
    let onPhoneSent: (String) -> Void

    @State private var phone = ""
    @State private var isLoading = false
    @State private var errorMessage: String?

    private let supabase = SupabaseManager.shared.client

    var formattedPhone: String {
        var digits = phone.filter(\.isNumber)
        if !digits.hasPrefix("91") && digits.count == 10 {
            digits = "91" + digits
        }
        return "+" + digits
    }

    var isValid: Bool {
        phone.filter(\.isNumber).count >= 10
    }

    var body: some View {
        ZStack {
            RekdiColors.background.ignoresSafeArea()

            VStack(spacing: 0) {
                Spacer()

                VStack(alignment: .leading, spacing: RekdiSpacing.xxl) {
                    VStack(alignment: .leading, spacing: RekdiSpacing.sm) {
                        Text("rekdi")
                            .font(.system(size: 36, weight: .bold, design: .rounded))
                            .foregroundStyle(RekdiColors.accent)
                        Text("Enter your phone number to get started")
                            .font(RekdiFonts.body)
                            .foregroundStyle(RekdiColors.textSecondary)
                    }

                    VStack(alignment: .leading, spacing: RekdiSpacing.sm) {
                        Text("Mobile Number")
                            .font(RekdiFonts.captionMed)
                            .foregroundStyle(RekdiColors.textSecondary)

                        HStack(spacing: RekdiSpacing.md) {
                            Text("+91")
                                .font(RekdiFonts.bodyMedium)
                                .foregroundStyle(RekdiColors.textSecondary)
                                .padding(.leading, RekdiSpacing.lg)
                            Rectangle()
                                .frame(width: 1, height: 20)
                                .foregroundStyle(RekdiColors.separator)
                            TextField("98765 43210", text: $phone)
                                .keyboardType(.phonePad)
                                .font(RekdiFonts.body)
                        }
                        .padding(.vertical, 14)
                        .padding(.trailing, RekdiSpacing.lg)
                        .background(RekdiColors.surface)
                        .clipShape(RoundedRectangle(cornerRadius: RekdiRadius.md))
                        .overlay(
                            RoundedRectangle(cornerRadius: RekdiRadius.md)
                                .stroke(RekdiColors.separator, lineWidth: 1)
                        )

                        if let error = errorMessage {
                            Text(error)
                                .font(RekdiFonts.caption)
                                .foregroundStyle(RekdiColors.destructive)
                        }
                    }

                    RekdiButton("Send OTP", isLoading: isLoading) {
                        Task { await sendOTP() }
                    }
                    .disabled(!isValid)
                    .opacity(isValid ? 1 : 0.5)
                }
                .padding(.horizontal, RekdiSpacing.xl)

                Spacer()

                Text("By continuing, you agree to Rekdi's terms.")
                    .font(RekdiFonts.caption)
                    .foregroundStyle(RekdiColors.textTertiary)
                    .padding(.bottom, RekdiSpacing.xxl)
            }
        }
        .navigationBarHidden(true)
    }

    private func sendOTP() async {
        isLoading = true
        errorMessage = nil
        do {
            try await supabase.auth.signInWithOTP(phone: formattedPhone)
            onPhoneSent(formattedPhone)
        } catch {
            errorMessage = "Could not send OTP. Please check the number and try again."
        }
        isLoading = false
    }
}
