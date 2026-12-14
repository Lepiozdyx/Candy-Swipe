import SwiftUI
import UIKit
import AVFoundation

// MARK: - Palette and type

enum C {
    static let pink = Color(hex: 0xFF5FA2)
    static let berry = Color(hex: 0xD62872)
    static let mint = Color(hex: 0x3DD6B5)
    static let mintDeep = Color(hex: 0x129A7E)
    static let lemon = Color(hex: 0xFFD84D)
    static let caramel = Color(hex: 0xF2994A)
    static let choco = Color(hex: 0x7A4230)
    static let chocoDark = Color(hex: 0x3E1F14)
    static let grape = Color(hex: 0x9B5DE5)
    static let grapeDeep = Color(hex: 0x6A2FBF)
    static let sky = Color(hex: 0x7CC8FF)
    static let skyDeep = Color(hex: 0x2F8FE0)
    static let cream = Color(hex: 0xFFF6EC)
    static let ink = Color(hex: 0x4A2318)
    static let gold = Color(hex: 0xFFC93C)
    static let goldDeep = Color(hex: 0xD98A00)
    static let orange = Color(hex: 0xFF8A3D)
    static let grass = Color(hex: 0xA8EFC9)
    static let grassDeep = Color(hex: 0x6FD9A6)
}

extension Color {
    init(hex: UInt32, alpha: Double = 1) {
        self.init(.sRGB, red: Double((hex >> 16) & 0xFF) / 255, green: Double((hex >> 8) & 0xFF) / 255,
                  blue: Double(hex & 0xFF) / 255, opacity: alpha)
    }
}

enum F {
    static func display(_ s: CGFloat) -> Font { .system(size: s, weight: .black, design: .rounded) }
    static func bold(_ s: CGFloat) -> Font { .system(size: s, weight: .heavy, design: .rounded) }
    static func body(_ s: CGFloat = 16, _ w: Font.Weight = .semibold) -> Font { .system(size: s, weight: w, design: .rounded) }
}

/// White candy lettering with a thick coloured outline.
struct CandyTitle: ViewModifier {
    var color: Color
    func body(content: Content) -> some View {
        content
            .foregroundStyle(LinearGradient(colors: [.white, Color(hex: 0xFFE6F2)], startPoint: .top, endPoint: .bottom))
            .shadow(color: color, radius: 0, x: 0, y: 2)
            .shadow(color: color, radius: 0, x: 1.5, y: 0)
            .shadow(color: color, radius: 0, x: -1.5, y: 0)
            .shadow(color: color, radius: 0, x: 0, y: -1.5)
            .shadow(color: color, radius: 0, x: 0, y: 4)
            .shadow(color: .black.opacity(0.22), radius: 5, y: 6)
    }
}

extension View {
    func candyTitle(_ c: Color = C.berry) -> some View { modifier(CandyTitle(color: c)) }
}

func fmt(_ n: Int) -> String {
    let f = NumberFormatter()
    f.numberStyle = .decimal
    f.groupingSeparator = ","
    return f.string(from: NSNumber(value: n)) ?? "\(n)"
}

func short(_ n: Int) -> String {
    if n >= 1_000_000 { return String(format: n % 1_000_000 == 0 ? "%.0fM" : "%.1fM", Double(n) / 1_000_000) }
    if n >= 10_000 { return String(format: n % 1000 == 0 ? "%.0fK" : "%.1fK", Double(n) / 1000) }
    return fmt(n)
}

// MARK: - Buttons

