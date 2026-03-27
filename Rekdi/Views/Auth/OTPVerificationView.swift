import SwiftUI
import Supabase

struct OTPVerificationView: View {
    let phone: String
    let onBack: () -> Void

    @State private var otp = ""
    @State private var isLoading = false
    @State private var errorMessage: String?
    @State private var resendCountdown = 30
    @State private var canResend = false

    private let supabase = SupabaseManager.shared.client

    var isValid: Bool { otp.filter(\.isNumber).count == 6 }

    var body: some View {
        ZStack {
            RekdiColors.background.ignoresSafeArea()

            VStack(spacing: 0) {
                Spacer()

                VStack(alignment: .leading, spacing: RekdiSpacing.xxl) {
                    VStack(alignment: .leading, spacing: RekdiSpacing.sm) {
                        Text("Verify OTP")
                            .font(RekdiFonts.largeTitle)
                            .foregroundStyle(RekdiColors.textPrimary)
                        Text("Enter the 6-digit code sent to\n\(phone)")
                            .font(RekdiFonts.body)
                            .foregroundStyle(RekdiColors.textSecondary)
                    }

                    VStack(alignment: .leading, spacing: RekdiSpacing.sm) {
                        Text("OTP Code")
                            .font(RekdiFonts.captionMed)
                            .foregroundStyle(RekdiColors.textSecondary)

                        TextField("123456", text: $otp)
                            .keyboardType(.numberPad)
                            .font(.system(size: 28, weight: .semibold, design: .monospaced))
                            .tracking(8)
                            .padding(RekdiSpacing.lg)
                            .background(RekdiColors.surface)
                            .clipShape(RoundedRectangle(cornerRadius: RekdiRadius.md))
                            .overlay(
                                RoundedRectangle(cornerRadius: RekdiRadius.md)
                                    .stroke(RekdiColors.separator, lineWidth: 1)
                            )
                            .onChange(of: otp) { _, newValue in
                                otp = String(newValue.filter(\.isNumber).prefix(6))
                            }

                        if let error = errorMessage {
                            Text(error)
                                .font(RekdiFonts.caption)
                                .foregroundStyle(RekdiColors.destructive)
                        }
                    }

                    VStack(spacing: RekdiSpacing.md) {
                        RekdiButton("Verify", isLoading: isLoading) {
                            Task { await verifyOTP() }
                        }
                        .disabled(!isValid)
                        .opacity(isValid ? 1 : 0.5)

                        HStack {
                            if canResend {
                                Button("Resend OTP") {
                                    Task { await resendOTP() }
                                }
                                .font(RekdiFonts.calloutMed)
                                .foregroundStyle(RekdiColors.accent)
                            } else {
                                Text("Resend in \(resendCountdown)s")
                                    .font(RekdiFonts.callout)
                                    .foregroundStyle(RekdiColors.textTertiary)
                            }

                            Spacer()

                            Button("Change Number") { onBack() }
                                .font(RekdiFonts.calloutMed)
                                .foregroundStyle(RekdiColors.textSecondary)
                        }
                    }
                }
                .padding(.horizontal, RekdiSpacing.xl)

                Spacer()
            }
        }
        .navigationBarHidden(true)
        .onAppear { startCountdown() }
    }

    private func verifyOTP() async {
        isLoading = true
        errorMessage = nil
        do {
            try await supabase.auth.verifyOTP(
                phone: phone,
                token: otp,
                type: .sms
            )
            // AppState listener handles auth state change
        } catch {
            errorMessage = "Invalid OTP. Please check and try again."
        }
        isLoading = false
    }

    private func resendOTP() async {
        do {
            try await supabase.auth.signInWithOTP(phone: phone)
            canResend = false
            resendCountdown = 30
            startCountdown()
        } catch {
            errorMessage = "Could not resend OTP. Please try again."
        }
    }

    private func startCountdown() {
        Task {
            for i in stride(from: 30, through: 0, by: -1) {
                resendCountdown = i
                try? await Task.sleep(nanoseconds: 1_000_000_000)
            }
            canResend = true
        }
    }
}
