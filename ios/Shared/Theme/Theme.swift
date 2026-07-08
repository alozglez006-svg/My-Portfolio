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
    // Headlines use the system *serif* design — this renders as New York on
    // iOS, Apple's built-in editorial serif. It's the same register as the
    // serif Anthropic uses for headings on anthropic.com, without pulling in
    // a licensed font. Body/meta text stays on the SF Pro sans-serif system
    // font for contrast and readability at small sizes.

    /// Large story headline — serif, for an editorial feel
    static func headline(_ size: CGFloat = 28) -> Font {
        .system(size: size, weight: .semibold, design: .serif)
    }

    /// Body prose — comfortable reading size with looser leading applied at call site
    static let body = Font.system(size: 17, weight: .regular)

    /// Small caps-style metadata (source, date)
    static let meta = Font.system(size: 13, weight: .medium)

    /// Section label ("TODAY'S BRIEFING")
    static let label = Font.system(size: 12, weight: .semibold)

    // MARK: - Spacing

    static let margin: CGFloat = 24
    static let paragraphSpacing: CGFloat = 14
}
