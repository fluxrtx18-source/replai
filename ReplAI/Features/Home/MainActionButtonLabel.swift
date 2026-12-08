import SwiftUI

/// The visual label for MainActionButton, extracted to satisfy Sendable closure requirements.
struct MainActionButtonLabel: View {
    let isLoading: Bool

    var body: some View {
        HStack(spacing: 10) {
            if isLoading {
                ProgressView()
                    .tint(AppDesign.Color.onAccent)
            } else {
                Image(systemName: "photo.on.rectangle.angled")
                Text("Choose Screenshot")
                    .appFont(AppDesign.Typography.headline)
            }
        }
        .foregroundStyle(AppDesign.Color.onAccent)
        .frame(maxWidth: .infinity)
        .frame(minHeight: 56)
        .background(AppDesign.Color.accent, in: .rect(cornerRadius: AppDesign.Radius.card))
    }
}
