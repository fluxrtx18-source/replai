import SwiftUI

/// A single tone-specific reply card. Tap anywhere to copy the reply text.
struct ReplyCardView: View {
    let tone: ReplyTone
    let replyText: String
    let isCopied: Bool
    var isRecommended: Bool = false
    var isLocked: Bool = false
    let onCopy: () -> Void
    // Not private: a private stored property would make the memberwise init fileprivate.
    @Environment(\.accessibilityReduceMotion) var reduceMotion

    var body: some View {
        Button(action: onCopy) {
            cardContent
        }
        .buttonStyle(.plain)
        // Locked cards must never announce the actual reply text.
        // The label is kept generic so VoiceOver users know the tone exists
        // and what action is available, without exposing paid content.
        .accessibilityLabel(isLocked
            ? "\(tone.displayName) reply — locked"
            : "\(isRecommended ? String(localized: "Suggested") + ". " : "")\(tone.displayName) reply: \(replyText)")
        .accessibilityHint(isLocked
            ? Text("Double-tap to upgrade")
            : isCopied ? Text("Copied to clipboard") : Text("Double-tap to copy"))
        .sensoryFeedback(.success, trigger: isCopied)
    }

    private var cardContent: some View {
        VStack(alignment: .leading, spacing: 12) {
            headerRow

            if isLocked {
                // Blurred reply preview + lock pill to surface the upgrade prompt
                // without hiding that there is content behind the gate.
                ZStack {
                    replyBody
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .blur(radius: 5)
                        // Rasterise the blurred text once instead of re-running the
                        // Gaussian blur every frame during scroll/copy animation.
                        .drawingGroup()
                        .allowsHitTesting(false)
                        // Hide from VoiceOver — the reply text is a paid feature.
                        // The parent Button's accessibilityLabel is set conditionally
                        // above so locked cards never announce the actual reply.
                        .accessibilityHidden(true)

                    HStack(spacing: 6) {
                        Image(systemName: "lock.fill")
                            .accessibilityHidden(true)
                        Text("Upgrade to unlock")
                    }
                    .appFont(AppDesign.Typography.footnoteSemibold)
                    .foregroundStyle(AppDesign.Color.accent)
                    .padding(.horizontal, 14)
                    .padding(.vertical, AppDesign.Spacing.sm)
                    .background(AppDesign.Color.surfaceOverlay, in: .capsule)
                    .overlay(Capsule().strokeBorder(AppDesign.Color.accent, lineWidth: 1))
                }
            } else {
                replyBody
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(AppDesign.Spacing.md)
        .background(AppDesign.Color.surface)
        .clipShape(RoundedRectangle(cornerRadius: AppDesign.Radius.card, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: AppDesign.Radius.card, style: .continuous)
                .strokeBorder(
                    isCopied ? AppDesign.Color.accent : AppDesign.Color.border,
                    lineWidth: isCopied ? 2 : 1
                )
        }
        .contentShape(Rectangle())
        .animation(AppDesign.Anim.snappy, value: isCopied)
    }

    private var replyBody: some View {
        Text(replyText)
            .appFont(AppDesign.Typography.body)
            .foregroundStyle(AppDesign.Color.textPrimary)
            .fixedSize(horizontal: false, vertical: true)
            .multilineTextAlignment(.leading)
    }

    private var toneLabel: some View {
        Text(tone.displayName)
            .appFont(AppDesign.Typography.toneLabel)
            .foregroundStyle(isCopied ? AppDesign.Color.accent : AppDesign.Color.textPrimary)
            .fixedSize(horizontal: false, vertical: true)
    }

    private var suggestedPill: some View {
        HStack(spacing: 3) {
            Image(systemName: "sparkles")
            Text("Suggested")
        }
        .appFont(AppDesign.Typography.captionSemibold)
        .foregroundStyle(AppDesign.Color.accent)
        .padding(.horizontal, 10)
        .padding(.vertical, 5)
        .overlay(Capsule().strokeBorder(AppDesign.Color.accent, lineWidth: 1))
        .transition(reduceMotion ? .opacity : .scale.combined(with: .opacity))
    }

    private var copyPill: some View {
        let color = isCopied ? AppDesign.Color.accent : AppDesign.Color.textSecondary
        return HStack(spacing: AppDesign.Spacing.xs) {
            Image(systemName: isCopied ? "checkmark" : "doc.on.doc")
            Text(isCopied ? "Copied" : "Copy")
        }
        .appFont(AppDesign.Typography.captionSemibold)
        .foregroundStyle(color)
        .padding(.horizontal, 10)
        .padding(.vertical, 5)
        .overlay(Capsule().strokeBorder(isCopied ? AppDesign.Color.accent : AppDesign.Color.border, lineWidth: 1))
        .frame(minHeight: 44)
        .contentShape(Rectangle())
    }

    /// Wraps instead of truncating at large Dynamic Type sizes.
    private var headerRow: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: AppDesign.Spacing.sm) {
                toneLabel
                if isRecommended { suggestedPill }
                Spacer(minLength: AppDesign.Spacing.sm)
                if !isLocked { copyPill }
            }
            VStack(alignment: .leading, spacing: AppDesign.Spacing.sm) {
                HStack(spacing: AppDesign.Spacing.sm) {
                    toneLabel
                    if isRecommended { suggestedPill }
                }
                if !isLocked { copyPill }
            }
            VStack(alignment: .leading, spacing: AppDesign.Spacing.sm) {
                toneLabel
                if isRecommended { suggestedPill }
                if !isLocked { copyPill }
            }
        }
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    VStack(spacing: AppDesign.Spacing.md) {
        ReplyCardView(
            tone: .calm,
            replyText: "I hear you. Can we slow down for a moment? I want to understand what you're feeling.",
            isCopied: false,
            onCopy: {}
        )
        ReplyCardView(
            tone: .assertive,
            replyText: "I need you to stop raising your voice before we can continue this conversation.",
            isCopied: true,
            onCopy: {}
        )
    }
    .padding()
    .background(AppDesign.Color.background)
}