/// Glossy jelly button with a "3D" base that presses in.
struct JellyButton: ButtonStyle {
    var color: Color = C.pink
    var dark: Color = C.berry
    var wide = false
    var big = false
    func makeBody(configuration: Configuration) -> some View {
        let p = configuration.isPressed
        configuration.label
            .font(F.display(big ? 22 : 17))
            .foregroundStyle(.white)
            .shadow(color: dark.opacity(0.9), radius: 0, y: 2)
            .lineLimit(1).minimumScaleFactor(0.7)
            .padding(.horizontal, big ? 30 : 22).padding(.vertical, big ? 16 : 12)
            .frame(maxWidth: wide ? .infinity : nil)
            .background {
                ZStack {
                    Capsule().fill(color)
                    Capsule().fill(LinearGradient(stops: [.init(color: .white.opacity(0.55), location: 0),
                                                          .init(color: .white.opacity(0.12), location: 0.48),
                                                          .init(color: .clear, location: 0.5)],
                                                  startPoint: .top, endPoint: .bottom)).padding(3)
                    Capsule().strokeBorder(.white.opacity(0.7), lineWidth: 2)
                }
            }
            .offset(y: p ? 4 : 0)
            .background { Capsule().fill(dark).offset(y: 5) }
            .padding(.bottom, 5)
            .shadow(color: dark.opacity(0.35), radius: 8, y: 6)
            .scaleEffect(p ? 0.97 : 1)
            .animation(.spring(duration: 0.2, bounce: 0.5), value: p)
    }
}

struct PressScale: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.93 : 1)
            .animation(.spring(duration: 0.25, bounce: 0.5), value: configuration.isPressed)
    }
}

// MARK: - Coin

struct CoinIcon: View {
    var size: CGFloat = 26
    var body: some View {
        ZStack {
            Circle().fill(C.goldDeep).offset(y: size * 0.06)
            Circle().fill(RadialGradient(colors: [Color(hex: 0xFFF2A8), C.gold, Color(hex: 0xF0A800)],
                                         center: UnitPoint(x: 0.35, y: 0.3), startRadius: 0, endRadius: size * 0.6))
            Circle().strokeBorder(Color(hex: 0xE89A00), lineWidth: size * 0.07).padding(size * 0.14)
            Image(systemName: "star.fill").font(.system(size: size * 0.36, weight: .black)).foregroundStyle(Color(hex: 0xE08E00))
            Ellipse().fill(.white.opacity(0.6)).frame(width: size * 0.32, height: size * 0.16)
                .rotationEffect(.degrees(-30)).offset(x: -size * 0.18, y: -size * 0.24)
        }
        .frame(width: size, height: size)
    }
}

// MARK: - Haptics

enum Haptic {
    static var enabled = true
    static func tap() { guard enabled else { return }; UIImpactFeedbackGenerator(style: .light).impactOccurred() }
    static func soft() { guard enabled else { return }; UIImpactFeedbackGenerator(style: .soft).impactOccurred() }
    static func heavy() { guard enabled else { return }; UIImpactFeedbackGenerator(style: .heavy).impactOccurred() }
    static func success() { guard enabled else { return }; UINotificationFeedbackGenerator().notificationOccurred(.success) }
}

// MARK: - Sound (synthesized, no files)

final class Sound {
    static let shared = Sound()
    enum Fx { case click, coin, pop, win, bigWin, whoosh, build, tick }

    var enabled = true
    private let engine = AVAudioEngine()
    private var players: [AVAudioPlayerNode] = []
    private var next = 0
    private let format = AVAudioFormat(standardFormatWithSampleRate: 44100, channels: 1)!
    private var buffers: [Fx: AVAudioPCMBuffer] = [:]
    private var ready = false

    private init() {
        try? AVAudioSession.sharedInstance().setCategory(.ambient, options: [.mixWithOthers])
        try? AVAudioSession.sharedInstance().setActive(true)
        for _ in 0..<10 {
            let p = AVAudioPlayerNode()
            engine.attach(p); engine.connect(p, to: engine.mainMixerNode, format: format)
            players.append(p)
        }
        engine.mainMixerNode.outputVolume = 0.85
        build()
        do { try engine.start(); ready = true } catch { ready = false }
        players.forEach { $0.play() }
    }

