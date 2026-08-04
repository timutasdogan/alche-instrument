import SwiftUI

// MARK: - Direction A · INSTRUMENT · Home
//
// The flagship screen. Hierarchy top to bottom: context band, hero
// resolution score with the one permitted ambient loop behind it, a 7-day
// trend reading, a 2x2 metric card grid ranked by deviation, and a single
// primary CTA fixed in the thumb zone. See spec section 6 (Home wireframe)
// and section 8 (Phase Instruments, the generative visual language).
//
// Prototype only: every value below is mock data, hardcoded in this file.

struct InstrHomeView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @State private var heroProgress: Double = 0
    @State private var shimmerPhase: CGFloat = 0

    private let heroScore = 72
    private let sevenDayScores: [Double] = [58, 61, 65, 63, 68, 70, 72]

    private let metrics: [InstrHomeMetric] = [
        InstrHomeMetric(name: "HRV", kind: .reading(value: "62ms", trend: .up)),
        InstrHomeMetric(name: "SLEEP", kind: .reading(value: "7h12m", trend: .flat)),
        InstrHomeMetric(name: "RECOVERY", kind: .reading(value: "81%", trend: .up)),
        InstrHomeMetric(name: "RITUAL DUE", kind: .prompt(message: "Begin today's session"))
    ]

    private let gridColumns = [
        GridItem(.flexible(), spacing: Instr.S.md),
        GridItem(.flexible(), spacing: Instr.S.md)
    ]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                InstrHomeContextBand()
                    .padding(.bottom, Instr.S.xxl)

                InstrHomeHeroZone(
                    score: heroScore,
                    progress: heroProgress,
                    shimmerPhase: reduceMotion ? 0.35 : shimmerPhase
                )
                .padding(.bottom, Instr.S.xxl)

                InstrHomeSparklineCard(values: sevenDayScores)
                    .padding(.bottom, Instr.S.lg)

                LazyVGrid(columns: gridColumns, spacing: Instr.S.md) {
                    ForEach(metrics) { metric in
                        InstrHomeMetricCard(metric: metric)
                    }
                }
                .padding(.bottom, Instr.S.lg)
            }
            .padding(.horizontal, Instr.S.md)
            .padding(.top, Instr.S.xl)
            // Tab bar lives outside this view, in InstrShell. Clear it.
            .padding(.bottom, Instr.S.md)
        }
        .background(Instr.C.grey0.ignoresSafeArea())
        // The primary action is pinned, not scrolled. It has to sit in the
        // thumb zone on first paint, or the screen fails its 3-second job.
        .safeAreaInset(edge: .bottom) {
            InstrHomeCTA()
                .padding(.horizontal, Instr.S.md)
                .padding(.top, Instr.S.xs)
                .padding(.bottom, Instr.S.sm)
                .background {
                    Instr.C.grey0.ignoresSafeArea(edges: .bottom)
                }
        }
        .onAppear {
            if reduceMotion {
                heroProgress = Double(heroScore)
                shimmerPhase = 0.35
            } else {
                withAnimation(.instrRollUp) {
                    heroProgress = Double(heroScore)
                }
                withAnimation(.instrAmbient) {
                    shimmerPhase = 1
                }
            }
        }
    }
}

// MARK: - Context band

private struct InstrHomeContextBand: View {
    var body: some View {
        HStack {
            Text("08:14 · TUESDAY")
                .instrLabel()
            Spacer()
            Text("BERLIN")
                .instrLabel()
        }
    }
}

// MARK: - Hero zone

private struct InstrHomeHeroZone: View {
    let score: Int
    let progress: Double
    let shimmerPhase: CGFloat

