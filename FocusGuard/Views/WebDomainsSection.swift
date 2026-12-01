import SwiftUI

struct WebDomainsSection: View {
    let domains: [String]
    @Binding var draft: String
    let errorMessage: String?
    let canAdd: Bool
    let isDefaultList: Bool
    let onAdd: () -> Void
    let onDelete: (IndexSet) -> Void
    let onReset: () -> Void

    var body: some View {
        Section {
            if domains.isEmpty {
                Label("No websites will be blocked.", systemImage: "exclamationmark.circle")
                    .foregroundStyle(.secondary)
            }
            ForEach(domains, id: \.self) { domain in
                Label(domain, systemImage: "globe")
            }
            .onDelete(perform: onDelete)
            HStack {
                TextField("Add website, e.g. tiktok.com", text: $draft)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .keyboardType(.URL)
                    .submitLabel(.done)
                    .onSubmit(onAdd)
                Button("Add", action: onAdd)
                    .disabled(!canAdd)
            }
            if let errorMessage {
                Text(errorMessage)
                    .font(.footnote)
                    .foregroundStyle(.red)
            }
            if !isDefaultList {
                Button("Restore Defaults", action: onReset)
            }
        } header: {
            Text("Websites to block")
        } footer: {
            Text("Blocked in Safari and other browsers. Swipe left to remove.")
        }
    }
}
