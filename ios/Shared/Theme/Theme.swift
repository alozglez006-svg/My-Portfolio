import SwiftUI

/// Anthropic-inspired design system: cream backgrounds, charcoal text,
/// terracotta accent. Generous whitespace, no gradients, no decoration.
enum Theme {
    // MARK: - Colors

    /// Soft off-white / cream background — #F5F3F0
    static let background = Color(red: 0.961, green: 0.953, blue: 0.941)

    /// Slightly deeper cream for cards & secondary surfaces — #EDEAE4
    static let surface = Color(red: 0.929, green: 0.918, blue: 0.894)

    /// Deep charcoal for primary text — #1A1A1A
    static let text = Color(red: 0.102, green: 0.102, blue: 0.102)

    /// Muted charcoal for secondary text — #1A1A1A @ 55%
    static let textSecondary = text.opacity(0.55)

    /// Warm terracotta accent — #D97757
    static let accent = Color(red: 0.851, green: 0.467, blue: 0.341)

    /// Hairline separators — charcoal @ 10%
    static let separator = text.opacity(0.10)

    // MARK: - Typography
    // Three families, three jobs:
    //  - Headline → Cooper Lt BT (FinanceBriefing/Resources/Fonts/CooperLtBTRegular.ttf)
    //  - Body & meta ("the rest of the text") → Lora, regular weight
    //    (FinanceBriefing/Resources/Fonts/LoraVariableFont_wght.ttf)
    //  - Subtitles/labels (the small caps eyebrows, e.g. "BANKING") → stay on
    //    the SF Pro system font, set bold for emphasis against the two serifs.
    // Neither custom font ships with iOS — both must be added to both
    // targets and registered in each target's Info.plist before they render
    // (see ios/README.md → "Custom fonts"). Until then SwiftUI silently
    // falls back to the system font, so nothing crashes if one is missing —
    // it just won't look right yet.

    /// Exact PostScript names read from each font file's own name table —
    /// this is what Font.custom must match, which is often NOT the filename.
    private static let headlineFontName = "CooperLtBT-Regular"
    private static let bodyFontName = "Lora-Regular"

    /// Large story headline — Cooper Lt BT
    static func headline(_ size: CGFloat = 28) -> Font {
        .custom(headlineFontName, size: size)
    }

    /// Body prose — Lora, regular weight
    static let body = Font.custom(bodyFontName, size: 17)

    /// Small metadata (source, date, page position) — Lora, regular weight
    static let meta = Font.custom(bodyFontName, size: 13)

    /// Subtitle / eyebrow label ("BANKING", "TODAY'S BRIEFING") — system font, bold
    static let label = Font.system(size: 12, weight: .bold)

    // MARK: - Spacing

    static let margin: CGFloat = 24
    static let paragraphSpacing: CGFloat = 14
}
