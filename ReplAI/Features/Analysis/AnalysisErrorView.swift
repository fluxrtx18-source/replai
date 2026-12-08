import SwiftUI

struct AnalysisErrorView: View {
    let message: String
    let onRetry: () -> Void

    var body: some View {
        // Scrolls only when the content is taller than the screen (large Dynamic Type),
        // otherwise stays centred.
        GeometryReader { proxy in
            ScrollView {
                content
                    .frame(maxWidth: .infinity, minHeight: proxy.size.height)
            }
            .scrollBounceBehavior(.basedOnSize)
        }
        .onAppear { AccessibilityNotification.Announcement(message).post() }
    }

    private var content: some View {
        VStack(spacing: AppDesign.Spacing.md) {
            Image(systemName: "exclamationmark.triangle")
                .font(.system(size: 44))
                .foregroundStyle(AppDesign.Color.textSecondary)
                .accessibilityHidden(true)

            Text("Couldn't Read Screenshot")
                .appFont(AppDesign.Typography.errorTitle)
                .foregroundStyle(AppDesign.Color.textPrimary)
                .multilineTextAlignment(.center)
                .accessibilityAddTraits(.isHeader)

            Text(message)
                .appFont(AppDesign.Typography.body)
                .foregroundStyle(AppDesign.Color.textSecondary)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)

            Button(action: onRetry) {
                Text("Try Again")
                    .appFont(AppDesign.Typography.headline)
                    .foregroundStyle(AppDesign.Color.accent)
                    .padding(.horizontal, 20)
                    .frame(minHeight: 44)
                    .background(AppDesign.Color.surfaceOverlay, in: .rect(cornerRadius: AppDesign.Radius.control))
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, AppDesign.Spacing.xl)
        .padding(.vertical, AppDesign.Spacing.lg)
    }
}
