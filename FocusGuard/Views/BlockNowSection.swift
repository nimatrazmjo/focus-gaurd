import SwiftUI

struct BlockNowSection: View {
    let isBlocking: Bool
    /// Formatted lock end while the lock runs ("Dec 2, 2026 at 9:00 PM"); nil when not locked.
    let lockedUntilText: String?
    let errorMessage: String?
    /// Lock end text for `days` days starting at the given moment.
    let endText: (Int, Date) -> String
    let onStart: (Int) -> Void
    let onStop: () -> Void

    @State private var isPickingDuration = false

    // Says what FocusGuard enforces, never what iOS can't prevent (Settings › Screen Time) (#19).
    static let lockedFooter = "FocusGuard won't let you turn this off until the lock ends. It turns off by itself then."
    static let unlockedFooter = "Selected apps and websites are blocked until you turn this off."
    static let offFooter = "Turn on to block the selected apps and websites for 1 day up to 1 year. FocusGuard won't let you turn it off early."

    var body: some View {
        Section {
            Toggle(isOn: Binding(get: { isBlocking }, set: { $0 ? (isPickingDuration = true) : onStop() })) {
                Label(isBlocking ? "Blocking now" : "Block now",
                      systemImage: isBlocking ? "lock.shield.fill" : "lock.shield")
            }
            .tint(.red)
            .disabled(lockedUntilText != nil)
            if let lockedUntilText {
                Label("Locked until \(lockedUntilText)", systemImage: "lock.fill")
                    .foregroundStyle(.red)
            }
            if let errorMessage {
                Text(errorMessage)
                    .font(.footnote)
                    .foregroundStyle(.red)
            }
        } footer: {
            Text(lockedUntilText != nil ? Self.lockedFooter : isBlocking ? Self.unlockedFooter : Self.offFooter)
        }
        .sheet(isPresented: $isPickingDuration) {
            LockDurationSheet(endText: endText, onStart: { days in
                isPickingDuration = false
                onStart(days)
            }, onCancel: { isPickingDuration = false })
        }
    }
}

/// Picks how many days Block now stays locked (1–365) and confirms the end date.
struct LockDurationSheet: View {
    /// Lock end text for `days` days starting at the given moment.
    let endText: (Int, Date) -> String
    let onStart: (Int) -> Void
    let onCancel: () -> Void

    @State private var days = 1

    /// Honest about the one exit iOS always allows (#19): FocusGuard can't stop the user
    /// revoking its Screen Time access in Settings.
    static let commitmentFooter = "Until then FocusGuard won't let you turn blocking off, remove apps or websites, or delete FocusGuard. It ends by itself. Turning off FocusGuard's Screen Time access in Settings removes the blocks."

    static let presets: [(String, Int)] = [("1 day", 1), ("3 days", 3), ("1 week", 7), ("2 weeks", 14),
                                           ("1 month", 30), ("3 months", 90), ("6 months", 182), ("1 year", 365)]

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Stepper(value: $days, in: BlockLock.dayRange) {
                        Text(days == 1 ? "1 day" : "\(days) days").font(.headline)
                    }
                    Picker("Quick pick", selection: $days) {
                        ForEach(Self.presets, id: \.1) { Text($0.0).tag($0.1) }
                        if !Self.presets.contains(where: { $0.1 == days }) {
                            Text("\(days) days").tag(days)
                        }
                    }
                } header: {
                    Text("Block for")
                }
                Section {
                    // Re-renders each minute so the preview matches the end saved on tap (#20).
                    TimelineView(.everyMinute) { context in
                        Label("Locked until \(endText(days, context.date))", systemImage: "lock.fill")
                    }
                    Button("Start Blocking", role: .destructive) { onStart(days) }
                } footer: {
                    Text(Self.commitmentFooter)
                }
            }
            .navigationTitle("Lock blocking")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel", action: onCancel) }
            }
        }
    }
}
