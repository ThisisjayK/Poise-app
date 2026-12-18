import AppKit
import SwiftUI

public struct VisualEffectSurface: NSViewRepresentable {
    public let material: NSVisualEffectView.Material
    public let blendingMode: NSVisualEffectView.BlendingMode
    public let darkAppearance: Bool

    public init(
        material: NSVisualEffectView.Material = .hudWindow,
        blendingMode: NSVisualEffectView.BlendingMode = .behindWindow,
        darkAppearance: Bool = true
    ) {
        self.material = material
        self.blendingMode = blendingMode
        self.darkAppearance = darkAppearance
    }

    public func makeNSView(context: Context) -> NSVisualEffectView {
        let view = NSVisualEffectView()
        view.material = material
        view.blendingMode = blendingMode
        view.state = .active
        view.wantsLayer = true
        if darkAppearance {
            view.appearance = NSAppearance(named: .darkAqua)
        }
        return view
    }

    public func updateNSView(_ nsView: NSVisualEffectView, context: Context) {
        nsView.material = material
        nsView.blendingMode = blendingMode
        nsView.state = .active
        nsView.appearance = darkAppearance ? NSAppearance(named: .darkAqua) : nil
    }
}

public struct ApplePressButtonStyle: ButtonStyle {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    public var pressedScale: CGFloat

    public init(pressedScale: CGFloat = 0.97) {
        self.pressedScale = pressedScale
    }

    public func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(reduceMotion ? 1.0 : (configuration.isPressed ? pressedScale : 1.0))
            .opacity(configuration.isPressed ? 0.84 : 1.0)
            .animation(
                reduceMotion ? nil : .spring(response: 0.14, dampingFraction: 1.0),
                value: configuration.isPressed
            )
    }
}

public struct MacKeycapLabel: View {
    public let keys: [String]

    public init(_ keys: String...) {
        self.keys = keys
    }

    public var body: some View {
        HStack(spacing: 3) {
            ForEach(Array(keys.enumerated()), id: \.offset) { _, key in
                Text(key)
                    .font(.system(size: 10.5, weight: .medium, design: .rounded))
                    .foregroundStyle(.secondary)
                    .padding(.horizontal, 5)
                    .padding(.vertical, 2)
                    .background(
                        RoundedRectangle(cornerRadius: 4.5, style: .continuous)
                            .fill(Color.primary.opacity(0.08))
                            .overlay(
                                RoundedRectangle(cornerRadius: 4.5, style: .continuous)
                                    .strokeBorder(Color.primary.opacity(0.14), lineWidth: 0.5)
                            )
                    )
            }
        }
    }
}

/// Brand palette: neutral greys with one blue accent, taken from Google Antigravity's
/// own color tokens (antigravity.google CSS).
public enum Brand {
    /// Primary: ink. Light grey #E6EAF0 on dark surfaces, near-black #121317 on light ones.
    public static let primary = Color(nsColor: NSColor(name: nil) { appearance in
        appearance.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua
            ? NSColor(srgbRed: 0xE6/255, green: 0xEA/255, blue: 0xF0/255, alpha: 1)
            : NSColor(srgbRed: 0x12/255, green: 0x13/255, blue: 0x17/255, alpha: 1)
    })
    /// Text on a primary fill: the opposite ink.
    public static let onPrimary = Color(nsColor: NSColor(name: nil) { appearance in
        appearance.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua
            ? NSColor(srgbRed: 0x12/255, green: 0x13/255, blue: 0x17/255, alpha: 1)
            : NSColor.white
    })
    /// Secondary: neutral grey #45474D (Antigravity grey-800).
    public static let secondary = Color(red: 0x45/255, green: 0x47/255, blue: 0x4D/255)
    /// Accent: blue #3279F9 (Antigravity blue-600).
    public static let accent = Color(red: 0x32/255, green: 0x79/255, blue: 0xF9/255)
    public static let warning = Color.yellow
}

public struct SettingsBadgeIcon: View {
    public let systemName: String

    public init(_ systemName: String) {
        self.systemName = systemName
    }

    public var body: some View {
        Image(systemName: systemName)
            .font(.system(size: 12, weight: .semibold))
            .foregroundStyle(.white)
            .frame(width: 24, height: 24)
            .background(
                RoundedRectangle(cornerRadius: 6, style: .continuous)
                    .fill(Brand.secondary)
            )
    }
}

public struct LiveAudioWaveform: View {
    public let systemLevel: Float
    public let micLevel: Float
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    public init(systemLevel: Float, micLevel: Float) {
        self.systemLevel = systemLevel
        self.micLevel = micLevel
    }

