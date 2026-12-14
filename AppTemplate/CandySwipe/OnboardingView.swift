import SwiftUI

struct OnboardingView: View {
    @Environment(Store.self) private var store
    @State private var page = 0

    private let pages: [(String, String)] = [
        ("Welcome to\nCandy Swipe Casino", "The sweetest casino town ever. Spin candy slots, win coins and have fun."),
        ("Swipe to Spin", "Just swipe down on the reels. A fast swipe gives a turbo spin. Line up candies to win."),
        ("Build Your Sweet City", "Spend your winnings on new buildings. Every casino you build makes your town brighter."),
        ("Unlock New Casinos", "Level up to open the Gummy Club, the Chocolate Factory and the Sugar Crown Grand.")
    ]

    var body: some View {
        ZStack {
            CandySky()
            VStack(spacing: 0) {
                HStack {
                    Spacer()
                    if page < 3 {
                        Button("Skip") { finish() }
                            .font(F.bold(16)).foregroundStyle(C.berry)
                            .padding(.horizontal, 16).padding(.vertical, 8)
                            .background(Capsule().fill(.white.opacity(0.8)))
                    }
                }
                .frame(height: 44)
                .padding(.horizontal, 20)

                TabView(selection: $page) {
                    ForEach(0..<4, id: \.self) { i in
                        VStack(spacing: 18) {
                            GeometryReader { space in
                                let side = min(space.size.width, space.size.height)
                                Group {
                                    switch i {
                                    case 0: LogoArt(active: page == 0)
                                    case 1: MiniSlotArt(active: page == 1)
                                    case 2: CityBuildArt(active: page == 2)
                                    default: UnlockArt(active: page == 3)
                                    }
                                }
                                .frame(width: 380, height: 380)
                                .scaleEffect(side / 380)
                                .position(x: space.size.width / 2, y: space.size.height / 2)
                            }
                            .frame(maxHeight: 380)
                            Text(pages[i].0)
                                .font(F.display(i == 0 ? 32 : 36)).candyTitle()
                                .multilineTextAlignment(.center)
                                .lineLimit(2).minimumScaleFactor(0.7)
                                .fixedSize(horizontal: false, vertical: true)
                            Text(pages[i].1)
                                .font(F.body(17, .semibold)).foregroundStyle(C.ink.opacity(0.8))
                                .multilineTextAlignment(.center)
                                .padding(.horizontal, 28)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        .padding(.vertical, 18)
                        .tag(i)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))

                HStack(spacing: 8) {
                    ForEach(0..<4, id: \.self) { i in
                        Capsule().fill(i == page ? C.berry : .white)
                            .frame(width: i == page ? 28 : 10, height: 10)
                            .overlay(Capsule().strokeBorder(C.berry.opacity(0.4), lineWidth: 1))
                    }
                }
                .animation(.spring(duration: 0.35, bounce: 0.5), value: page)
                .padding(.bottom, 16)

                Button(page < 3 ? "NEXT" : "START PLAYING") {
                    Sound.shared.play(.click); Haptic.tap()
                    if page < 3 { withAnimation(.spring(duration: 0.5)) { page += 1 } } else { finish() }
                }
                .buttonStyle(JellyButton(color: page < 3 ? C.pink : C.mint, dark: page < 3 ? C.berry : C.mintDeep, wide: true, big: true))
                .padding(.horizontal, 28)

                Text("Virtual coins only. No real money, no prizes.")
                    .font(F.body(12, .medium)).foregroundStyle(C.ink.opacity(0.55))
                    .padding(.top, 10).padding(.bottom, 6)
            }
        }
    }

    private func finish() {
        Sound.shared.play(.build)
        store.s.onboarded = true
        store.go(.city)
    }
}

// MARK: - 1. Logo with candy rain

struct LogoArt: View {
    var active = true
    @State private var start = Date()
    var body: some View {
        TimelineView(.animation) { tl in
            let t = tl.date.timeIntervalSince(start)
            ZStack {
                Canvas { ctx, size in
                    for i in 0..<18 {
                        guard let sym = ctx.resolveSymbol(id: i % 8) else { continue }
                        let speed = 50 + Double((i * 37) % 40)
                        let y = (Double((i * 71) % 300) + t * speed).truncatingRemainder(dividingBy: Double(size.height) + 80) - 40
                        let x = Double((i * 53) % 100) / 100 * Double(size.width) + sin(t + Double(i)) * 12
                        var c = ctx
                        c.translateBy(x: x, y: y)
                        c.rotate(by: .radians(t * (i % 2 == 0 ? 0.8 : -0.6) + Double(i)))
                        c.opacity = 0.55
                        c.draw(sym, at: .zero)
                    }
                } symbols: {
                    ForEach(Candy.allCases) { c in CandyView(candy: c).frame(width: 40, height: 40).tag(c.rawValue) }
                }
                .mask(LinearGradient(stops: [.init(color: .clear, location: 0), .init(color: .black, location: 0.12),
                                             .init(color: .black, location: 0.85), .init(color: .clear, location: 1)], startPoint: .top, endPoint: .bottom))

                Rays(color: .white, count: 16)
                    .frame(width: 380, height: 380)
                    .rotationEffect(.degrees(t * 12))
                    .opacity(0.7)

                VStack(spacing: 2) {
                    HStack(spacing: 0) {
                        ForEach(Array("Candy".enumerated()), id: \.offset) { i, ch in
                            Text(String(ch)).font(F.display(66)).candyTitle(C.berry)
                                .offset(y: sin(t * 4 + Double(i) * 0.7) * 6)
                                .rotationEffect(.degrees(sin(t * 3 + Double(i)) * 4))
                        }
                    }
                    HStack(spacing: 0) {
                        ForEach(Array("Swipe".enumerated()), id: \.offset) { i, ch in
                            Text(String(ch)).font(F.display(66)).candyTitle(C.grapeDeep)
                                .offset(y: sin(t * 4 + Double(i) * 0.7 + 2) * 6)
                                .rotationEffect(.degrees(sin(t * 3 + Double(i) + 1) * 4))
                        }
                    }
                    Text("CASINO")
                        .font(F.display(24)).tracking(8).foregroundStyle(C.chocoDark)
                        .padding(.horizontal, 26).padding(.vertical, 8)
                        .background(Capsule().fill(LinearGradient(colors: [Color(hex: 0xFFF1A8), C.gold], startPoint: .top, endPoint: .bottom)))
                        .overlay(Capsule().strokeBorder(.white, lineWidth: 3))
                        .overlay(MarqueeBulbs().padding(-4).opacity(0.9))
                        .shadow(color: C.goldDeep.opacity(0.5), radius: 8, y: 4)
                        .padding(.top, 6)
                }
                .scaleEffect(min(1, t * 3) * (1 + 0.02 * sin(t * 2)))

                HStack {
                    CandyView(candy: .lolly).frame(width: 70, height: 70).rotationEffect(.degrees(-20 + sin(t * 2) * 8))
                    Spacer()
                    CandyView(candy: .cupcake).frame(width: 70, height: 70).rotationEffect(.degrees(15 + sin(t * 2 + 1) * 8))
                }
                .padding(.horizontal, 18)
                .offset(y: 140)
            }
        }
        .onChange(of: active, initial: true) { if active { start = Date() } }
    }
}

// MARK: - 2. Swipe to spin demo

struct MiniSlotArt: View {
    var active = true
    @State private var start = Date()
    private let final: [[Candy]] = [[.donut, .bear, .heart], [.lolly, .bear, .wrap], [.cupcake, .bear, .bean]]
    private let reel: [Candy] = [.heart, .wrap, .donut, .bean, .lolly, .bear, .cupcake, .wild]

