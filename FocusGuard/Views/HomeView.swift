import SwiftUI

/// Authorized landing screen. App/web selection + Block now arrive in Phase 03.
struct HomeView: View {
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: "checkmark.shield.fill")
                .font(.system(size: 56))
                .foregroundStyle(.green)
            Text("Screen Time access granted")
                .font(.headline)
        }
        .padding(24)
    }
}