    public var body: some View {
        let energy = max(systemLevel, micLevel)
        let heights: [CGFloat] = [
            max(4, min(14, 4 + CGFloat(systemLevel) * 14)),
            max(5, min(15, 5 + CGFloat(energy) * 16)),
            max(4, min(14, 4 + CGFloat(micLevel) * 14)),
            max(4, min(12, 4 + CGFloat(energy) * 11))
        ]

        HStack(alignment: .center, spacing: 2) {
            ForEach(0..<4, id: \.self) { idx in
                Capsule()
                    .fill(.foreground.opacity(idx < 2 ? 0.95 : 0.6))
                    .frame(width: 2.2, height: heights[idx])
            }
        }
        .frame(width: 18, height: 15)
        .animation(reduceMotion ? nil : .spring(response: 0.16, dampingFraction: 0.85), value: energy)
    }
}

public struct PoiseLogoMark: View {
    public let size: CGFloat

    public init(size: CGFloat = 34) {
        self.size = size
    }

    public var body: some View {
        Group {
            if let url = Bundle.main.url(forResource: "PoiseLogo", withExtension: "png"),
               let nsImage = NSImage(contentsOf: url) {
                Image(nsImage: nsImage)
                    .resizable()
                    .interpolation(.high)
                    .aspectRatio(contentMode: .fit)
            } else {
                SettingsBadgeIcon("waveform")
            }
        }
        .frame(width: size, height: size)
        .clipShape(RoundedRectangle(cornerRadius: size * 0.225, style: .continuous))
    }
}

/// Native AppKit drag handle so top/bottom HUD chrome moves the floating panel freely
/// without stealing scrollbar drags or trackpad scrolling inside ScrollViews.
public struct WindowDragHandle: NSViewRepresentable {
    public init() {}

    public func makeNSView(context: Context) -> DraggableNSView {
        DraggableNSView()
    }

    public func updateNSView(_ nsView: DraggableNSView, context: Context) {}

    public final class DraggableNSView: NSView {
        public override var mouseDownCanMoveWindow: Bool { true }

        public override func mouseDown(with event: NSEvent) {
            window?.performDrag(with: event)
        }
    }
}

/// Settings button with clear rest, hover, pressed and disabled states.
public struct PoiseButtonStyle: ButtonStyle {
    public enum Kind { case primary, secondary }
    public var kind: Kind

    public init(_ kind: Kind = .secondary) {
        self.kind = kind
    }

    public func makeBody(configuration: Configuration) -> some View {
        StyledBody(configuration: configuration, kind: kind)
    }

    private struct StyledBody: View {
        let configuration: Configuration
        let kind: Kind
        @Environment(\.isEnabled) private var isEnabled
        @Environment(\.accessibilityReduceMotion) private var reduceMotion
        @StateObject private var hover = HoverState()
        private var hovering: Bool { hover.hovering }

        var body: some View {
            let pressed = configuration.isPressed
            configuration.label
                .font(.system(size: 12.5, weight: .medium))
                .foregroundStyle(kind == .primary ? Brand.onPrimary : Color.primary)
                .padding(.horizontal, 13)
                .padding(.vertical, 6)
                .background(background(pressed: pressed))
                .overlay(
                    RoundedRectangle(cornerRadius: 7, style: .continuous)
                        .strokeBorder(kind == .primary ? Color.clear : Color.primary.opacity(0.10), lineWidth: 0.5)
                )
                .scaleEffect(pressed && !reduceMotion ? 0.97 : 1)
                .opacity(isEnabled ? 1 : 0.45)
                .contentShape(Rectangle())
                .onHover { hover.hovering = $0 }
                .animation(reduceMotion ? nil : .easeOut(duration: 0.14), value: hovering)
                .animation(reduceMotion ? nil : .spring(response: 0.18, dampingFraction: 0.9), value: pressed)
        }

        @ViewBuilder
        private func background(pressed: Bool) -> some View {
            let shape = RoundedRectangle(cornerRadius: 7, style: .continuous)
            switch kind {
            case .primary:
                // Solid primary: brighter on hover, deeper when pressed.
                shape.fill(Brand.primary)
                    .opacity(!isEnabled ? 1 : (pressed ? 0.78 : (hovering ? 0.9 : 1)))
            case .secondary:
                shape.fill(Color.primary.opacity(!isEnabled ? 0.06 : (pressed ? 0.18 : (hovering ? 0.13 : 0.08))))
            }
        }
    }
}

