import SwiftUI
import UIKit

// MARK: - Direction A · INSTRUMENT · Design Tokens
//
// Spec: studio/design/ui-directions-2026-08/direction-a-instrument.md
// Concept spine: Resolution. A longevity score is the interference pattern of
// many overlapping biological rhythms resolving into one signal.
//
// This namespace is self-contained. It does NOT touch the shipped
// Design/Tokens/Alche*.swift layer, so the App Store build is unaffected.

enum Instr {}

// MARK: - Colour
//
// 9 greys, one accent hue at 5 shades, 4 semantics at 3 shades each.
// Every value is a defined hex. No opacity-derived colours anywhere.
// 60/30/10: 60% ground + card fills, 30% text + structure, 10% accent.

extension Instr {
    enum C {
        // Greys, warm-neutral, never blue-grey
        static let grey0   = Color(hex: 0xFAFAF9)   // app ground
        static let grey50  = Color(hex: 0xF3F3F1)   // card fill
        static let grey100 = Color(hex: 0xE8E7E4)   // hairlines, dividers
        static let grey200 = Color(hex: 0xD4D2CE)   // disabled
        static let grey300 = Color(hex: 0xB3B0AA)   // placeholder
        static let grey400 = Color(hex: 0x8C8880)   // secondary icons
        static let grey500 = Color(hex: 0x6B6862)   // secondary text
        static let grey700 = Color(hex: 0x403E39)   // primary text, soft tier
        static let grey900 = Color(hex: 0x1C1B18)   // primary text. Never #000000.

        // Accent, single hue: Resolve Blue
        static let accent100 = Color(hex: 0xE4EAFB)
        static let accent300 = Color(hex: 0xA9BEF0)
        static let accent500 = Color(hex: 0x4A6CE0)  // the 10% in 60/30/10
        static let accent700 = Color(hex: 0x3450B0)
        static let accent900 = Color(hex: 0x233680)

        // Semantics. These appear only when they mean something.
        static let successBg = Color(hex: 0xCDEBD9)
        static let success   = Color(hex: 0x3F9F6B)
        static let successFg = Color(hex: 0x1F5A3B)

        static let warningBg = Color(hex: 0xF6E1B8)
        static let warning   = Color(hex: 0xD19B2E)
        static let warningFg = Color(hex: 0x7A5613)

        static let errorBg   = Color(hex: 0xF5CFCB)
        static let error     = Color(hex: 0xD65C4C)
        static let errorFg   = Color(hex: 0x7A2B21)

        static let infoBg    = Color(hex: 0xD9E4F2)
        static let info      = Color(hex: 0x5E86B8)
        static let infoFg    = Color(hex: 0x2E4A6E)

        // Shadow tints, named up front rather than ad hoc .opacity() calls
        static let shadowRestTint   = Color(hex: 0x233680, opacity: 0.06)
        static let shadowRaisedTint = Color(hex: 0x233680, opacity: 0.09)
    }
}

// MARK: - Type
//
// One family: Archivo (SIL OFL). 4 sizes, 2 weights, every jump 25%+.
// 12 -> 16 = +33%. 16 -> 22 = +37.5%. 22 -> 56 = +154%.
// Line-height is inversely proportional to size.
//
// Tabular figures are OPT-IN in Archivo, as in every candidate face. They are
// wired into the token itself below, not left to call sites, so a rolling hero
// number can never jitter.

extension Instr {
    enum F {
        static let familyRegular = "ArchivoRoman-Regular"
        static let familyMedium  = "ArchivoRoman-Medium"

        /// 56pt Medium. The ONE hero number per screen. Tabular.
        static let hero    = tabular(familyMedium, 56, relativeTo: .largeTitle)
        /// 22pt Medium. Screen titles, section heads.
        static let heading = Font.custom(familyMedium, size: 22, relativeTo: .title2)
        /// 16pt Regular. Body copy, chat bubbles.
        static let body    = Font.custom(familyRegular, size: 16, relativeTo: .body)
        /// 12pt Regular, uppercase, +4% tracking applied at call site via .instrLabel()
        static let label   = Font.custom(familyRegular, size: 12, relativeTo: .caption)

        /// Any inline number that is not the hero. Tabular, matches body size.
        static let dataBody = tabular(familyMedium, 16, relativeTo: .body)
        /// Mid-weight readings on cards. Tabular.
        static let dataCard = tabular(familyMedium, 22, relativeTo: .title2)