    private func make(_ dur: Double, _ f: (Double) -> Double) -> AVAudioPCMBuffer {
        let n = AVAudioFrameCount(dur * 44100)
        let b = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: n)!
        b.frameLength = n
        let p = b.floatChannelData![0]
        for i in 0..<Int(n) { p[i] = Float(f(Double(i) / 44100)) }
        return b
    }

    /// Bright marimba-like tone.
    private func bell(_ f: Double, _ t: Double, decay: Double = 9) -> Double {
        guard t >= 0 else { return 0 }
        return (sin(2 * .pi * f * t) + 0.35 * sin(2 * .pi * f * 4 * t) * exp(-t * 30)) * exp(-t * decay) * min(1, t * 400)
    }

    private func build() {
        buffers[.click] = make(0.06) { t in sin(2 * .pi * 900 * t) * exp(-t * 90) * 0.18 }
        buffers[.tick] = make(0.04) { t in sin(2 * .pi * 1400 * t) * exp(-t * 120) * 0.1 }
        buffers[.coin] = make(0.22) { t in (self.bell(1975, t, decay: 18) + self.bell(2637, t - 0.05, decay: 18)) * 0.13 }
        buffers[.pop] = make(0.14) { t in
            let f = 380 + 900 * exp(-t * 30)
            return sin(2 * .pi * f * t) * exp(-t * 28) * 0.3
        }
        var lp = 0.0
        buffers[.whoosh] = make(0.45) { t in
            let n = Double.random(in: -1...1)
            let k = 0.02 + 0.2 * sin(.pi * min(1, t / 0.45))
            lp += (n - lp) * k
            return lp * sin(.pi * min(1, t / 0.45)) * 0.6
        }
        let notes = [523.25, 659.25, 783.99, 1046.5]
        buffers[.win] = make(0.9) { t in
            notes.enumerated().reduce(0.0) { $0 + self.bell($1.element, t - Double($1.offset) * 0.08) } * 0.12
        }
        let big = [523.25, 659.25, 783.99, 1046.5, 1318.5, 1568.0, 2093.0]
        buffers[.bigWin] = make(1.8) { t in
            big.enumerated().reduce(0.0) { $0 + self.bell($1.element, t - Double($1.offset) * 0.1, decay: 4) } * 0.1
        }
        var lp2 = 0.0
        buffers[.build] = make(0.7) { t in
            let n = Double.random(in: -1...1)
            lp2 += (n - lp2) * 0.05
            let thump = sin(2 * .pi * 90 * t) * exp(-t * 10) * 0.4
            return thump + lp2 * exp(-t * 6) * 1.2 + self.bell(1318.5, t - 0.25, decay: 5) * 0.12 + self.bell(1975, t - 0.33, decay: 5) * 0.1
        }
    }

    func play(_ fx: Fx) {
        guard enabled, ready, let b = buffers[fx] else { return }
        if !engine.isRunning { try? engine.start(); players.forEach { $0.play() } }
        let p = players[next]
        next = (next + 1) % players.count
        p.scheduleBuffer(b, at: nil, options: [.interrupts])
        if !p.isPlaying { p.play() }
    }
}

// MARK: - Sky background

struct Cloud: Shape {
    func path(in r: CGRect) -> Path {
        var p = Path()
        let w = r.width, h = r.height
        p.addEllipse(in: CGRect(x: r.minX, y: r.minY + h * 0.35, width: w * 0.45, height: h * 0.65))
        p.addEllipse(in: CGRect(x: r.minX + w * 0.2, y: r.minY, width: w * 0.5, height: h * 0.9))
        p.addEllipse(in: CGRect(x: r.minX + w * 0.5, y: r.minY + h * 0.2, width: w * 0.5, height: h * 0.8))
        p.addRoundedRect(in: CGRect(x: r.minX + w * 0.1, y: r.minY + h * 0.55, width: w * 0.85, height: h * 0.45), cornerSize: CGSize(width: h * 0.22, height: h * 0.22))
        return p
    }
}

