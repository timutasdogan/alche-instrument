import SwiftUI

// MARK: - Direction A · INSTRUMENT · Roadmap screen
//
// Spec: studio/design/ui-directions-2026-08/direction-a-instrument.md, section 6,
// fourth wireframe (Progress/Roadmap). 3-second job: "Am I trending up or
// down, and where am I on the plan."
//
// Hierarchy top to bottom: phase label -> the ONE trend instrument -> phase-
// dot progression -> this week's focus card -> primary CTA. The old multi-
// metric comparison table from Progress is deliberately NOT here: it lives
// one tap deeper behind "View full plan."

struct InstrRoadmapView: View {
    private let phases = InstrRoadmapPhase.mocks
    private let currentPhaseIndex = 1 // Resolution

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Instr.S.lg) {
                titleBlock

                trendInstrument

                InstrRoadmapPhaseTrack(phases: phases, currentIndex: currentPhaseIndex)

                focusCard

                InstrRoadmapPrimaryButton()
                    .padding(.top, Instr.S.xs)
            }
            .padding(.horizontal, Instr.S.sm)
            .padding(.top, Instr.S.xl)
            .padding(.bottom, Instr.S.xxl)
        }
        .background(Instr.C.grey0.ignoresSafeArea())
    }

    // MARK: Title

    private var titleBlock: some View {
        VStack(alignment: .leading, spacing: Instr.S.xxs) {
            Text("ROADMAP")
                .font(Instr.F.heading)
                .foregroundStyle(Instr.C.grey900)

            Text("Phase 2 of 5 · Resolution")
                .instrLabel(Instr.C.accent500)
        }
    }

    // MARK: Trend instrument

    /// The screen's centrepiece: one harmonograph-style trend line, not a
    /// wall of charts. Radius-instrument (4pt) container, grey100 baseline
    /// grid, accent500 stroke, per the 60/30/10 rule.
    private var trendInstrument: some View {
        InstrRoadmapTrendCanvas(seed: 7)
            .frame(height: 148)
            .padding(Instr.S.sm)
            .background(
                RoundedRectangle(cornerRadius: Instr.R.instrument, style: .continuous)
                    .fill(Instr.C.grey0)
            )
            .overlay(
                RoundedRectangle(cornerRadius: Instr.R.instrument, style: .continuous)
                    .strokeBorder(Instr.C.grey100, lineWidth: 1)
            )
    }

    // MARK: Focus card

    private var focusCard: some View {
        VStack(alignment: .leading, spacing: Instr.S.xxs) {
            Text("This week's focus")
                .instrLabel()

            Text("Circadian anchoring")
                .font(Instr.F.heading)
                .foregroundStyle(Instr.C.grey900)

            Text("Get morning light and a consistent wake time locked in daily, so your core temperature and cortisol curves settle back into phase together.")
                .font(Instr.F.body)
                .foregroundStyle(Instr.C.grey700)
        }
        .padding(Instr.S.sm)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: Instr.R.card, style: .continuous)
                .fill(Instr.C.grey50)
        )
    }
}

// MARK: - Trend instrument canvas
//
// A real damped-oscillation trace, not a marketing squiggle: two coupled
// sine/cosine terms whose combined amplitude decays over time, per spec
// section 8's harmonograph description ("the literal trace of two or three
// pendulums swinging in coupled frequencies, decaying in amplitude over time
// as friction damps the system"). Seeded and deterministic: the same seed
// always draws the same trace. This is a static reading, not an ambient
// loop, so it draws once and holds, which trivially satisfies the reduced-
// motion contract (there is nothing to pause).

private struct InstrRoadmapTrendCanvas: View {
    let seed: Double

    var body: some View {
        Canvas { context, size in
            InstrRoadmapTrendCanvas.drawGrid(context: context, size: size)
            InstrRoadmapTrendCanvas.drawTrace(context: context, size: size, seed: seed)
        }
    }

    private static func drawGrid(context: GraphicsContext, size: CGSize) {
        var grid = Path()

        let rows = 4
        for row in 0...rows {
            let y = size.height * CGFloat(row) / CGFloat(rows)
            grid.move(to: CGPoint(x: 0, y: y))
            grid.addLine(to: CGPoint(x: size.width, y: y))
        }

        let columns = 6
        for column in 0...columns {
            let x = size.width * CGFloat(column) / CGFloat(columns)
            grid.move(to: CGPoint(x: x, y: 0))
            grid.addLine(to: CGPoint(x: x, y: size.height))
        }

        context.stroke(grid, with: .color(Instr.C.grey100), lineWidth: 1)
    }

