import SwiftUI
import StoreKit

struct PlanRowView: View {
    let product: Product
    let isSelected: Bool
    let weeklyProduct: Product?
    let onSelect: () -> Void

    // MARK: - Computed helpers

    /// Calculates savings % compared to weekly pricing, for both monthly and yearly.
    private var savingsPercent: Int? {
        guard let weekly = weeklyProduct,
              product.id != SubscriptionManager.weeklyID else { return nil }
        let weeksInPeriod: Decimal = product.id == SubscriptionManager.yearlyID ? 52 : Decimal(52) / Decimal(12)
        return Self.savingsPercent(price: product.price, weeklyPrice: weekly.price, weeksInPeriod: weeksInPeriod)
    }

    /// Rounded savings vs. weekly pricing; nil when there is no real saving (never shows 0% or negative).
    nonisolated static func savingsPercent(price: Decimal, weeklyPrice: Decimal, weeksInPeriod: Decimal) -> Int? {
        let equivalentWeekly = weeklyPrice * weeksInPeriod
        guard equivalentWeekly > 0 else { return nil }
        let raw = (equivalentWeekly - price) / equivalentWeekly * 100
        let pct = NSDecimalNumber(decimal: raw)
            .rounding(accordingToBehavior: NSDecimalNumberHandler(
                roundingMode: .plain, scale: 0, raiseOnExactness: false,
                raiseOnOverflow: false, raiseOnUnderflow: false, raiseOnDivideByZero: false))
            .intValue
        return pct > 0 ? pct : nil
    }

    private var periodLabel: String {
        switch product.id {
        case SubscriptionManager.weeklyID:  String(localized: "/week")
        case SubscriptionManager.monthlyID: String(localized: "/month")
        case SubscriptionManager.yearlyID:  String(localized: "/year")
        default: ""
        }
    }

    private var isBestValue: Bool { product.id == SubscriptionManager.yearlyID }

    var body: some View {
        Button(action: onSelect) {
            HStack(spacing: 0) {
                VStack(alignment: .leading, spacing: AppDesign.Spacing.xs) {
                    // Wraps to a vertical layout at accessibility sizes / long translations.
                    ViewThatFits(in: .horizontal) {
                        HStack(spacing: AppDesign.Spacing.sm) { titleContent }
                        VStack(alignment: .leading, spacing: AppDesign.Spacing.xs) { titleContent }
                    }

                    ViewThatFits(in: .horizontal) {
                        HStack(spacing: 6) { priceContent }
                        VStack(alignment: .leading, spacing: 2) { priceContent }
                    }
                }

                Spacer(minLength: AppDesign.Spacing.sm)

                SelectionIndicator(isSelected: isSelected)
            }
            .padding(AppDesign.Spacing.md)
            .background(isSelected ? AppDesign.Color.accentTint : AppDesign.Color.surface)
            .clipShape(.rect(cornerRadius: AppDesign.Radius.card))
            .overlay {
                RoundedRectangle(cornerRadius: AppDesign.Radius.card)
                    .strokeBorder(
                        isSelected ? AppDesign.Color.accent : AppDesign.Color.border,
                        lineWidth: isSelected ? 2 : 1
                    )
            }
            .animation(AppDesign.Anim.snappy, value: isSelected)
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    @ViewBuilder
    private var priceContent: some View {
        Text(product.displayPrice)
            .appFont(AppDesign.Typography.monoFootnote)
            .foregroundStyle(AppDesign.Color.textSecondary)
        Text(periodLabel)
            .appFont(AppDesign.Typography.monoCaption)
            .foregroundStyle(AppDesign.Color.textSecondary)
    }

    @ViewBuilder
    private var titleContent: some View {
        Text(product.displayName)
            .appFont(AppDesign.Typography.headline)
            .foregroundStyle(AppDesign.Color.textPrimary)
            .fixedSize(horizontal: false, vertical: true)

        if isBestValue {
            BadgeView(text: String(localized: "Best Value"), isAccent: true)
        }

        if let pct = savingsPercent {
            BadgeView(text: String(format: String(localized: "save.percent"), pct), isAccent: false)
        }
    }
}

// MARK: - Private helpers

private struct BadgeView: View {
    let text: String
    let isAccent: Bool

    var body: some View {
        Text(text)
            .appFont(AppDesign.Typography.captionSemibold)
            .foregroundStyle(isAccent ? AppDesign.Color.onAccent : AppDesign.Color.textPrimary)
            .padding(.horizontal, 8)
            .padding(.vertical, 3)
            .background(isAccent ? AppDesign.Color.accent : AppDesign.Color.surfaceOverlay)
            .clipShape(.capsule)
            .overlay {
                if !isAccent {
                    Capsule().strokeBorder(AppDesign.Color.border, lineWidth: 1)
                }
            }
    }
}

private struct SelectionIndicator: View {
    let isSelected: Bool

    var body: some View {
        ZStack {
            Circle()
                .strokeBorder(
                    isSelected ? AppDesign.Color.accent : AppDesign.Color.border,
                    lineWidth: 2
                )
                .frame(width: 22, height: 22)

            if isSelected {
                Circle()
                    .fill(AppDesign.Color.accent)
                    .frame(width: 12, height: 12)
            }
        }
        .accessibilityHidden(true)
    }
}
