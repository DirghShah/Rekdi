import SwiftUI

struct AuthCoordinatorView: View {
    @State private var phone = ""
    @State private var stage: AuthStage = .phoneEntry

    enum AuthStage {
        case phoneEntry
        case otpVerification(phone: String)
    }

    var body: some View {
        NavigationStack {
            switch stage {
            case .phoneEntry:
                PhoneEntryView { enteredPhone in
                    stage = .otpVerification(phone: enteredPhone)
                }
            case .otpVerification(let phone):
                OTPVerificationView(phone: phone) {
                    stage = .phoneEntry
                }
            }
        }
        .tint(RekdiColors.accent)
    }
}
