import SwiftUI

/// Single source of truth for every visual token in ReplAI.
/// Changing a value here propagates to all views automatically.
enum AppDesign {

    /// App Group identifier shared between the main app and Share Extension.
    static let appGroupID = "group.com.huseyinataseven.replai"

    /// Filename used to pass screenshot data from Share Extension → main app.
    static let pendingImageFilename = "pendingImage.jpg"

    /// UserDefaults key caching the subscription state for extensions that cannot
    /// run StoreKit (Action Extension). Written by the main app on every entitlement refresh.
    static let isSubscribedKey = "cachedIsSubscribed"

    /// UserDefaults key for the one-time nonce written by the Share Extension.
    /// The main app verifies its presence before processing a replai://analyze URL,
    /// preventing third-party apps from triggering the analysis flow.
    static let pendingNonceKey = "pendingAnalysisNonce"

    enum Spacing {
        static let xs:  Double = 4
        static let sm:  Double = 8
        static let md:  Double = 16
        static let lg:  Double = 24
        static let xl:  Double = 32
        static let xxl: Double = 48
    }

    /// 4C "Midnight Editorial" radii (Figma radius/card, radius/control).
    enum Radius {
        /// Cards, plan rows, wells (Figma radius/card).
        static let card: Double = 10
        /// Buttons and small controls (Figma radius/control).
        static let control: Double = 8
        static let sm: Double = 10
        static let md: Double = 18
        static let lg: Double = 26
    }

    /// 4C "Midnight Editorial" palette (Figma collection "ReplAI / Semantic", dark only).
    /// All text pairs pass WCAG 4.5:1; the lowest is accent on surfaceRaised at 6.2:1.
    enum Color {
        /// surface/base #1B1917 — screen backgrounds
        static let background     = SwiftUI.Color(red: 0x1B / 255, green: 0x19 / 255, blue: 0x17 / 255)
        /// surface/raised #292522 — cards, plan rows, wells
        static let surface        = SwiftUI.Color(red: 0x29 / 255, green: 0x25 / 255, blue: 0x22 / 255)
        /// surface/overlay #332E2A — pills and bordered buttons on top of cards
        static let surfaceOverlay = SwiftUI.Color(red: 0x33 / 255, green: 0x2E / 255, blue: 0x2A / 255)
        /// border/subtle #74665B — card strokes and dividers
        static let border         = SwiftUI.Color(red: 0x74 / 255, green: 0x66 / 255, blue: 0x5B / 255)
        /// text/primary #F3EDE6
        static let textPrimary    = SwiftUI.Color(red: 0xF3 / 255, green: 0xED / 255, blue: 0xE6 / 255)
        /// text/secondary #BEB2A7
        static let textSecondary  = SwiftUI.Color(red: 0xBE / 255, green: 0xB2 / 255, blue: 0xA7 / 255)
        /// accent/primary #D29A77 — copper: CTAs, selection, links, accent text
        static let accent         = SwiftUI.Color(red: 0xD2 / 255, green: 0x9A / 255, blue: 0x77 / 255)
        /// Accent used as text on the dark surfaces (same copper, 7.2:1 on background).
        static let accentText     = accent
        /// text/on-accent #1B1917 — labels on an accent fill
        static let onAccent       = SwiftUI.Color(red: 0x1B / 255, green: 0x19 / 255, blue: 0x17 / 255)
        /// status/danger #FF7A70 — purchase and restore errors (6.9:1 on background)
        static let danger         = SwiftUI.Color(red: 0xFF / 255, green: 0x7A / 255, blue: 0x70 / 255)
        /// Selected plan row fill: accent at 12%.
        static let accentTint     = accent.opacity(0.12)
        /// Kept for source compatibility; 4C uses a solid copper accent, no gradient.
        static let accentGradient = LinearGradient(colors: [accent, accent], startPoint: .top, endPoint: .bottom)
        /// Kept for source compatibility; 4C savings badges use surfaceOverlay.
        static let savings        = surfaceOverlay
    }

    /// Legacy font tokens (SF Pro, no longer Rounded). New code uses `.appFont(_:)`.
    enum Font {
        static let largeTitle = SwiftUI.Font.system(.largeTitle,  design: .serif, weight: .semibold)
        static let title      = SwiftUI.Font.system(.title,       design: .serif, weight: .semibold)
        static let title2     = SwiftUI.Font.system(.title2,      design: .serif, weight: .semibold)
        static let headline   = SwiftUI.Font.system(.headline)
        static let body       = SwiftUI.Font.system(.body)
        static let subhead    = SwiftUI.Font.system(.subheadline)
        static let footnote   = SwiftUI.Font.system(.footnote)
        static let caption    = SwiftUI.Font.system(.caption)
    }

