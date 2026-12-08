import SwiftUI

/// Displays the emotional-dynamic analysis at the top of the results screen.
struct AnalysisSummaryCard: View {
    let summary: String

    var body: some View {
        VStack(alignment: .leading, spacing: AppDesign.Spacing.sm) {
            Text("What's happening")
                .appFont(AppDesign.Typography.cardTitle)
                .foregroundStyle(AppDesign.Color.accent)
                .accessibilityAddTraits(.isHeader)

            Text(summary)
                .appFont(AppDesign.Typography.body)
                .foregroundStyle(AppDesign.Color.textPrimary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.vertical, 14)
        .padding(.horizontal, AppDesign.Spacing.md)
        .background(AppDesign.Color.surface)
        .clipShape(.rect(cornerRadius: AppDesign.Radius.card))
        .overlay {
            RoundedRectangle(cornerRadius: AppDesign.Radius.card)
                .strokeBorder(AppDesign.Color.accent, lineWidth: 1)
        }
    }
}

#Preview {
    AnalysisSummaryCard(
        summary: "Your partner seems frustrated and unheard. Your last message came across as dismissive, even if that wasn't your intention. There's an underlying fear of disconnection on both sides."
    )
    .padding()
    .background(AppDesign.Color.background)
}