/// Pastel sky with drifting clouds and twinkles.
struct CandySky: View {
    var top = Color(hex: 0xFFB6D9)
    var bottom = Color(hex: 0xFFE7C7)
    var body: some View {
        ZStack {
            LinearGradient(colors: [top, Color(hex: 0xFFD0E4), bottom], startPoint: .top, endPoint: .bottom)
            TimelineView(.animation(minimumInterval: 1 / 30)) { tl in
                let t = tl.date.timeIntervalSinceReferenceDate
                Canvas { ctx, size in
                    let clouds: [(CGFloat, CGFloat, CGFloat, Double)] = [(0.1, 0.12, 120, 9), (0.6, 0.22, 90, 13), (0.3, 0.42, 140, 11), (0.8, 0.55, 100, 15), (0.05, 0.7, 80, 10)]
                    for (i, c) in clouds.enumerated() {
                        let span = size.width + c.2 * 2
                        let x = (c.0 * size.width + CGFloat(t / c.3) * 10).truncatingRemainder(dividingBy: span) - c.2
                        let rect = CGRect(x: x, y: c.1 * size.height, width: c.2, height: c.2 * 0.5)
                        ctx.fill(Cloud().path(in: rect), with: .color(.white.opacity(i % 2 == 0 ? 0.75 : 0.55)))
                    }
                    for i in 0..<26 {
                        let fx = CGFloat((i * 73) % 100) / 100, fy = CGFloat((i * 37 + 11) % 100) / 100
                        let a = 0.5 + 0.5 * sin(t * 2 + Double(i))
                        let r = 1.5 + CGFloat(i % 3)
                        let pt = CGPoint(x: fx * size.width, y: fy * size.height)
                        var star = Path()
                        star.move(to: CGPoint(x: pt.x, y: pt.y - r * 2)); star.addLine(to: CGPoint(x: pt.x + r * 0.5, y: pt.y - r * 0.5))
                        star.addLine(to: CGPoint(x: pt.x + r * 2, y: pt.y)); star.addLine(to: CGPoint(x: pt.x + r * 0.5, y: pt.y + r * 0.5))
                        star.addLine(to: CGPoint(x: pt.x, y: pt.y + r * 2)); star.addLine(to: CGPoint(x: pt.x - r * 0.5, y: pt.y + r * 0.5))
                        star.addLine(to: CGPoint(x: pt.x - r * 2, y: pt.y)); star.addLine(to: CGPoint(x: pt.x - r * 0.5, y: pt.y - r * 0.5))
                        star.closeSubpath()
                        ctx.fill(star, with: .color(.white.opacity(a * 0.9)))
                    }
                }
            }
        }
        .ignoresSafeArea()
    }
}

// MARK: - Confetti

struct Confetti: View {
    var start: Date
    var count = 70
    var body: some View {
        TimelineView(.animation) { tl in
            let t = tl.date.timeIntervalSince(start)
            Canvas { ctx, size in
                let colors: [Color] = [C.pink, C.mint, C.lemon, C.grape, C.sky, C.orange]
                for i in 0..<count {
                    let seed = Double(i) * 12.9898
                    let rx = (sin(seed) * 43758.5453).truncatingRemainder(dividingBy: 1)
                    let fx = abs(rx)
                    let speed = 180 + Double(i % 7) * 40
                    let delay = Double(i % 10) * 0.08
                    let tt = max(0, t - delay)
                    let y = -30 + tt * speed
                    guard y < Double(size.height) + 30 else { continue }
                    let x = fx * Double(size.width) + sin(tt * 3 + seed) * 30
                    var c = ctx
                    c.translateBy(x: x, y: y)
                    c.rotate(by: .radians(tt * (4 + Double(i % 5))))
                    let w: CGFloat = i % 3 == 0 ? 8 : 6, h: CGFloat = i % 3 == 0 ? 8 : 12
                    let rect = CGRect(x: -w / 2, y: -h / 2, width: w, height: h)
                    c.fill(i % 3 == 0 ? Path(ellipseIn: rect) : Path(roundedRect: rect, cornerRadius: 2), with: .color(colors[i % colors.count]))
                }
            }
        }
        .allowsHitTesting(false)
    }
}
