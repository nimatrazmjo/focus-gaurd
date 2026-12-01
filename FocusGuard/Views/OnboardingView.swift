import SwiftUI

struct OnboardingView: View {
    let isRevoked: Bool
    let isRequesting: Bool
    let errorMessage: String?
    let onContinue: () -> Void

    var body: some View {
        VStack(spacing: 24) {
            Spacer()
            Image(systemName: "shield.lefthalf.filled")
                .font(.system(size: 64))
                .foregroundStyle(.tint)
            Text("FocusGuard")
                .font(.largeTitle.bold())
            VStack(alignment: .leading, spacing: 12) {
                Label("Block Facebook and Instagram apps", systemImage: "app.badge.checkmark")
                Label("Block facebook.com and instagram.com in browsers", systemImage: "globe")
                Label("Block now, or on a daily schedule", systemImage: "clock")
                Label("Everything stays on this iPhone", systemImage: "lock")
            }
            .font(.body)
            Text("FocusGuard uses Apple's Screen Time to block apps and websites. iOS will ask you to allow access.")
                .font(.footnote)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
            if isRevoked {
                StatusBanner(text: "Screen Time access was turned off, so blocking stopped. Allow it again to continue.")
            }
            if let errorMessage {
                StatusBanner(text: errorMessage)
            }
            Spacer()
            Button(action: onContinue) {
                Group {
                    if isRequesting { ProgressView() } else { Text("Allow Screen Time Access") }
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
