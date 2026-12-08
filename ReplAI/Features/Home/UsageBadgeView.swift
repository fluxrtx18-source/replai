import SwiftUI

/// Informs free users that Calm tone is always available and prompts an upgrade.
struct UsageBadgeView: View {
    var body: some View {
        HStack(spacing: AppDesign.Spacing.sm) {
            Image(systemName: "sparkle")
                .foregroundStyle(AppDesign.Color.accent)
                .accessibilityHidden(true)

            // Derived from PaywallGate / ReplyTone so copy stays correct if
            // the free tone or total tone count ever changes.
            Text("\(PaywallGate.freeTone.displayName) tone always free · Upgrade for all \(ReplyTone.allCases.count) + insights")
                .appFont(AppDesign.Typography.monoFootnote)
                .foregroundStyle(AppDesign.Color.textSecondary)
        }
        .padding(.vertical, 10)
        .padding(.horizontal, 12)
        .background(AppDesign.Color.surface, in: .rect(cornerRadius: AppDesign.Radius.control))
        .overlay {
            RoundedRectangle(cornerRadius: AppDesign.Radius.control)
                .strokeBorder(AppDesign.Color.border, lineWidth: 1)
        }
    }
}

#Preview {
    UsageBadgeView()
        .padding()
        .background(AppDesign.Color.background)
}
