import SwiftUI

struct LoadingView: View {
    let message: LocalizedStringKey

    private let stages: [LocalizedStringKey] = ["Reading your conversation...", "Finding the right words..."]

    var body: some View {
        VStack(spacing: AppDesign.Spacing.lg) {
            ProgressView()
                .controlSize(.large)
                .scaleEffect(1.2)
                .tint(AppDesign.Color.accent)
                .frame(minWidth: 44, minHeight: 44)

            VStack(spacing: AppDesign.Spacing.sm) {
                ForEach(0..<stages.count, id: \.self) { index in
                    let isCurrent = stages[index] == message
                    Text(stages[index])
                        .appFont(isCurrent ? AppDesign.Typography.headline : AppDesign.Typography.body)
                        .foregroundStyle(isCurrent ? AppDesign.Color.textPrimary : AppDesign.Color.textSecondary)
                        .multilineTextAlignment(.center)
                        // VoiceOver reads only the current stage, as before.
                        .accessibilityHidden(!isCurrent)
                }
            }
        }
        .padding(.horizontal, AppDesign.Spacing.xl)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
