import SwiftUI

struct BlockNowSection: View {
    let isBlocking: Bool
    let errorMessage: String?
    let onToggle: (Bool) -> Void

    var body: some View {
        Section {
            Toggle(isOn: Binding(get: { isBlocking }, set: onToggle)) {
                Label(isBlocking ? "Blocking now" : "Block now",
                      systemImage: isBlocking ? "lock.shield.fill" : "lock.shield")
            }
            .tint(.red)
            if let errorMessage {
                Text(errorMessage)
                    .font(.footnote)
                    .foregroundStyle(.red)
            }
        } footer: {
            Text(isBlocking
                 ? "Selected apps and websites are blocked until you turn this off."
                 : "Turn on to block the selected apps and websites immediately.")
        }
    }
}
