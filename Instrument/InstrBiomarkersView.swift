import SwiftUI

// MARK: - Direction A · INSTRUMENT · Biomarkers screen
//
// 3-second job: which of my markers need attention.
// A single-column list of readings, ranked worst-deviation-first. The ranking
// IS the screen's thesis: no alphabetical order, no chronology, just "what
// matters most is at the top." Each reading is a radius-instrument (4pt)
// container, and the worst 1-2 rows carry a low-opacity procedural micro-plate
// (Canvas, seeded, deterministic) standing in for the real Higgsfield plate.

struct InstrBiomarkersView: View {
    private let markers: [InstrBioMarker] = InstrBioMarker.mocks.sorted {
        $0.deviation > $1.deviation
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Instr.S.lg) {
                InstrBioTitleBlock()

                VStack(spacing: Instr.S.md) {
                    ForEach(Array(markers.enumerated()), id: \.element.id) { index, marker in
                        InstrBioMarkerRow(marker: marker, showsPlate: index < 2)
                    }
                }
            }
            .padding(.horizontal, Instr.S.sm)
            .padding(.top, Instr.S.xl)
            .padding(.bottom, Instr.S.md)
        }
        .background(Instr.C.grey0.ignoresSafeArea())
        // Pinned, not scrolled. The marker list is long enough that a CTA at
        // the end of the scroll would never be in the thumb zone.
        .safeAreaInset(edge: .bottom) {
            InstrBioBookPanelButton()
                .padding(.horizontal, Instr.S.sm)
                .padding(.top, Instr.S.xs)
                .padding(.bottom, Instr.S.sm)
                // Solid, not translucent. This button is an outline with a
                // clear fill, so anything less than opaque lets the scrolling
                // list read straight through the CTA.
                .background {
                    Instr.C.grey0.ignoresSafeArea(edges: .bottom)
                }
        }
    }
}

// MARK: - Title block