    var body: some View {
        TimelineView(.animation) { tl in
            let t = tl.date.timeIntervalSince(start)
            let cy = t.truncatingRemainder(dividingBy: 3.8)
            ZStack {
                VStack(spacing: 0) {
                    Text("Gummy Bear Party").font(F.display(18)).foregroundStyle(.white)
                        .padding(.horizontal, 16).padding(.vertical, 6)
                        .background(Capsule().fill(C.berry)).overlay(Capsule().strokeBorder(.white, lineWidth: 2))
                        .offset(y: 14).zIndex(1)
                    Canvas { ctx, size in drawReels(ctx, size, cy) } symbols: {
                        ForEach(Candy.allCases) { c in CandyView(candy: c).frame(width: 64, height: 64).tag(c.rawValue) }
                        CoinIcon(size: 30).tag(100)
                    }
                    .frame(width: 252, height: 240)
                    .padding(12)
                    .background(RoundedRectangle(cornerRadius: 18).fill(.white))
                    .padding(14)
                    .background {
                        ZStack {
                            RoundedRectangle(cornerRadius: 30).fill(C.grapeDeep).offset(y: 6)
                            RoundedRectangle(cornerRadius: 30).fill(LinearGradient(colors: [C.grape, C.grapeDeep], startPoint: .top, endPoint: .bottom))
                            RoundedRectangle(cornerRadius: 30).strokeBorder(.white.opacity(0.8), lineWidth: 3)
                            MarqueeBulbs().padding(5)
                        }
                    }
                }
                // swiping hand
                if cy < 0.75 {
                    let k = cy / 0.75
                    Image(systemName: "hand.point.up.left.fill")
                        .font(.system(size: 56)).foregroundStyle(.white)
                        .shadow(color: .black.opacity(0.3), radius: 4, y: 3)
                        .offset(x: 40, y: -90 + k * 170)
                        .opacity(k < 0.8 ? 1 : (1 - k) * 5)
                    Image(systemName: "chevron.down")
                        .font(.system(size: 30, weight: .black)).foregroundStyle(.white.opacity(0.9))
                        .offset(x: -50, y: -40 + k * 60)
                        .opacity(1 - k)
                }
                if cy > 2.2 {
                    Text("+2,500").font(F.display(34)).candyTitle(C.mintDeep)
                        .offset(y: -150 - min(1, (cy - 2.2) * 2) * 20)
                        .scaleEffect(min(1, (cy - 2.2) * 4))
                }
            }
        }
        .onChange(of: active, initial: true) { if active { start = Date() } }
    }

