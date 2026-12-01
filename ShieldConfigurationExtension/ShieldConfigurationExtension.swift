import ManagedSettings
import ManagedSettingsUI
import UIKit

/// FocusGuard's block screen. Primary button = "Close" (handled by ShieldActionExtension);
/// no secondary/unlock button by design.
final class ShieldConfigurationExtension: ShieldConfigurationDataSource {
    override func configuration(shielding application: Application) -> ShieldConfiguration {
        make(.app(name: application.localizedDisplayName))
    }

    override func configuration(shielding application: Application, in category: ActivityCategory) -> ShieldConfiguration {
        make(.app(name: application.localizedDisplayName))
    }

    override func configuration(shielding webDomain: WebDomain) -> ShieldConfiguration {
        make(.website(domain: webDomain.domain))
    }

    override func configuration(shielding webDomain: WebDomain, in category: ActivityCategory) -> ShieldConfiguration {
        make(.website(domain: webDomain.domain))
    }

    private func make(_ target: ShieldContent.Target) -> ShieldConfiguration {
        let content = ShieldContent.make(for: target)
        return ShieldConfiguration(
            backgroundBlurStyle: .systemUltraThinMaterialDark,
            backgroundColor: UIColor(red: 0.07, green: 0.09, blue: 0.16, alpha: 1),
            icon: UIImage(systemName: content.iconSystemName)?
                .withTintColor(.systemRed, renderingMode: .alwaysOriginal),
            title: .init(text: content.title, color: .white),
            subtitle: .init(text: content.subtitle, color: UIColor.white.withAlphaComponent(0.75)),
            primaryButtonLabel: .init(text: content.primaryButton, color: .white),
            primaryButtonBackgroundColor: .systemRed
        )
    }
}