    var body: some View {
        VStack(spacing: Instr.S.xxs) {
            // The number drives layout. The shimmer is a background, so its
            // 140pt field can breathe wider than the glyphs without pushing
            // the label away from the number it belongs to.
            InstrHomeHeroNumber(progress: progress)
                .frame(maxWidth: .infinity)
                .background {
                    InstrHomeAmbientShimmer(phase: shimmerPhase, seed: 4.1)
                        .frame(height: 140)
                        .allowsHitTesting(false)
                }

            Text("RESOLUTION SCORE")
                .instrLabel()

            Text("Your rhythms are in phase this week.")
                .font(Instr.F.body)
                .foregroundStyle(Instr.C.grey700)
                .multilineTextAlignment(.center)
                .frame(maxWidth: 280)
                // More space around a group than within it: the label belongs
                // to the number (8), the read is its own beat (16).
                .padding(.top, Instr.S.xxs)
        }
        .frame(maxWidth: .infinity)
    }
}

/// The rolling hero number. Conforms to `Animatable` so SwiftUI interpolates
/// `progress` frame by frame across `.instrRollUp`, independent of state
/// update cadence. Tabular figures (baked into `Instr.F.hero`) keep digit
/// columns from jittering as the value counts up.
private struct InstrHomeHeroNumber: View, Animatable {
    var progress: Double

    nonisolated var animatableData: Double {
        get { progress }
        set { progress = newValue }
    }

    var body: some View {
        Text("\(Int(progress.rounded()))")
            .font(Instr.F.hero)
            .foregroundStyle(Instr.C.accent500)
            .lineLimit(1)
            .accessibilityLabel("Resolution score \(Int(progress.rounded())) of 100")
    }
}

/// Procedural stand-in for the Phase Instruments hero plate: several
/// sine gratings at slightly mismatched wavelengths (moiré), each with an
/// amplitude modulated by a temporal cosine envelope, `A * cos(phase) *
/// sin(k * x)`, the textbook standing-wave form. Deterministic and seeded:
/// same `seed` and `phase` always draw the same field. `phase` is driven by
/// `.instrAmbient` (8s linear, repeat forever, autoreverse) from the parent,
/// so opacity stays inside the mandated 0.04-0.10 band at every frame.
private struct InstrHomeAmbientShimmer: View, Animatable {
    var phase: CGFloat
    let seed: Double

    nonisolated var animatableData: CGFloat {
        get { phase }
        set { phase = newValue }
    }

    var body: some View {
        Canvas { context, size in
            let angle = Double(phase) * 2 * .pi
            let midY = size.height * 0.5
            let lineCount = 5

            for index in 0..<lineCount {
                let lineSeed = seed + Double(index) * 1.61803
                let wavelength = size.width / (2.2 + Double(index) * 0.4)
                let k = (2 * Double.pi) / max(wavelength, 1)
                let baseAmplitude = size.height * (0.14 + 0.02 * Double(index))
                // Standing wave: spatial sine, amplitude set by a temporal
                // envelope so the field pulses between nodes and antinodes
                // rather than travelling across the frame.
                let envelope = cos(angle + lineSeed)
                let amplitude = baseAmplitude * envelope

                var path = Path()
                let steps = 48
                for step in 0...steps {
                    let x = size.width * (Double(step) / Double(steps))
                    let y = midY + amplitude * sin(k * x + lineSeed)
                    let point = CGPoint(x: x, y: y)
                    if step == 0 {
                        path.move(to: point)
                    } else {
                        path.addLine(to: point)
                    }
                }

                // Clamped to the spec's 0.04-0.10 ambient range.
                let lineOpacity = 0.04 + 0.06 * abs(envelope)
                context.stroke(
                    path,
                    with: .color(Instr.C.accent500.opacity(lineOpacity)),
                    lineWidth: 1
                )
            }
        }
    }
}

// MARK: - Trend instrument

private struct InstrHomeSparklineCard: View {
    let values: [Double]

    var body: some View {
        InstrHomeSparkline(values: values)
            .frame(height: 56)
            .padding(Instr.S.sm)
            .background(Instr.C.grey50)
            .clipShape(RoundedRectangle(cornerRadius: Instr.R.instrument, style: .continuous))
    }
}

