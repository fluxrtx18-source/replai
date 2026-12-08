import SwiftUI

struct HomeActionSection: View {
    let onImage: (UIImage) -> Void

    var body: some View {
        VStack(spacing: 10) {
            MainActionButton(onImage: onImage)

            HStack(spacing: 6) {
                Image(systemName: "lock.shield.fill")
                    .accessibilityHidden(true)
                Text("Your data never leaves your device")
            }
            .appFont(AppDesign.Typography.footnote)
            .foregroundStyle(AppDesign.Color.textSecondary)
            .multilineTextAlignment(.center)
            .accessibilityElement(children: .combine)
        }
        .padding(.top, 22)
        .padding([.horizontal, .bottom], AppDesign.Spacing.md)
        .frame(maxWidth: .infinity)
        .background(AppDesign.Color.surface, in: .rect(cornerRadius: AppDesign.Radius.card))
    }
}