        /// Builds a Font with `tnum` (kNumberSpacingType / kMonospacedNumbersSelector)
        /// baked in, so digits never shift width as values animate.
        static func tabular(_ name: String, _ size: CGFloat, relativeTo style: Font.TextStyle) -> Font {
            guard let base = UIFont(name: name, size: size) else {
                return .system(size: size, weight: .medium, design: .default).monospacedDigit()
            }
            let desc = base.fontDescriptor.addingAttributes([
                .featureSettings: [[
                    UIFontDescriptor.FeatureKey.type: kNumberSpacingType,
                    UIFontDescriptor.FeatureKey.selector: kMonospacedNumbersSelector
                ]]
            ])
            return Font(UIFont(descriptor: desc, size: size)).leading(.tight)
        }
    }

    /// Line-height values from the spec, expressed as the extra leading SwiftUI needs.
    enum LineHeight {
        static let hero: CGFloat    = 54   // 0.96 of 56
        static let heading: CGFloat = 25   // 1.15 of 22
        static let body: CGFloat    = 22   // 1.40 of 16
        static let label: CGFloat   = 16   // 1.30 of 12
    }
}

// MARK: - Space
//
// 8pt grid. 8/12/16/24/32/48/64/96. Every jump 25%+.
// "More space around a group than within it" is enforced literally:
// card padding 16 < gap between cards 24 < gap to next section 32.

extension Instr {
    enum S {
        static let xxs: CGFloat = 8    // icon-to-label
        static let xs:  CGFloat = 12   // tag internal padding
        static let sm:  CGFloat = 16   // card padding, label-to-value
        static let md:  CGFloat = 24   // card-to-card in a grid row
        static let lg:  CGFloat = 32   // section-to-section
        static let xl:  CGFloat = 48   // screen top margin
        static let xxl: CGFloat = 64   // hero isolation zone
        static let xxxl: CGFloat = 96  // unrelated page zones. Once per screen max.
    }
}

// MARK: - Radius
//
// Radius IS the hierarchy signal, not decoration.
// See a 4pt rectangle, you are looking at a READING.
// See a full pill, you are looking at a CONTROL.

extension Instr {
    enum R {
        /// 4pt. "This is raw data." Charts, tables, the hero number's frame.
        static let instrument: CGFloat = 4
        /// 12pt. "This is a grouped unit." The default surface.
        static let card: CGFloat = 12
        /// Full pill. "This is a control." Anything you tap to act, not read.
        static let chip: CGFloat = 9999
    }
}

// MARK: - Shadow
//
// Soft, tinted, blurred. Sits directly beneath (no x-offset), reinforcing the
// grid's verticality. This replaces the shipped system's hard 0-radius shadows.

extension Instr {
    enum Shadow {
        case rest, raised

        var color: Color { self == .rest ? C.shadowRestTint : C.shadowRaisedTint }
        var radius: CGFloat { self == .rest ? 8 : 16 }
        var y: CGFloat { self == .rest ? 2 : 6 }
    }
}

extension View {
    func instrShadow(_ s: Instr.Shadow = .rest) -> some View {
        shadow(color: s.color, radius: s.radius, x: 0, y: s.y)
    }
}

// MARK: - Motion
//
// An instrument responds. It does not linger.

extension Animation {
    /// 220ms easeOut. Default transition.
    static let instrDefault = Animation.easeOut(duration: 0.22)
    /// 120ms easeOut. Tap feedback, chip select.
    static let instrMicro = Animation.easeOut(duration: 0.12)
    /// 900ms. Hero number roll-up. Digits settle per tabular column.
    static let instrRollUp = Animation.timingCurve(0.16, 1, 0.3, 1, duration: 0.9)
    /// 8s linear loop. The one ambient permitted, behind the hero number only.
    static let instrAmbient = Animation.linear(duration: 8).repeatForever(autoreverses: true)
}

// MARK: - Text helpers

extension View {
    /// 12pt uppercase, +4% tracking. Never below 12pt anywhere in this system.
    func instrLabel(_ color: Color = Instr.C.grey500) -> some View {
        font(Instr.F.label)
            .textCase(.uppercase)
            .tracking(0.48)          // 4% of 12pt
            .foregroundStyle(color)
    }
}