/// 7-day trend, drawn as a real path from hardcoded values. `radius-instrument`
/// (4pt) on the container, never `radius-card`: this is a reading, not a
/// grouped unit.
private struct InstrHomeSparkline: View {
    let values: [Double]

    var body: some View {
        Canvas { context, size in
            guard values.count > 1 else { return }

            let minValue = values.min() ?? 0
            let maxValue = values.max() ?? 1
            let range = max(maxValue - minValue, 0.001)
            let stepX = size.width / CGFloat(values.count - 1)
            let verticalInset: CGFloat = 6

            var baseline = Path()
            let baselineY = size.height - verticalInset
            baseline.move(to: CGPoint(x: 0, y: baselineY))
            baseline.addLine(to: CGPoint(x: size.width, y: baselineY))
            context.stroke(baseline, with: .color(Instr.C.grey100), lineWidth: 1)

            var line = Path()
            for (index, value) in values.enumerated() {
                let x = CGFloat(index) * stepX
                let normalized = (value - minValue) / range
                let y = size.height - verticalInset - (CGFloat(normalized) * (size.height - verticalInset * 2))
                let point = CGPoint(x: x, y: y)
                if index == 0 {
                    line.move(to: point)
                } else {
                    line.addLine(to: point)
                }
            }
            context.stroke(line, with: .color(Instr.C.accent500), lineWidth: 2)
        }
        .accessibilityHidden(true)
    }
}

// MARK: - Metric card grid

private enum InstrHomeMetricTrend {
    case up, flat, down

    var symbol: String {
        switch self {
        case .up: "arrow.up"
        case .flat: "minus"
        case .down: "arrow.down"
        }
    }

    /// Semantic colour only, and only because up/down mean something here.
    /// Flat stays neutral grey, never decorative accent.
    var color: Color {
        switch self {
        case .up: Instr.C.success
        case .flat: Instr.C.grey400
        case .down: Instr.C.error
        }
    }
}

private enum InstrHomeMetricKind {
    /// A reading: value beats label, always.
    case reading(value: String, trend: InstrHomeMetricTrend)
    /// A prompt, not a reading. No number to be loud about.
    case prompt(message: String)
}

private struct InstrHomeMetric: Identifiable {
    let id = UUID()
    let name: String
    let kind: InstrHomeMetricKind
}

private struct InstrHomeMetricCard: View {
    let metric: InstrHomeMetric

    var body: some View {
        VStack(alignment: .leading, spacing: Instr.S.xxs) {
            HStack(alignment: .top) {
                Text(metric.name)
                    .instrLabel()
                Spacer()
                if case let .reading(_, trend) = metric.kind {
                    Image(systemName: trend.symbol)
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(trend.color)
                }
            }

            switch metric.kind {
            case let .reading(value, _):
                // The value beats the label. Always. 22pt tabular medium
                // against a 12pt regular label above it.
                Text(value)
                    .font(Instr.F.dataCard)
                    .foregroundStyle(Instr.C.grey900)
            case let .prompt(message):
                Text(message)
                    .font(Instr.F.body)
                    .foregroundStyle(Instr.C.grey700)
            }
        }
        .padding(Instr.S.sm)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Instr.C.grey50)
        .clipShape(RoundedRectangle(cornerRadius: Instr.R.card, style: .continuous))
    }
}

// MARK: - Primary CTA

private struct InstrHomeCTA: View {
    var body: some View {
        Button {
            // Prototype only: no navigation, no ViewModel wiring.
        } label: {
            HStack(spacing: Instr.S.xxs) {
                Text("Begin today's ritual")
                    .font(Instr.F.body)
                Image(systemName: "arrow.right")
                    .font(.system(size: 15, weight: .semibold))
            }
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity, minHeight: 56)
            .background(Instr.C.accent500)
            .clipShape(RoundedRectangle(cornerRadius: Instr.R.chip, style: .continuous))
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Preview

#Preview("Instrument · Home") {
    InstrHomeView()
}
