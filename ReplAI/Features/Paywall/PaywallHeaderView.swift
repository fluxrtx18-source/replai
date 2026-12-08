import SwiftUI

struct PaywallHeaderView: View {
    var body: some View {
        VStack(alignment: .leading, spacing: AppDesign.Spacing.sm) {
            Text("Unlock ReplAI")
                .appFont(AppDesign.Typography.paywallTitle)
                .foregroundStyle(AppDesign.Color.textPrimary)
                .accessibilityAddTraits(.isHeader)

            Rectangle()
                .fill(AppDesign.Color.accent)
                .frame(width: 56, height: 2)
                .accessibilityHidden(true)

            Text("All \(ReplyTone.allCases.count) tones. Full emotional insight.")
                .appFont(AppDesign.Typography.body)
                .foregroundStyle(AppDesign.Color.textSecondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
