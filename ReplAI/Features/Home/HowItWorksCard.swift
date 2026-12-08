import SwiftUI

struct HowItWorksCard: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("How it works")
                .appFont(AppDesign.Typography.sectionTitle)
                .foregroundStyle(AppDesign.Color.textPrimary)
                .padding(.bottom, AppDesign.Spacing.sm)
                .accessibilityAddTraits(.isHeader)

            StepRowView(number: 1, icon: "arrow.up.forward.app", text: "Share a screenshot from Messages or Photos")
            StepRowView(number: 2, icon: "eye.fill",             text: "ReplAI reads the conversation on-device — privately")
            StepRowView(number: 3, icon: "text.bubble.fill",     text: "Get six replies in different tones. Tap one to copy.")
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
