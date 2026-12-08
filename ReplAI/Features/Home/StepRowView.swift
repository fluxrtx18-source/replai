import SwiftUI

struct StepRowView: View {
    let number: Int
    /// Kept for source compatibility; 4C step rows show no icon.
    let icon: String
    let text: LocalizedStringKey

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 14) {
            Text(number.formatted(.number.precision(.integerLength(2))))
                .appFont(AppDesign.Typography.stepNumber)
                .foregroundStyle(AppDesign.Color.accent)
                .accessibilityLabel("\(number)")

            Text(text)
                .appFont(AppDesign.Typography.callout)
                .foregroundStyle(AppDesign.Color.textPrimary)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.vertical, 12)
        .overlay(alignment: .top) {
            Rectangle()
                .fill(AppDesign.Color.border)
                .frame(height: 1)
        }
        .accessibilityElement(children: .combine)
    }
}
