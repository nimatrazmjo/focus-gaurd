import SwiftUI

struct AccessDeniedView: View {
    let isRevoked: Bool
    let isRequesting: Bool
    let errorMessage: String?
    let onRetry: () -> Void

    var body: some View {
        VStack(spacing: 20) {
            Spacer()
            Image(systemName: "hand.raised.slash")
                .font(.system(size: 56))
                .foregroundStyle(.orange)
            Text(isRevoked ? "Access Turned Off" : "Access Needed")
                .font(.title.bold())
            Text(isRevoked
                 ? "Screen Time access for FocusGuard was turned off, so nothing is blocked right now."
                 : "FocusGuard can't block apps or websites without Screen Time access.")
                .multilineTextAlignment(.center)
            Text("To fix it: tap Try Again and choose Continue, or go to Settings › Screen Time and allow FocusGuard.")
                .font(.footnote)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
            if let errorMessage {
                StatusBanner(text: errorMessage)
            }
            Spacer()
            Button(action: onRetry) {
                Group {
                    if isRequesting { ProgressView() } else { Text("Try Again") }
                }
                .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
            .disabled(isRequesting)
        }
        .padding(24)
    }
}
