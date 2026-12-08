import SwiftUI

struct HomeHeaderView: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            VStack(alignment: .leading, spacing: 6) {
                Text("ReplAI")
                    .appFont(AppDesign.Typography.display)
                    .foregroundStyle(AppDesign.Color.textPrimary)

                Rectangle()
                    .fill(AppDesign.Color.accent)
                    .frame(width: 40, height: 2)
                    .accessibilityHidden(true)

                Text("Know what to say.")
                    .appFont(AppDesign.Typography.tagline)
                    .foregroundStyle(AppDesign.Color.textPrimary)
            }

            Text("Share a screenshot of your conversation and get six reply options — crafted for the moment.")
                .appFont(AppDesign.Typography.subheadline)
                .foregroundStyle(AppDesign.Color.textSecondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
