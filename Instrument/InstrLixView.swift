import SwiftUI

// MARK: - Direction A · INSTRUMENT · Lix chat screen
//
// Spec: studio/design/ui-directions-2026-08/direction-a-instrument.md, section 6.
// "This is a conversation, not a form." The chat stream is the single source
// of truth: whenever Lix cites a reading, it lands inline as a small
// radius-instrument card inside the bubble stream, never in a separate panel.
//
// Voice reference: Alche/Features/Onboarding/Lix/ (LixSystemPrompt,
// LixTurns). Lowercase, terse, empirical, never mystical, never clinical.
// Prototype only: mock data, hardcoded below, no services.

struct InstrLixView: View {
    @State private var draft: String = ""

    private let stream = InstrLixMockData.stream

    var body: some View {
        VStack(spacing: 0) {
            InstrLixNavRow()

            ScrollViewReader { proxy in
                ScrollView {
                    LazyVStack(alignment: .leading, spacing: Instr.S.sm) {
                        ForEach(stream) { item in
                            InstrLixStreamRow(item: item)
                                .id(item.id)
                        }
                    }
                    .padding(.horizontal, Instr.S.sm)
                    .padding(.top, Instr.S.sm)
                    .padding(.bottom, Instr.S.lg)
                }
                .onAppear {
                    guard let last = stream.last else { return }
                    proxy.scrollTo(last.id, anchor: .bottom)
                }
            }

            InstrLixInputBar(draft: $draft)
        }
        .background(Instr.C.grey0)
    }
}

// MARK: - Nav row

private struct InstrLixNavRow: View {
    var body: some View {
        HStack(spacing: Instr.S.xxs) {
            Button {
                // Prototype: no NavigationStack host yet. Back action is a stub.
            } label: {
                Image(systemName: "chevron.left")
                    .font(.system(size: 18, weight: .medium))
                    .foregroundStyle(Instr.C.grey900)
                    .frame(width: 44, height: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)

            Text("LIX")
                .instrLabel(Instr.C.grey900)

            Spacer()
        }
        .padding(.trailing, Instr.S.sm)
        .padding(.top, Instr.S.xxs)
    }
}

// MARK: - Stream model

private enum InstrLixRole {
    case lix
    case user
}

private struct InstrLixMessage: Identifiable {
    let id = UUID()
    let role: InstrLixRole
    let text: String
}

/// A single cited reading, rendered inline in the stream when Lix references data.
private struct InstrLixReading: Identifiable {
    let id = UUID()
    let fieldLabel: String
    let value: String
    let delta: String
    /// True when the change is favourable. Drives the semantic colour on the delta.
    let isFavourable: Bool
}

private enum InstrLixStreamItem: Identifiable {
    case message(InstrLixMessage)
    case reading(InstrLixReading)
    case typing

    var id: String {
        switch self {
        case .message(let message): "message-\(message.id)"
        case .reading(let reading): "reading-\(reading.id)"
        case .typing: "typing"
        }
    }
}

// MARK: - Mock data
//
// A realistic 7-message exchange: Lix surfaces a methylation clock reading,
// the user asks why it moved, Lix explains in plain, empirical language.
// Stream ends on the typing indicator, mid-reply to the user's last question.

private enum InstrLixMockData {
    static let stream: [InstrLixStreamItem] = [
        .message(InstrLixMessage(role: .lix, text: "morning. your methylation clock reading came in.")),
        .reading(InstrLixReading(fieldLabel: "biological age", value: "34.2", delta: "▼0.6", isFavourable: true)),
        .message(InstrLixMessage(role: .lix, text: "half a year younger than your last read.")),
        .message(InstrLixMessage(role: .user, text: "wait, why'd it drop")),
        .message(InstrLixMessage(role: .lix, text: "sleep, mostly. seven hours average now, up from five-forty.")),
        .message(InstrLixMessage(role: .user, text: "so it's not really my age")),
        .message(InstrLixMessage(role: .lix, text: "no. how fast you're aging. right now, slower than the calendar.")),
        .message(InstrLixMessage(role: .user, text: "what do i keep doing")),
        .typing,
    ]
}

// MARK: - Stream row

private struct InstrLixStreamRow: View {
    let item: InstrLixStreamItem

    var body: some View {
        switch item {
        case .message(let message):
            InstrLixBubble(message: message)
        case .reading(let reading):
            InstrLixReadingCard(reading: reading)
        case .typing:
            InstrLixTypingIndicator()
        }
    }
}

// MARK: - Bubbles

private struct InstrLixBubble: View {
    let message: InstrLixMessage