    private func drawReels(_ ctx: GraphicsContext, _ size: CGSize, _ cy: Double) {
        let gap: CGFloat = 6
        let w = (size.width - gap * 2) / 3
        let h = size.height / 3
        for col in 0..<3 {
            let x0 = CGFloat(col) * (w + gap)
            let colRect = CGRect(x: x0, y: 0, width: w, height: size.height)
            ctx.fill(Path(roundedRect: colRect, cornerRadius: 12), with: .linearGradient(Gradient(colors: [Color(hex: 0xFFF0F6), .white, Color(hex: 0xFFF0F6)]), startPoint: .zero, endPoint: CGPoint(x: 0, y: size.height)))
            var c = ctx
            c.clip(to: Path(roundedRect: colRect, cornerRadius: 12))
            let stop = 1.35 + Double(col) * 0.3
            if cy > 0.7 && cy < stop {
                let off = CGFloat((cy - 0.7) * 1400).truncatingRemainder(dividingBy: h * CGFloat(reel.count))
                for k in -1..<(reel.count + 1) {
                    let y = CGFloat(k) * h + off - h * CGFloat(reel.count) + h / 2
                    for yy in [y, y + h * CGFloat(reel.count)] where yy > -h && yy < size.height + h {
                        if let s = c.resolveSymbol(id: reel[(k + reel.count) % reel.count].rawValue) {
                            var cc = c
                            cc.addFilter(.blur(radius: 2))
                            cc.draw(s, at: CGPoint(x: x0 + w / 2, y: yy))
                        }
                    }
                }
            } else {
                let since = cy - stop
                let bounce = cy > stop ? CGFloat(exp(-since * 9) * sin(since * 30) * 10) : 0
                for row in 0..<3 {
                    let center = CGPoint(x: x0 + w / 2, y: CGFloat(row) * h + h / 2 + bounce)
                    if row == 1 && cy > 2.2 {
                        let pulse = 1 + 0.08 * sin(cy * 14)
                        c.fill(Path(roundedRect: CGRect(x: x0 + 4, y: h + 4, width: w - 8, height: h - 8), cornerRadius: 12), with: .color(C.orange.opacity(0.3)))
                        c.stroke(Path(roundedRect: CGRect(x: x0 + 4, y: h + 4, width: w - 8, height: h - 8), cornerRadius: 12), with: .color(C.orange), lineWidth: 3)
                        if let s = c.resolveSymbol(id: final[col][row].rawValue) {
                            var cc = c
                            cc.translateBy(x: center.x, y: center.y); cc.scaleBy(x: pulse, y: pulse)
                            cc.draw(s, at: .zero)
                        }
                    } else if let s = c.resolveSymbol(id: final[col][row].rawValue) {
                        c.draw(s, at: center)
                    }
                }
            }
        }
        if cy > 2.2 {
            var line = Path()
            line.move(to: CGPoint(x: w / 2, y: h * 1.5)); line.addLine(to: CGPoint(x: size.width - w / 2, y: h * 1.5))
            ctx.stroke(line, with: .color(.white), style: StrokeStyle(lineWidth: 9, lineCap: .round))
            ctx.stroke(line, with: .color(C.pink), style: StrokeStyle(lineWidth: 5, lineCap: .round))
            if let coin = ctx.resolveSymbol(id: 100) {
                let k = cy - 2.2
                for i in 0..<10 {
                    let a = Double(i) / 10 * 2 * .pi
                    let d = k * 160
                    let p = CGPoint(x: size.width / 2 + CGFloat(cos(a) * d), y: h * 1.5 + CGFloat(sin(a) * d * 0.7 + k * k * 120))
                    var cc = ctx
                    cc.opacity = max(0, 1 - k / 1.5)
                    cc.draw(coin, at: p)
                }
            }
        }
    }
}

// MARK: - 3. City being built

struct CityBuildArt: View {
    var active = true
    @State private var start = Date()
    private let items: [(BuildingStyle?, CGFloat, CGFloat, CGFloat)] = [
        (.stand, -92, 90, 116), (nil, 92, 88, 104), (.club, -95, -12, 128), (.factory, 95, -22, 136), (.palace, 0, -72, 146)
    ]