    /// 4C text styles, one per Figma style "ReplAI/T/<iOS text style>/<design weight size>".
    /// Sizes scale with Dynamic Type relative to the named iOS text style (see `.appFont`).
    /// Serif = New York, mono = SF Mono, sans = SF Pro.
    enum Typography {
        /// largeTitle/Serif SemiBold 40 — Home "ReplAI"
        static let display        = AppTextStyle(size: 40, weight: .semibold, design: .serif, relativeTo: .largeTitle)
        /// title/Serif SemiBold 30 — Paywall "Unlock ReplAI"
        static let paywallTitle   = AppTextStyle(size: 30, weight: .semibold, design: .serif, relativeTo: .title)
        /// title2/Serif Italic 24 — Home tagline
        static let tagline        = AppTextStyle(size: 24, weight: .regular, design: .serif, relativeTo: .title2, italic: true)
        /// title2/Serif SemiBold 24 — error title
        static let errorTitle     = AppTextStyle(size: 24, weight: .semibold, design: .serif, relativeTo: .title2)
        /// title3/Serif SemiBold 20 — section title ("How it works")
        static let sectionTitle   = AppTextStyle(size: 20, weight: .semibold, design: .serif, relativeTo: .title3)
        /// title3/Serif Medium 20 — "What's happening"
        static let cardTitle      = AppTextStyle(size: 20, weight: .medium, design: .serif, relativeTo: .title3)
        /// title3/Serif Italic 20 — "Choose your reply"
        static let sectionItalic  = AppTextStyle(size: 20, weight: .regular, design: .serif, relativeTo: .title3, italic: true)
        /// body/Serif SemiBold 18 — locked insight title (blurred)
        static let insightTitle   = AppTextStyle(size: 18, weight: .semibold, design: .serif, relativeTo: .body)
        /// headline/Sans Semibold 17 — buttons, plan name, current loading stage
        static let headline       = AppTextStyle(size: 17, weight: .semibold, design: .default, relativeTo: .headline)
        /// body/Sans Regular 17 (line height 141%) — reply text, features, messages
        static let body           = AppTextStyle(size: 17, weight: .regular, design: .default, relativeTo: .body, lineSpacing: 4)
        /// callout/Sans Regular 16 (line height 135%) — step text
        static let callout        = AppTextStyle(size: 16, weight: .regular, design: .default, relativeTo: .callout, lineSpacing: 2.5)
        /// subheadline/Sans Regular 15 — Home intro, footer, plan errors
        static let subheadline    = AppTextStyle(size: 15, weight: .regular, design: .default, relativeTo: .subheadline)
        /// subheadline/Sans Medium 15 — toolbar text buttons
        static let subheadlineMedium = AppTextStyle(size: 15, weight: .medium, design: .default, relativeTo: .subheadline)
        /// subheadline/Sans Semibold 15 — "Emotional insight" overlay
        static let subheadlineSemibold = AppTextStyle(size: 15, weight: .semibold, design: .default, relativeTo: .subheadline)
        /// footnote/Sans Regular 13 — privacy line, legal links
        static let footnote       = AppTextStyle(size: 13, weight: .regular, design: .default, relativeTo: .footnote)
        /// footnote/Sans Semibold 13 — "Upgrade to unlock"
        static let footnoteSemibold = AppTextStyle(size: 13, weight: .semibold, design: .default, relativeTo: .footnote)
        /// footnote/Sans Semibold 13 +8% tracking, uppercase — tone label on reply cards
        static let toneLabel      = AppTextStyle(size: 13, weight: .semibold, design: .default, relativeTo: .footnote, tracking: 0.08, uppercase: true)
        /// caption/Sans Regular 12 — renewal note
        static let caption        = AppTextStyle(size: 12, weight: .regular, design: .default, relativeTo: .caption)
        /// caption/Sans Semibold 12 — pills and badges
        static let captionSemibold = AppTextStyle(size: 12, weight: .semibold, design: .default, relativeTo: .caption)
        /// subheadline/Mono Medium 15 — step numbers "01"
        static let stepNumber     = AppTextStyle(size: 15, weight: .medium, design: .monospaced, relativeTo: .subheadline)
        /// footnote/Mono Regular 13 — usage badge, plan price
        static let monoFootnote   = AppTextStyle(size: 13, weight: .regular, design: .monospaced, relativeTo: .footnote)
        /// caption/Mono Regular 12 — billing period
        static let monoCaption    = AppTextStyle(size: 12, weight: .regular, design: .monospaced, relativeTo: .caption)
    }

    enum Anim {
        static let standard = SwiftUI.Animation.spring(response: 0.35, dampingFraction: 0.80)
        static let slow     = SwiftUI.Animation.easeInOut(duration: 0.45)
        static let snappy   = SwiftUI.Animation.spring(response: 0.25, dampingFraction: 0.75)
    }
}

/// One 4C text style: an exact design size that still scales with Dynamic Type
/// relative to an iOS text style (via `@ScaledMetric` in `AppFontModifier`).
struct AppTextStyle: Equatable, Sendable {
    let size: CGFloat
    let weight: Font.Weight
    let design: Font.Design
    let relativeTo: Font.TextStyle
    var italic = false
    /// Letter spacing as a fraction of the font size (0.08 = +8%).
    var tracking: CGFloat = 0
    /// Extra line spacing in points at the base size; scales with the font.
    var lineSpacing: CGFloat = 0
    var uppercase = false
}

struct AppFontModifier: ViewModifier {
    let style: AppTextStyle
    @ScaledMetric private var size: CGFloat

    init(style: AppTextStyle) {
        self.style = style
        _size = ScaledMetric(wrappedValue: style.size, relativeTo: style.relativeTo)
    }

    func body(content: Content) -> some View {
        content
            .font(.system(size: size, weight: style.weight, design: style.design))
            .italic(style.italic)
            .tracking(style.tracking * size)
            .lineSpacing(style.lineSpacing * size / style.size)
            .textCase(style.uppercase ? .uppercase : nil)
    }
}

extension View {
    /// Applies a 4C text style, e.g. `.appFont(AppDesign.Typography.headline)`.
    func appFont(_ style: AppTextStyle) -> some View {
        modifier(AppFontModifier(style: style))
    }
}
