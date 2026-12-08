import SwiftUI

struct PaywallFeaturesCard: View {
    var body: some View {
        VStack(spacing: 0) {
            // ReplyTone.allCases.count keeps the count in sync if tones are added later.
            FeatureRowView(text: "All \(ReplyTone.allCases.count) tone-matched reply styles")
            FeatureRowView(text: "Emotional insight for every conversation")
            FeatureRowView(text: "100% on-device — fully private")
            FeatureRowView(text: "Tap any reply to copy instantly", showsDivider: false)
        }
        .padding(.vertical, 4)
        .padding(.horizontal, AppDesign.Spacing.md)
        .background(AppDesign.Color.surface)
        .clipShape(.rect(cornerRadius: AppDesign.Radius.card))
        .overlay {
            RoundedRectangle(cornerRadius: AppDesign.Radius.card)
                .strokeBorder(AppDesign.Color.border, lineWidth: 1)
        }
    }
}