    private var isUser: Bool { message.role == .user }

    var body: some View {
        HStack(spacing: 0) {
            if isUser { Spacer(minLength: Instr.S.xl) }

            Text(message.text)
                .font(Instr.F.body)
                .foregroundStyle(Instr.C.grey900)
                .multilineTextAlignment(.leading)
                .padding(.horizontal, Instr.S.sm)
                .padding(.vertical, Instr.S.xs)
                .background(isUser ? Instr.C.accent100 : Instr.C.grey50)
                .clipShape(RoundedRectangle(cornerRadius: Instr.R.card, style: .continuous))
                .frame(maxWidth: InstrLixBubble.maxBubbleWidth, alignment: .leading)

            if !isUser { Spacer(minLength: Instr.S.xl) }
        }
        .frame(maxWidth: .infinity, alignment: isUser ? .trailing : .leading)
    }

    private static var maxBubbleWidth: CGFloat {
        UIScreen.main.bounds.width * 0.78
    }
}

// MARK: - Inline data card

private struct InstrLixReadingCard: View {
    let reading: InstrLixReading

    var body: some View {
        HStack(spacing: Instr.S.xs) {
            Text(reading.fieldLabel)
                .instrLabel(Instr.C.grey500)

            Text(reading.value)
                .font(Instr.F.dataBody)
                .foregroundStyle(Instr.C.grey900)

            Text(reading.delta)
                .font(Instr.F.dataBody)
                .foregroundStyle(reading.isFavourable ? Instr.C.success : Instr.C.error)

            Spacer(minLength: 0)
        }
        .padding(.horizontal, Instr.S.sm)
        .padding(.vertical, Instr.S.xs)
        .background(Instr.C.grey50)
        .clipShape(RoundedRectangle(cornerRadius: Instr.R.instrument, style: .continuous))
        .frame(maxWidth: InstrLixReadingCard.maxCardWidth, alignment: .leading)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private static var maxCardWidth: CGFloat {
        UIScreen.main.bounds.width * 0.6
    }
}

// MARK: - Typing indicator

private struct InstrLixTypingIndicator: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var bounce = false

    var body: some View {
        HStack(spacing: Instr.S.xxs) {
            ForEach(0..<3, id: \.self) { index in
                Circle()
                    .fill(Instr.C.grey400)
                    .frame(width: 6, height: 6)
                    .offset(y: (reduceMotion || !bounce) ? 0 : -4)
                    .animation(
                        reduceMotion
                            ? nil
                            : Animation.instrDefault.repeatForever(autoreverses: true).delay(Double(index) * 0.12),
                        value: bounce
                    )
            }
        }
        .padding(.horizontal, Instr.S.sm)
        .padding(.vertical, Instr.S.sm)
        .background(Instr.C.grey50)
        .clipShape(RoundedRectangle(cornerRadius: Instr.R.card, style: .continuous))
        .frame(maxWidth: .infinity, alignment: .leading)
        .onAppear {
            guard !reduceMotion else { return }
            bounce = true
        }
    }
}

// MARK: - Input bar

private struct InstrLixInputBar: View {
    @Binding var draft: String
    @FocusState private var isFocused: Bool

    var body: some View {
        HStack(spacing: Instr.S.xs) {
            TextField(
                "",
                text: $draft,
                prompt: Text("Message Lix...").foregroundStyle(Instr.C.grey300)
            )
            .font(Instr.F.body)
            .foregroundStyle(Instr.C.grey900)
            .focused($isFocused)
            .padding(.leading, Instr.S.sm)
            .frame(height: 44)

            InstrLixSendButton {
                draft = ""
                isFocused = false
            }
        }
        .padding(.trailing, Instr.S.xxs)
        .background(Instr.C.grey50)
        .overlay(
            RoundedRectangle(cornerRadius: Instr.R.chip, style: .continuous)
                .stroke(Instr.C.grey100, lineWidth: 1)
        )
        .clipShape(RoundedRectangle(cornerRadius: Instr.R.chip, style: .continuous))
        .padding(.horizontal, Instr.S.sm)
        .padding(.top, Instr.S.sm)
        .padding(.bottom, Instr.S.xxl)
    }
}

private struct InstrLixSendButton: View {
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: "arrow.up")
                .font(.system(size: 16, weight: .medium))
                .foregroundStyle(Instr.C.grey0)
                .frame(width: 44, height: 44)
                .background(Instr.C.accent500)
                .clipShape(Circle())
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Preview

#Preview("Instrument · Lix chat") {
    InstrLixView()
}