    var body: some View {
        TimelineView(.animation) { tl in
            let t = tl.date.timeIntervalSince(start)
            ZStack {
                Ellipse()
                    .fill(LinearGradient(colors: [C.grass, C.grassDeep], startPoint: .top, endPoint: .bottom))
                    .frame(width: 360, height: 250)
                    .overlay(Ellipse().strokeBorder(.white, lineWidth: 4))
                    .offset(y: 30)
                Path { p in
                    p.move(to: CGPoint(x: 180, y: 300)); p.addQuadCurve(to: CGPoint(x: 160, y: 150), control: CGPoint(x: 230, y: 220))
                    p.addQuadCurve(to: CGPoint(x: 200, y: 40), control: CGPoint(x: 100, y: 90))
                }
                .stroke(Color(hex: 0xFFF1DE), style: StrokeStyle(lineWidth: 26, lineCap: .round))
                .frame(width: 360, height: 320)
                .offset(y: 30)
                .mask(Ellipse().frame(width: 360, height: 250).offset(y: 30))

                ForEach(Array(items.enumerated()), id: \.offset) { i, it in
                    let at = 0.3 + Double(i) * 0.55
                    let k = spring(t - at)
                    ZStack {
                        if t > at && t < at + 0.8 {
                            Puffs(k: (t - at) / 0.8).frame(width: it.3 * 1.4, height: it.3 * 0.6).offset(y: it.3 * 0.35)
                        }
                        BuildingArt(style: it.0).frame(width: it.3, height: it.3)
                            .scaleEffect(x: max(0.01, k), y: max(0.01, k), anchor: .bottom)
                            .opacity(t > at ? 1 : 0)
                    }
                    .offset(x: it.1, y: it.2)
                    .zIndex(100 + Double(it.2))
                }

                // hammer
                let hi = min(items.count - 1, max(0, Int((t - 0.1) / 0.55)))
                if t < 0.3 + Double(items.count) * 0.55 {
                    Image(systemName: "hammer.fill")
                        .font(.system(size: 40, weight: .bold)).foregroundStyle(C.chocoDark)
                        .rotationEffect(.degrees(-30 + sin(t * 18) * 30), anchor: .bottomTrailing)
                        .offset(x: items[hi].1 + 50, y: items[hi].2 - 40)
                }
                Text("+1 Casino!").font(F.display(22)).candyTitle(C.mintDeep)
                    .offset(y: -178)
                    .opacity(t > 2.8 ? min(1, (t - 2.8) * 3) : 0)
                    .scaleEffect(t > 2.8 ? spring(t - 2.8) : 0.1)
            }
        }
        .onChange(of: active, initial: true) { if active { start = Date() } }
    }