/// Hover label for the floating bar. Standard tooltips (.help) usually don't appear
/// in a non-activating panel when Poise isn't the active app, so this draws its own.
public struct HoverHint: ViewModifier {
    public let text: String
    @StateObject private var state = HoverState()
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    public init(_ text: String) { self.text = text }

    public func body(content: Content) -> some View {
        content
            .onHover { inside in
                state.hovering = inside
                if inside {
                    let state = self.state
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
                        if state.hovering { state.showing = true }
                    }
                } else {
                    state.showing = false
                }
            }
            .overlay(alignment: .top) {
                if state.showing {
                    Text(text)
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(.white)
                        .fixedSize()
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(
                            Capsule().fill(Color.black.opacity(0.88))
                                .overlay(Capsule().strokeBorder(Color.white.opacity(0.15), lineWidth: 0.5))
                        )
                        .offset(y: -30)
                        .transition(.opacity)
                        .allowsHitTesting(false)
                }
            }
            .animation(reduceMotion ? nil : .easeOut(duration: 0.12), value: state.hovering)
            .animation(reduceMotion ? nil : .easeOut(duration: 0.12), value: state.showing)
            .accessibilityHint(text)
    }
}

@MainActor
final class HoverState: ObservableObject {
    @Published var hovering = false
    @Published var showing = false
}

public extension View {
    func hoverHint(_ text: String) -> some View { modifier(HoverHint(text)) }
}

/// Live voice visual: a thin line that ripples into a few strands as audio gets louder.
/// Plain palette colors, no glow; driven by the real capture level, still when Reduce Motion is on.
public struct VoiceWaveView: View {
    public var level: Double
    public var active: Bool
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    public init(level: Double, active: Bool = true) {
        self.level = level
        self.active = active
    }

    private static let strands: [(color: Color, phase: Double, scale: Double, opacity: Double)] = [
        (Brand.primary, 0.0, 1.0, 0.9),
        (Brand.accent, 0.45, 0.85, 0.9),
        (Brand.secondary, 0.9, 0.7, 0.9)
    ]

    public var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 30.0, paused: !active || reduceMotion)) { timeline in
            let t = reduceMotion ? 0 : timeline.date.timeIntervalSinceReferenceDate
            Canvas { context, size in
                let mid = size.height / 2
                let loudness = min(1, max(0, level) * 1.8)
                let amplitude = (active ? 0.06 + 0.94 * loudness : 0) * size.height * 0.44
                let center = 0.5 + 0.26 * sin(t * 0.6)

                func strandPath(phase: Double, scale: Double) -> Path {
                    var path = Path()
                    let step: CGFloat = 2
                    var x: CGFloat = 0
                    while x <= size.width {
                        let nx = Double(x / max(size.width, 1))
                        let envelope = exp(-pow((nx - center) / 0.2, 2)) + 0.45 * exp(-pow((nx - (1 - center)) / 0.14, 2))
                        let y = mid - CGFloat(amplitude * scale * envelope * sin(nx * 9 * .pi + t * 3.2 + phase))
                        if x == 0 { path.move(to: CGPoint(x: x, y: y)) } else { path.addLine(to: CGPoint(x: x, y: y)) }
                        x += step
                    }
                    return path
                }

                // Base line, fading out toward both ends.
                var base = Path()
                base.move(to: CGPoint(x: 0, y: mid))
                base.addLine(to: CGPoint(x: size.width, y: mid))
                let fade = GraphicsContext.Shading.linearGradient(
                    Gradient(colors: [Brand.primary.opacity(0), Brand.primary.opacity(0.35), Brand.primary.opacity(0)]),
                    startPoint: CGPoint(x: 0, y: mid), endPoint: CGPoint(x: size.width, y: mid)
                )
                context.stroke(base, with: fade, lineWidth: 1)

                for strand in Self.strands.reversed() {
                    let path = strandPath(phase: strand.phase, scale: strand.scale)
                    context.stroke(path, with: .color(strand.color.opacity(strand.opacity)), lineWidth: 1.2)
                }
            }
        }
        .accessibilityLabel(active ? "Listening" : "Not listening")
    }
}

/// Thinking indicator: a faint dot grid. Dots are a little larger inside a soft circle that
/// drifts slowly, and the color eases through primary, secondary and accent.
public struct ThinkingDots: View {
    public var spacing: CGFloat
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    public init(spacing: CGFloat = 9) { self.spacing = spacing }

    /// Resolved for a dark surface, since the dots only appear in the dark answer window.
    private static let palette: [NSColor] = {
        var colors: [NSColor] = []
        NSAppearance(named: .darkAqua)?.performAsCurrentDrawingAppearance {
            colors = [Brand.primary, Brand.secondary, Brand.accent].map {
                NSColor($0).usingColorSpace(.sRGB) ?? .gray
            }
        }
        return colors.count == 3 ? colors : [.lightGray, .darkGray, .systemBlue]
    }()

