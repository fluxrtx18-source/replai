import SwiftUI

struct PaywallFooterView: View {
    let purchaseError: String?
    var purchaseNotice: String? = nil
    let isRestoring: Bool
    let onRestore: () -> Void

    private static let privacyURL = URL(string: "https://fluxrtx18-source.github.io/replai/privacy")!
    private static let termsURL   = URL(string: "https://fluxrtx18-source.github.io/replai/terms")!

    var body: some View {
        VStack(spacing: AppDesign.Spacing.sm) {
            if let error = purchaseError {
                Text(error)
                    .appFont(AppDesign.Typography.subheadline)
                    .foregroundStyle(AppDesign.Color.danger)
                    .multilineTextAlignment(.center)
            }

            if let notice = purchaseNotice {
                Text(notice)
                    .appFont(AppDesign.Typography.subheadline)
                    .foregroundStyle(AppDesign.Color.textPrimary)
                    .multilineTextAlignment(.center)
            }

            Button(action: onRestore) {
                if isRestoring {
                    HStack(spacing: AppDesign.Spacing.xs) {
                        ProgressView()
                            .controlSize(.small)
                            .tint(AppDesign.Color.textSecondary)
                        Text("Restoring...")
                    }
                } else {
                    Text("Restore Purchases")
                }
            }
            .appFont(AppDesign.Typography.subheadline)
            .foregroundStyle(AppDesign.Color.textSecondary)
            .frame(minHeight: 44)
            .contentShape(Rectangle())
            .disabled(isRestoring)

            Text("Subscription auto-renews. Cancel anytime in Settings.")
                .appFont(AppDesign.Typography.caption)
                .foregroundStyle(AppDesign.Color.textSecondary)
                .multilineTextAlignment(.center)

            ViewThatFits(in: .horizontal) {
                HStack(spacing: AppDesign.Spacing.md) { legalLinks(showsSeparator: true) }
                VStack(spacing: 0) { legalLinks(showsSeparator: false) }
            }
            .appFont(AppDesign.Typography.footnote)
            .foregroundStyle(AppDesign.Color.textSecondary)
            .tint(AppDesign.Color.textSecondary)
        }
        .padding(.bottom, AppDesign.Spacing.lg)
        .onChange(of: purchaseError) { _, new in
            if let new { AccessibilityNotification.Announcement(new).post() }
        }
        .onChange(of: purchaseNotice) { _, new in
            if let new { AccessibilityNotification.Announcement(new).post() }
        }
    }

    @ViewBuilder
    private func legalLinks(showsSeparator: Bool) -> some View {
        Link("Privacy Policy", destination: Self.privacyURL)
            .frame(minHeight: 44)
        if showsSeparator {
            Text("·")
                .accessibilityHidden(true)
        }
        Link("Terms of Service", destination: Self.termsURL)
            .frame(minHeight: 44)
    }
}