    private func spring(_ x: Double) -> CGFloat {
        guard x > 0 else { return 0 }
        return CGFloat(1 - exp(-6 * x) * cos(11 * x))
    }
}

struct Puffs: View {
    let k: Double
    var body: some View {
        Canvas { ctx, size in
            for i in 0..<7 {
                let a = Double(i) / 6 * .pi
                let d = k * Double(size.width) * 0.45
                let r = (1 - k) * 18 + 4
                let p = CGPoint(x: size.width / 2 + CGFloat(cos(a) * d) * (i % 2 == 0 ? 1 : -1), y: size.height * 0.7 - CGFloat(sin(a) * d * 0.4))
                ctx.fill(Path(ellipseIn: CGRect(x: p.x - r, y: p.y - r, width: r * 2, height: r * 2)), with: .color(.white.opacity(0.9 * (1 - k))))
            }
        }
    }
}

// MARK: - 4. Unlock new casinos

struct UnlockArt: View {
    var active = true
    @State private var start = Date()
    private let thumbs: [(BuildingStyle, Color)] = [(.club, C.grape), (.factory, C.choco), (.saloon, C.caramel)]

    var body: some View {
        TimelineView(.animation) { tl in
            let t = tl.date.timeIntervalSince(start)
            ZStack {
                Rays(color: C.lemon, count: 18).frame(width: 440, height: 440).rotationEffect(.degrees(t * 15)).offset(y: -40)
                Canvas { ctx, size in
                    guard let coin = ctx.resolveSymbol(id: 0) else { return }
                    for i in 0..<22 {
                        let speed = 90 + Double((i * 29) % 60)
                        let y = (Double((i * 83) % 400) + t * speed).truncatingRemainder(dividingBy: Double(size.height) + 60) - 30
                        let x = Double((i * 41) % 100) / 100 * Double(size.width)
                        var c = ctx
                        c.translateBy(x: x, y: y)
                        c.scaleBy(x: CGFloat(abs(cos(t * 3 + Double(i)))) * 0.8 + 0.2, y: 1)
                        c.draw(coin, at: .zero)
                    }
                } symbols: { CoinIcon(size: 24).tag(0) }
                .mask(LinearGradient(stops: [.init(color: .clear, location: 0), .init(color: .black, location: 0.12),
                                             .init(color: .black, location: 0.85), .init(color: .clear, location: 1)], startPoint: .top, endPoint: .bottom))

                VStack(spacing: 0) {
                    BuildingArt(style: .grand).frame(width: 250, height: 250)
                        .scaleEffect(1 + 0.03 * sin(t * 2))
                    HStack(spacing: 14) {
                        ForEach(Array(thumbs.enumerated()), id: \.offset) { i, th in
                            let open = t > 0.8 + Double(i) * 0.7
                            ZStack {
                                Circle().fill(.white).frame(width: 84, height: 84)
                                    .overlay(Circle().strokeBorder(th.1, lineWidth: 4))
                                BuildingArt(style: th.0).frame(width: 74, height: 74)
                                    .saturation(open ? 1 : 0).opacity(open ? 1 : 0.4)
                                if !open {
                                    Image(systemName: "lock.fill").font(.system(size: 24, weight: .black)).foregroundStyle(C.grapeDeep)
                                } else {
                                    Image(systemName: "lock.open.fill").font(.system(size: 18, weight: .black)).foregroundStyle(.white)
                                        .padding(6).background(Circle().fill(C.mint))
                                        .offset(x: 30, y: -30)
                                        .scaleEffect(min(1.0, (t - 0.8 - Double(i) * 0.7) * 4))
                                }
                            }
                            .scaleEffect(open ? 1 + 0.06 * max(0, 1 - (t - 0.8 - Double(i) * 0.7) * 2) : 1)
                        }
                    }
                    .offset(y: -10)
                }
            }
        }
        .onChange(of: active, initial: true) { if active { start = Date() } }
    }
}