    /// Smoothly blends between the three palette colors, one full cycle every 6 seconds.
    private static func color(at t: Double) -> Color {
        let cycle = (t / 2).truncatingRemainder(dividingBy: 3)
        let i = Int(cycle)
        let f = CGFloat(cycle - Double(i))
        let eased = f * f * (3 - 2 * f)
        let a = palette[i], b = palette[(i + 1) % 3]
        return Color(
            red: Double(a.redComponent + (b.redComponent - a.redComponent) * eased),
            green: Double(a.greenComponent + (b.greenComponent - a.greenComponent) * eased),
            blue: Double(a.blueComponent + (b.blueComponent - a.blueComponent) * eased)
        )
    }

    public var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 30.0, paused: reduceMotion)) { timeline in
            let t = reduceMotion ? 0 : timeline.date.timeIntervalSinceReferenceDate
            let tint = Self.color(at: t)
            Canvas { context, size in
                let cols = max(1, Int(size.width / spacing))
                let rows = max(1, Int(size.height / spacing))
                let offsetX = (size.width - CGFloat(cols - 1) * spacing) / 2
                let offsetY = (size.height - CGFloat(rows - 1) * spacing) / 2
                let cx = size.width * (0.5 + 0.25 * sin(t * 0.5))
                let cy = size.height * (0.5 + 0.2 * sin(t * 0.7 + 1.0))
                let radius = size.height * (0.6 + 0.06 * sin(t * 1.2)) + spacing
                let maxDot = spacing * 0.24
                for row in 0..<rows {
                    for col in 0..<cols {
                        let x = offsetX + CGFloat(col) * spacing
                        let y = offsetY + CGFloat(row) * spacing
                        let distance = hypot(x - cx, (y - cy) * 1.15)
                        let falloff = max(0, 1 - distance / (radius * 1.9))
                        let strength = falloff * falloff
                        let dot = max(0.6, maxDot * strength)
                        let rect = CGRect(x: x - dot, y: y - dot, width: dot * 2, height: dot * 2)
                        context.fill(Path(ellipseIn: rect), with: .color(tint.opacity(0.06 + 0.4 * strength)))
                    }
                }
            }
        }
        .accessibilityLabel("Thinking")
    }
}

/// Streamed answer text that fades in word by word as it arrives. Words that come in a burst
/// are staggered slightly so they read in order. Shows plain text when `animate` is false.
public struct WordRevealText: View {
    public let text: String
    public let animate: Bool
    @StateObject private var model = WordRevealModel()

    private static let stagger: TimeInterval = 0.03
    private static let fade: TimeInterval = 0.28

    public init(_ text: String, animate: Bool) {
        self.text = text
        self.animate = animate
    }

    public var body: some View {
        let tokens = Self.tokens(in: text)
        let times = model.revealTimes(count: tokens.count, animate: animate, stagger: Self.stagger)
        let finished = (times.last ?? .distantPast).addingTimeInterval(Self.fade) < Date()
        TimelineView(.animation(minimumInterval: 1.0 / 60.0, paused: finished)) { timeline in
            let now = timeline.date
            tokens.indices.reduce(Text("")) { result, i in
                let progress = min(1, max(0, now.timeIntervalSince(times[i]) / Self.fade))
                return result + Text(tokens[i]).foregroundStyle(Color.primary.opacity(progress))
            }
        }
    }

    /// Words with their trailing whitespace, so joining them gives back the original text.
    static func tokens(in text: String) -> [String] {
        var tokens: [String] = []
        var current = ""
        var inSpace = false
        for ch in text {
            let space = ch.isWhitespace
            if !space && inSpace && !current.isEmpty {
                tokens.append(current)
                current = ""
            }
            current.append(ch)
            inSpace = space
        }
        if !current.isEmpty { tokens.append(current) }
        return tokens
    }
}

@MainActor final class WordRevealModel: ObservableObject {
    private var times: [Date] = []

    /// When each word starts to appear. New words never start before the one in front of them.
    func revealTimes(count: Int, animate: Bool, stagger: TimeInterval) -> [Date] {
        let now = Date()
        if times.count > count { times.removeLast(times.count - count) }
        while times.count < count {
            if animate {
                let previous = times.last ?? .distantPast
                times.append(max(now, previous.addingTimeInterval(stagger)))
            } else {
                times.append(.distantPast)
            }
        }
        return times
    }
}
