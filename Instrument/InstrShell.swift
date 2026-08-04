import SwiftUI

// MARK: - Direction A · INSTRUMENT · Prototype shell
//
// Hosts the five redesigned screens behind a tab bar so the direction can be
// walked end to end. Prototype only: mock data, no services, no persistence.
//
// The tab bar follows the direction's radius contract. The active indicator is
// a full pill (Instr.R.chip) because it is a CONTROL, never a reading.

struct InstrShell: View {
    @State private var tab: InstrTab = InstrShell.launchTab

    /// Lets visual QA screenshot any tab directly:
    /// `simctl launch <dev> <bundle> -InstrumentPrototype -InstrTab markers`
    static var launchTab: InstrTab {
        let args = ProcessInfo.processInfo.arguments
        guard let i = args.firstIndex(of: "-InstrTab"), i + 1 < args.count,
              let t = InstrTab(rawValue: args[i + 1]) else { return .home }
        return t
    }

    var body: some View {
        Group {
            switch tab {
            case .home:    InstrHomeView()
            case .lix:     InstrLixView()
            case .markers: InstrBiomarkersView()
            case .roadmap: InstrRoadmapView()
            case .profile: InstrProfileView()
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        // safeAreaInset, not a ZStack overlay: a screen's own pinned CTA then
        // stacks ABOVE the tab bar instead of rendering underneath it.
        .safeAreaInset(edge: .bottom, spacing: 0) {
            InstrTabBar(selection: $tab)
        }
        .background(Instr.C.grey0)
    }
}

// MARK: - Tabs

enum InstrTab: String, CaseIterable, Identifiable {
    case home, lix, markers, roadmap, profile
    var id: String { rawValue }

    var title: String {
        switch self {
        case .home:    "Today"
        case .lix:     "Lix"
        case .markers: "Markers"
        case .roadmap: "Plan"
        case .profile: "You"
        }
    }

    var icon: String {
        switch self {
        case .home:    "waveform"
        case .lix:     "bubble.left"
        case .markers: "chart.bar"
        case .roadmap: "point.topleft.down.to.point.bottomright.curvepath"
        case .profile: "person"
        }
    }
}

// MARK: - Tab bar

private struct InstrTabBar: View {
    @Binding var selection: InstrTab

    var body: some View {
        HStack(spacing: 0) {
            ForEach(InstrTab.allCases) { tab in
                Button {
                    withAnimation(.instrMicro) { selection = tab }
                } label: {
                    VStack(spacing: Instr.S.xxs / 2) {
                        Image(systemName: tab.icon)
                            .font(.system(size: 18, weight: selection == tab ? .medium : .regular))
                            .frame(height: 20)
                        Text(tab.title)
                            .font(Instr.F.label)
                            .tracking(0.36)
                    }
                    .foregroundStyle(selection == tab ? Instr.C.accent500 : Instr.C.grey400)
                    // 44pt minimum tap target, per the craft contract
                    .frame(maxWidth: .infinity, minHeight: 44)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.top, Instr.S.xs)
        .padding(.bottom, Instr.S.xxs)
        .background(alignment: .top) {
            ZStack(alignment: .top) {
                Instr.C.grey0
                Rectangle()
                    .fill(Instr.C.grey100)
                    .frame(height: 1 / UIScreen.main.scale)
            }
            .ignoresSafeArea(edges: .bottom)
        }
    }
}

#Preview("Instrument shell") {
    InstrShell()
}