    /// y(t) = decay(t) * [ sin(f1 * t) + 0.45 * cos(f2 * t + phase) ]
    /// Two coupled oscillators at different frequencies, summed, then damped
    /// by a decaying exponential envelope: a rhythm settling into resolution.
    private static func drawTrace(context: GraphicsContext, size: CGSize, seed: Double) {
        let midY = size.height / 2
        let amplitude = size.height * 0.3

        let damping = 1.1 + (seed.truncatingRemainder(dividingBy: 5)) * 0.08
        let frequencyA = 3.0 + (seed.truncatingRemainder(dividingBy: 3)) * 0.2
        let frequencyB = 4.6
        let phaseOffset = (seed.truncatingRemainder(dividingBy: 7)) * 0.35

        var trace = Path()
        let samples = 220

        for step in 0...samples {
            let t = Double(step) / Double(samples)
            let decay = exp(-damping * t)
            let wave = sin(t * frequencyA * 2 * .pi) + 0.45 * cos(t * frequencyB * 2 * .pi + phaseOffset)
            let value = wave * decay

            let x = CGFloat(t) * size.width
            let y = midY - CGFloat(value) * amplitude

            if step == 0 {
                trace.move(to: CGPoint(x: x, y: y))
            } else {
                trace.addLine(to: CGPoint(x: x, y: y))
            }
        }

        context.stroke(
            trace,
            with: .color(Instr.C.accent500),
            style: StrokeStyle(lineWidth: 2.5, lineCap: .round, lineJoin: .round)
        )
    }
}

// MARK: - Phase-dot progression
//
// Five dots on a connecting rule. Filled accent500 = complete, outline
// grey200 = upcoming, and the current phase gets its own larger ringed
// treatment so it reads as distinct from both. Labels sit in fixed-width
// columns below their dot (multiline, small, scaled down before they would
// ever collide), so a narrow device never crowds two labels into each other.

private struct InstrRoadmapPhaseTrack: View {
    let phases: [InstrRoadmapPhase]
    let currentIndex: Int

    private let dotRowHeight: CGFloat = 20
    private let connectorWidth: CGFloat = 10

    var body: some View {
        HStack(alignment: .top, spacing: 0) {
            ForEach(Array(phases.enumerated()), id: \.offset) { index, phase in
                dotColumn(index: index, phase: phase)

                if index < phases.count - 1 {
                    connectorColumn(traversed: index < currentIndex)
                }
            }
        }
    }

    private func dotColumn(index: Int, phase: InstrRoadmapPhase) -> some View {
        VStack(spacing: Instr.S.xxs) {
            InstrRoadmapPhaseDot(state: dotState(for: index))
                .frame(height: dotRowHeight)

            Text(phase.trackLabel)
                .instrLabel(index == currentIndex ? Instr.C.accent500 : Instr.C.grey500)
                .multilineTextAlignment(.center)
                .lineLimit(1)
                .allowsTightening(true)
        }
        .frame(maxWidth: .infinity)
    }

    private func connectorColumn(traversed: Bool) -> some View {
        VStack(spacing: Instr.S.xxs) {
            Rectangle()
                .fill(traversed ? Instr.C.accent500 : Instr.C.grey200)
                .frame(height: 2)
                .frame(height: dotRowHeight)

            Color.clear.frame(height: 1)
        }
        .frame(width: connectorWidth)
    }

    private func dotState(for index: Int) -> InstrRoadmapPhaseDot.State {
        if index < currentIndex { return .complete }
        if index == currentIndex { return .current }
        return .upcoming
    }
}

private struct InstrRoadmapPhaseDot: View {
    enum State { case complete, current, upcoming }

    let state: State

    var body: some View {
        ZStack {
            switch state {
            case .complete:
                Circle()
                    .fill(Instr.C.accent500)
                    .frame(width: 14, height: 14)
            case .current:
                Circle()
                    .strokeBorder(Instr.C.accent500, lineWidth: 2)
                    .frame(width: 20, height: 20)
                Circle()
                    .fill(Instr.C.accent500)
                    .frame(width: 9, height: 9)
            case .upcoming:
                Circle()
                    .strokeBorder(Instr.C.grey200, lineWidth: 2)
                    .frame(width: 14, height: 14)
            }
        }
        .frame(width: 20, height: 20)
    }
}

// MARK: - Primary CTA

/// "View full plan," trailing arrow, full-pill accent500 fill, thumb zone,
/// 44pt+ tap target.
private struct InstrRoadmapPrimaryButton: View {
    var body: some View {
        Button {
            // Prototype only, no navigation wired.
        } label: {
            HStack(spacing: Instr.S.xxs) {
                Text("View full plan")
                    .font(Instr.F.body)

                Image(systemName: "arrow.right")
                    .font(.system(size: 15, weight: .medium))
            }
            .foregroundStyle(Instr.C.grey0)
            .frame(maxWidth: .infinity, minHeight: 52)
            .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .background(Capsule().fill(Instr.C.accent500))
    }
}

// MARK: - Mock data

private struct InstrRoadmapPhase {
    /// Full name. Used by the phase indicator at the top of the screen.
    let name: String
    /// Track label. Five labels share the screen width, so each must fit on one
    /// line at the system's 12pt floor. "Resolution" cannot, and scaling it
    /// down would breach the floor that fixes diagnosed failure 7, so the track
    /// carries a short form. The full word is never lost: it is stated in
    /// "PHASE 2 OF 5 · RESOLUTION" directly above.
    let trackLabel: String

    init(name: String, trackLabel: String? = nil) {
        self.name = name
        self.trackLabel = trackLabel ?? name
    }

    static let mocks: [InstrRoadmapPhase] = [
        InstrRoadmapPhase(name: "Detox"),
        InstrRoadmapPhase(name: "Resolution", trackLabel: "Resolve"),
        InstrRoadmapPhase(name: "Repair"),
        InstrRoadmapPhase(name: "Rebuild"),
        InstrRoadmapPhase(name: "Maintain")
    ]
}

#Preview("Instrument Roadmap") {
    InstrRoadmapView()
}