private struct InstrBioTitleBlock: View {
    var body: some View {
        VStack(alignment: .leading, spacing: Instr.S.xxs) {
            HStack(alignment: .top) {
                Text("BIOMARKERS")
                    .font(Instr.F.heading)
                    .foregroundStyle(Instr.C.grey900)

                Spacer()

                Button {
                    // Prototype only, no destination wired.
                } label: {
                    Image(systemName: "gearshape")
                        .font(.system(size: 18, weight: .regular))
                        .foregroundStyle(Instr.C.grey700)
                        .frame(width: 44, height: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }

            Text("Ranked by what needs attention first.")
                .font(Instr.F.body)
                .foregroundStyle(Instr.C.grey500)
        }
    }
}

// MARK: - Marker row

private struct InstrBioMarkerRow: View {
    let marker: InstrBioMarker
    let showsPlate: Bool

    var body: some View {
        ZStack {
            if showsPlate {
                InstrBioMicroPlate(seed: marker.seed, style: marker.plateStyle)
                    .opacity(0.08)
                    // The plate is evidence, not wallpaper. Fade it out of the
                    // left column so the label and the value are read against
                    // clean ground, and let it live in the trailing space.
                    .mask {
                        LinearGradient(
                            stops: [
                                .init(color: .clear, location: 0.0),
                                .init(color: .clear, location: 0.32),
                                .init(color: .black, location: 0.72),
                                .init(color: .black, location: 1.0)
                            ],
                            startPoint: .leading, endPoint: .trailing
                        )
                    }
                    .clipShape(RoundedRectangle(cornerRadius: Instr.R.instrument, style: .continuous))
                    .allowsHitTesting(false)
            }

            VStack(alignment: .leading, spacing: Instr.S.xs) {
                HStack(alignment: .top) {
                    Text(marker.name)
                        .instrLabel()

                    Spacer()

                    InstrBioStatusTag(status: marker.status)
                }

                HStack(alignment: .lastTextBaseline, spacing: Instr.S.xxs / 2) {
                    Text(marker.value)
                        .font(Instr.F.dataCard)
                        .foregroundStyle(Instr.C.grey900)

                    Text(marker.unit)
                        .font(Instr.F.label)
                        .foregroundStyle(Instr.C.grey500)
                }
            }
            .padding(Instr.S.sm)
        }
        .background(Instr.C.grey50)
        .clipShape(RoundedRectangle(cornerRadius: Instr.R.instrument, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: Instr.R.instrument, style: .continuous)
                .strokeBorder(Instr.C.grey100, lineWidth: 1)
        )
    }
}

// MARK: - Status tag

private struct InstrBioStatusTag: View {
    let status: InstrBioStatus

    var body: some View {
        Text(status.label)
            .instrLabel(status.foreground)
            .padding(.horizontal, Instr.S.xs)
            .padding(.vertical, Instr.S.xxs / 2)
            .background(status.background)
            .clipShape(Capsule())
    }
}

// MARK: - Secondary CTA

private struct InstrBioBookPanelButton: View {
    var body: some View {
        Button {
            // Prototype only, no booking flow wired.
        } label: {
            Text("Book a panel")
                .font(Instr.F.body)
                .foregroundStyle(Instr.C.grey700)
                .frame(maxWidth: .infinity, minHeight: 44)
        }
        .buttonStyle(.plain)
        .overlay(
            Capsule()
                .strokeBorder(Instr.C.grey700, lineWidth: 1)
        )
    }
}

// MARK: - Mock data

private enum InstrBioStatus {
    case high, low, ok

    var label: String {
        switch self {
        case .high: "High"
        case .low: "Low"
        case .ok: "OK"
        }
    }

    var foreground: Color {
        switch self {
        case .high: Instr.C.errorFg
        case .low: Instr.C.warningFg
        case .ok: Instr.C.grey500
        }
    }

    var background: Color {
        switch self {
        case .high: Instr.C.errorBg
        case .low: Instr.C.warningBg
        case .ok: Instr.C.grey100
        }
    }
}

private enum InstrBioPlateStyle {
    case moire, harmonograph
}

private struct InstrBioMarker: Identifiable {
    let id: String
    let name: String
    let value: String
    let unit: String
    let status: InstrBioStatus
    /// Normalised distance from the reference range. 0 = dead centre, higher = worse.
    let deviation: Double
    let seed: UInt64
    let plateStyle: InstrBioPlateStyle

    static let mocks: [InstrBioMarker] = [
        InstrBioMarker(
            id: "cortisol",
            name: "Cortisol",
            value: "18.4",
            unit: "μg/dL",
            status: .high,
            deviation: 0.92,
            seed: 1001,
            plateStyle: .moire
        ),
        InstrBioMarker(
            id: "apob",
            name: "ApoB",
            value: "142",
            unit: "mg/dL",
            status: .high,
            deviation: 0.74,
            seed: 1002,
            plateStyle: .harmonograph
        ),
        InstrBioMarker(
            id: "hscrp",
            name: "hs-CRP",
            value: "4.1",
            unit: "mg/L",
            status: .high,
            deviation: 0.51,
            seed: 1003,
            plateStyle: .moire
        ),
        InstrBioMarker(
            id: "vitamind",
            name: "Vitamin D",
            value: "22",
            unit: "ng/mL",
            status: .low,
            deviation: 0.38,
            seed: 1004,
            plateStyle: .harmonograph
        ),
        InstrBioMarker(
            id: "hba1c",
            name: "HbA1c",
            value: "5.6",
            unit: "%",
            status: .ok,
            deviation: 0.14,
            seed: 1005,
            plateStyle: .moire
        ),
        InstrBioMarker(
            id: "glucose",
            name: "Fasting glucose",
            value: "91",
            unit: "mg/dL",
            status: .ok,
            deviation: 0.08,
            seed: 1006,
            plateStyle: .moire
        ),
        InstrBioMarker(
            id: "hrv",
            name: "HRV",
            value: "62",
            unit: "ms",
            status: .ok,
            deviation: 0.03,
            seed: 1007,
            plateStyle: .harmonograph
        )
    ]
}

// MARK: - Generative micro-plate
//
// Procedural stand-in for the Higgsfield plate assets (spec section 8, "Phase
// Instruments"). Real trigonometry, seeded per marker, deterministic: same
// seed always draws the same plate. Two families used here: a moire pair of
// offset gratings, and a harmonograph decay trace. Respects reduced motion by
// rendering the static resolved frame instead of animating.

private struct InstrBioMicroPlate: View {
    let seed: UInt64
    let style: InstrBioPlateStyle
    var body: some View {
        // Static by design. The spec permits exactly one ambient loop in the
        // whole app, the standing-wave shimmer behind the Home hero number.
        // A marker plate is evidence that a reading was measured, not motion.
        //
        // This also removes a real defect: the previous version drove the
        // grating angle from `context.date.timeIntervalSinceReferenceDate`,
        // which is absolute time (~7.8e8), not elapsed time. The two gratings
        // landed at effectively arbitrary angles, so the moire beat collapsed
        // and the plate rendered as a uniform diamond mesh.
        Canvas { ctx, size in
            switch style {
            case .moire:
                InstrBioMicroPlate.drawMoire(ctx: ctx, size: size, seed: seed, time: 0)
            case .harmonograph:
                InstrBioMicroPlate.drawHarmonograph(ctx: ctx, size: size, seed: seed, time: 0)
            }
        }
    }

    /// Two overlaid line gratings at a slight angle mismatch, producing an
    /// emergent interference band. Angle and spacing derive from the seed.
    private static func drawMoire(ctx: GraphicsContext, size: CGSize, seed: UInt64, time: TimeInterval) {
        var rng = InstrBioSeededGenerator(seed: seed)
        // Beat spacing of two gratings is p / (2 sin(theta/2)). Tight spacing
        // with a wide angle collapses the beat below line spacing and the eye
        // reads a mesh, not interference. Coarser lines and a shallower angle
        // put roughly two or three bands across a row, which is what actually
        // reads as moire.
        let spacing: CGFloat = CGFloat(11 + rng.nextDouble() * 3)
        let baseAngle = Double.pi / 180 * (4 + rng.nextDouble() * 2)
        let drift = time * 0.02

        for pairIndex in 0..<2 {
            let angle = pairIndex == 0 ? drift : baseAngle - drift
            // A slight period mismatch on the second grating deepens the beat.
            let pitch = pairIndex == 0 ? spacing : spacing * 1.06
            var path = Path()
            let diagonal = sqrt(size.width * size.width + size.height * size.height)
            var offset: CGFloat = -diagonal
            while offset < diagonal {
                let dx = CGFloat(sin(angle)) * diagonal
                let dy = CGFloat(cos(angle)) * diagonal
                let midX = size.width / 2
                let midY = size.height / 2
                let start = CGPoint(x: midX - dx + offset, y: midY - dy)
                let end = CGPoint(x: midX + dx + offset, y: midY + dy)
                path.move(to: start)
                path.addLine(to: end)
                offset += pitch
            }
            ctx.stroke(path, with: .color(Instr.C.grey900), lineWidth: 1.0)
        }
    }

    /// A decaying two-pendulum harmonograph trace, damping toward the centre.
    private static func drawHarmonograph(ctx: GraphicsContext, size: CGSize, seed: UInt64, time: TimeInterval) {
        var rng = InstrBioSeededGenerator(seed: seed)
        let freqA = 2.0 + rng.nextDouble() * 1.0
        let freqB = 3.0 + rng.nextDouble() * 1.0
        let phaseOffset = rng.nextDouble() * .pi
        let damping = 0.15 + rng.nextDouble() * 0.1
        let spin = time * 0.05

        var path = Path()
        let centerX = size.width / 2
        let centerY = size.height / 2
        let amplitude = min(size.width, size.height) / 2 * 0.85
        let steps = 260

        for i in 0...steps {
            let tt = Double(i) / Double(steps) * 8 * .pi
            let decay = exp(-damping * tt / (2 * .pi))
            let x = amplitude * decay * sin(freqA * tt + spin)
            let y = amplitude * decay * sin(freqB * tt + phaseOffset + spin)
            let point = CGPoint(x: centerX + x, y: centerY + y)
            if i == 0 {
                path.move(to: point)
            } else {
                path.addLine(to: point)
            }
        }
        ctx.stroke(path, with: .color(Instr.C.grey900), lineWidth: 0.75)
    }
}

/// Minimal deterministic PRNG (splitmix64) so a given seed always draws the
/// same plate. Not cryptographic, just repeatable across launches.
private struct InstrBioSeededGenerator {
    private var state: UInt64

    init(seed: UInt64) {
        state = seed
    }

    mutating func next() -> UInt64 {
        state = state &+ 0x9E3779B97F4A7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58476D1CE4E5B9
        z = (z ^ (z >> 27)) &* 0x94D049BB133111EB
        return z ^ (z >> 31)
    }

    mutating func nextDouble() -> Double {
        Double(next() % 1_000_000) / 1_000_000
    }
}

#Preview("Biomarkers") {
    InstrBiomarkersView()
}
