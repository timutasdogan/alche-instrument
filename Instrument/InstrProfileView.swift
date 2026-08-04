import SwiftUI

// MARK: - Direction A · INSTRUMENT · Profile screen
//
// Spec: studio/design/ui-directions-2026-08/direction-a-instrument.md, section 6,
// fifth wireframe. 3-second job: "Who am I in this system, what do I control."
//
// This is the one screen in the direction with NO hero number and NO forced
// CTA, by design. It is a settings surface, not a data instrument. That
// absence is itself the signal: hero numbers are reserved for readings.
// Restraint is the whole deliverable here, not an oversight.

struct InstrProfileView: View {
    /// Mock member data, hardcoded. No services, no view model.
    private let memberName = "Timu"
    private let memberSinceYear = "2026"
    private let monogram = "T"

    private let rows: [InstrProfileRow] = [
        InstrProfileRow(title: "Account"),
        InstrProfileRow(title: "Notifications"),
        InstrProfileRow(title: "Data & Privacy"),
        InstrProfileRow(title: "Membership"),
    ]

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                identityBlock
                    .padding(.top, Instr.S.xl)

                Spacer(minLength: Instr.S.lg)

                settingsCard
                    .padding(.horizontal, Instr.S.sm)

                signOutButton
                    .padding(.top, Instr.S.xl)
                    .padding(.bottom, Instr.S.lg)
            }
            .frame(maxWidth: .infinity)
        }
        .background(Instr.C.grey0.ignoresSafeArea())
    }

    // MARK: Identity block

    private var identityBlock: some View {
        VStack(spacing: Instr.S.sm) {
            InstrProfileMonogram(letter: monogram)

            VStack(spacing: Instr.S.xxs) {
                Text(memberName)
                    .font(Instr.F.heading)
                    .foregroundStyle(Instr.C.grey900)

                Text("Member since \(memberSinceYear)")
                    .instrLabel()
            }
        }
    }

    // MARK: Settings list

    private var settingsCard: some View {
        VStack(spacing: 0) {
            ForEach(Array(rows.enumerated()), id: \.element.id) { index, row in
                if index > 0 {
                    Rectangle()
                        .fill(Instr.C.grey100)
                        .frame(height: 1 / UIScreen.main.scale)
                }
                InstrProfileSettingsRow(row: row)
            }
        }
        .background(Instr.C.grey50)
        .clipShape(RoundedRectangle(cornerRadius: Instr.R.card, style: .continuous))
    }

    // MARK: Sign out

    private var signOutButton: some View {
        Button {
            // Prototype only, no auth service wired.
        } label: {
            Text("Sign out")
                .font(Instr.F.body)
                .foregroundStyle(Instr.C.grey500)
                .frame(minHeight: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Row model

private struct InstrProfileRow: Identifiable {
    let id = UUID()
    let title: String
}

// MARK: - Monogram avatar

/// Full-round frame, accent100 fill, the letter in accent700 using
/// Instr.F.heading. Optically centred: SwiftUI's default text baseline sits
/// slightly high in a perfect circle, so the letter gets a small manual
/// nudge downward to read as centred rather than mathematically centred.
private struct InstrProfileMonogram: View {
    let letter: String

    private let diameter: CGFloat = 72

    var body: some View {
        ZStack {
            Circle()
                .fill(Instr.C.accent100)
                .frame(width: diameter, height: diameter)

            Text(letter)
                .font(Instr.F.heading)
                .foregroundStyle(Instr.C.accent700)
                .offset(y: 1)
        }
    }
}

// MARK: - Settings row

/// Every row is a minimum 44pt tap target, per the accessibility contract
/// this screen states in its own copy. Rows here run comfortably taller
/// than the floor: 56pt, so the list reads spacious rather than cramped.
private struct InstrProfileSettingsRow: View {
    let row: InstrProfileRow

    private let rowMinHeight: CGFloat = 56

    var body: some View {
        Button {
            // Prototype only, no destination wired.
        } label: {
            HStack(spacing: Instr.S.sm) {
                Text(row.title)
                    .font(Instr.F.body)
                    .foregroundStyle(Instr.C.grey900)

                Spacer(minLength: Instr.S.sm)

                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(Instr.C.grey400)
            }
            .padding(.horizontal, Instr.S.sm)
            .frame(minHeight: rowMinHeight)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

#Preview("Instrument Profile") {
    InstrProfileView()
}
