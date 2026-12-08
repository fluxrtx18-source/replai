import SwiftUI

struct FeatureRowView: View {
    let text: LocalizedStringKey
    var showsDivider = true

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 12) {
            // Copper rule sits at x-height middle of the first line.
            Rectangle()
                .fill(AppDesign.Color.accent)
                .frame(width: 12, height: 2)
                .alignmentGuide(.firstTextBaseline) { $0[.bottom] + 4 }
                .accessibilityHidden(true)

            Text(text)
                .appFont(AppDesign.Typography.body)
                .foregroundStyle(AppDesign.Color.textPrimary)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.vertical, 11)
        .overlay(alignment: .bottom) {
            if showsDivider {
                Rectangle().fill(AppDesign.Color.border).frame(height: 1)
            }
        }
        .accessibilityElement(children: .combine)
    }
}
