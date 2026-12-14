import SwiftUI

struct CityView: View {
    @Environment(Store.self) private var store

    static let mapHeight: CGFloat = 2050

    var body: some View {
        GeometryReader { g in
            ZStack(alignment: .top) {
                ScrollView(.vertical, showsIndicators: false) {
                    CityMap(width: g.size.width)
                        .padding(.bottom, 70)
                }
                .defaultScrollAnchor(.bottom)
                .ignoresSafeArea()

                LinearGradient(colors: [store.mapTheme.fade.opacity(0.95), store.mapTheme.fade.opacity(0)], startPoint: .top, endPoint: .bottom)
                    .frame(height: g.safeAreaInsets.top + 80)
                    .ignoresSafeArea()
                    .allowsHitTesting(false)

                HStack(spacing: 8) {
                    LevelBadge()
                    Spacer(minLength: 4)
                    CoinPill()
                    GiftButton()
                }
                .padding(.horizontal, 12)
                .padding(.top, 4)
            }
            .overlay {
                if let id = store.selected {
                    BuildingSheet(def: BuildingDef.all[id]).transition(.opacity)
                }
            }
        }
        .background(store.mapTheme.base)
    }
}

// MARK: - Map

struct CityMap: View {
    @Environment(Store.self) private var store
    let width: CGFloat
    var h: CGFloat { CityView.mapHeight }

    var doors: [CGPoint] {
        BuildingDef.ordered.map { CGPoint(x: $0.x * width, y: $0.y + 74) }
    }

    var body: some View {
        ZStack(alignment: .topLeading) {
            let theme = store.mapTheme
            Canvas { ctx, size in drawGround(ctx, size, theme) }
                .frame(width: width, height: h)
                .id(theme.id)

            ForEach(DecorDef.all) { d in
                DecorPlot(def: d).position(x: d.x * width, y: d.y)
            }

            ForEach(BuildingDef.all) { b in
                Text(b.district.uppercased())
                    .font(F.bold(11)).tracking(1).foregroundStyle(b.dark)
                    .padding(.horizontal, 10).padding(.vertical, 4)
                    .background(Capsule().fill(.white.opacity(0.85)))
                    .overlay(Capsule().strokeBorder(b.color.opacity(0.7), lineWidth: 1.5))
                    .position(x: b.x * width, y: b.style == .hall ? b.y + 162 : b.y - 100)
            }

            BankPlot()
                .position(x: 0.74 * width, y: 1855)

            ForEach(BuildingDef.all) { b in
                PlotView(def: b)
                    .position(x: b.x * width, y: b.y)
            }
        }
        .frame(width: width, height: h)
    }

    private func drawGround(_ ctx: GraphicsContext, _ size: CGSize, _ theme: MapTheme) {
        let w = size.width
        ctx.fill(Path(CGRect(origin: .zero, size: size)), with: .linearGradient(
            Gradient(stops: zip(theme.stops, [0, 0.2, 0.42, 0.75, 1]).map { .init(color: $0, location: $1) }),
            startPoint: .zero, endPoint: CGPoint(x: 0, y: size.height)))
        theme.drawFX(ctx, size)
        // clouds in the high district
        for (i, c) in [(0.08, 60.0, 130.0), (0.62, 320.0, 110.0), (0.02, 380.0, 90.0), (0.7, 20.0, 120.0), (0.4, 560.0, 100.0)].enumerated() {
            let rect = CGRect(x: c.0 * w, y: c.1, width: c.2, height: c.2 * 0.5)
            ctx.fill(Cloud().path(in: rect), with: .color(.white.opacity((i % 2 == 0 ? 0.8 : 0.6) * (theme.dark ? 0.25 : 1))))
        }
        // grass patches
        for i in 0..<40 {
            let x = CGFloat((i * 97) % 100) / 100 * w
            let y = 640 + CGFloat((i * 53) % 113) / 113 * (size.height - 660)
            ctx.fill(Path(ellipseIn: CGRect(x: x, y: y, width: 26, height: 10)), with: .color(theme.patch.opacity(0.35)))
        }
        // chocolate river
        let ry: CGFloat = 1160
        var river = Path()
        river.move(to: CGPoint(x: -10, y: ry))
        river.addCurve(to: CGPoint(x: w + 10, y: ry - 10), control1: CGPoint(x: w * 0.3, y: ry - 50), control2: CGPoint(x: w * 0.6, y: ry + 50))
        river.addLine(to: CGPoint(x: w + 10, y: ry + 50))
        river.addCurve(to: CGPoint(x: -10, y: ry + 56), control1: CGPoint(x: w * 0.6, y: ry + 104), control2: CGPoint(x: w * 0.3, y: ry + 6))
        river.closeSubpath()
        ctx.fill(river, with: .linearGradient(Gradient(colors: [Color(hex: 0x9A5A3C), C.choco, Color(hex: 0x5E301F)]), startPoint: CGPoint(x: 0, y: ry - 30), endPoint: CGPoint(x: 0, y: ry + 90)))
        ctx.stroke(river, with: .color(Color(hex: 0xFFE0C2)), lineWidth: 5)
        for i in 0..<7 {
            let x = CGFloat(i) / 7 * w + 14
            let y = ry + 20 + CGFloat(i % 3) * 8 + (x / w - 0.5) * -20
            ctx.stroke(Path { p in p.move(to: CGPoint(x: x, y: y)); p.addQuadCurve(to: CGPoint(x: x + 24, y: y), control: CGPoint(x: x + 12, y: y - 6)) },
                       with: .color(.white.opacity(0.35)), style: StrokeStyle(lineWidth: 2.5, lineCap: .round))
        }
        // road
        var road = Path()
        let pts = [CGPoint(x: w * 0.5, y: size.height + 20)] + doors + [CGPoint(x: w * 0.5, y: 60)]
        road.move(to: pts[0])
        for i in 1..<pts.count {
            let a = pts[i - 1], b = pts[i]
            let mid = CGPoint(x: (a.x + b.x) / 2, y: (a.y + b.y) / 2)
            road.addQuadCurve(to: mid, control: CGPoint(x: a.x, y: mid.y))
            road.addQuadCurve(to: b, control: CGPoint(x: b.x, y: mid.y))
        }
        ctx.stroke(road, with: .color(C.caramel), style: StrokeStyle(lineWidth: 42, lineCap: .round, lineJoin: .round))
        ctx.stroke(road, with: .color(Color(hex: 0xFFF1DE)), style: StrokeStyle(lineWidth: 34, lineCap: .round, lineJoin: .round))
        ctx.stroke(road, with: .color(C.pink.opacity(0.8)), style: StrokeStyle(lineWidth: 4, lineCap: .round, dash: [14, 14]))
        // wafer bridge over the river
        var bridge = ctx
        bridge.clip(to: Path(CGRect(x: 0, y: ry - 34, width: w, height: 130)).intersection(river.strokedPath(StrokeStyle(lineWidth: 30)).union(river)))
        bridge.stroke(road, with: .color(Color(hex: 0xB8702E)), style: StrokeStyle(lineWidth: 50, lineCap: .butt))
        bridge.stroke(road, with: .color(Color(hex: 0xF2C27A)), style: StrokeStyle(lineWidth: 40, lineCap: .butt))
        bridge.stroke(road, with: .color(Color(hex: 0xD9984A)), style: StrokeStyle(lineWidth: 40, lineCap: .butt, dash: [3, 9]))
        // decorations: lollipop trees and gumdrops opposite each building
        // keep trees clear of buildings, decor spots and the bank
        var busy: [CGPoint] = BuildingDef.all.map { CGPoint(x: $0.x * w, y: $0.y) } + DecorDef.all.map { CGPoint(x: $0.x * w, y: $0.y) }
        busy.append(CGPoint(x: 0.74 * w, y: 1855))
        var trees: [(CGFloat, CGFloat, Candy)] = []
        var k = 0
        for y in stride(from: CGFloat(140), through: size.height - 60, by: 150) {
            for x in [CGFloat(0.07), 0.93] {
                k += 1
                let p = CGPoint(x: x * w, y: y + CGFloat((k * 37) % 50))
                if abs(p.y - ry - 20) < 70 { continue }
                if busy.contains(where: { abs($0.x - p.x) < 110 && abs($0.y - p.y) < 115 }) { continue }
                if x == 0.5 && k % 2 == 0 { continue }
                trees.append((x, p.y, k % 5 == 0 ? .heart : (k % 7 == 0 ? .wrap : .lolly)))
            }
        }
        for tr in trees {
            let p = CGPoint(x: tr.0 * w, y: tr.1)
            ctx.fill(Path(ellipseIn: CGRect(x: p.x - 16, y: p.y + 18, width: 32, height: 8)), with: .color(.black.opacity(0.1)))
            BuildingPainter.candy(ctx, tr.2, p, tr.2 == .lolly ? 50 : 34)
        }
        // gumdrop bushes
        let colors = [C.pink, C.mint, C.lemon, C.grape, C.sky]
        for i in 0..<16 {
            let x = CGFloat((i * 61 + 7) % 100) / 100 * w
            let y = 640 + CGFloat((i * 89) % 97) / 97 * (size.height - 700)
            var gd = Path()
            gd.addArc(center: CGPoint(x: x, y: y), radius: 9, startAngle: .degrees(180), endAngle: .degrees(0), clockwise: false)
            gd.closeSubpath()
            ctx.fill(gd, with: .color(colors[i % colors.count]))
            ctx.fill(Path(ellipseIn: CGRect(x: x - 5, y: y - 7, width: 4, height: 3)), with: .color(.white.opacity(0.7)))
        }
    }
}

// MARK: - Plot

struct PlotView: View {
    @Environment(Store.self) private var store
    let def: BuildingDef

    var body: some View {
        let lvl = store.level(of: def.id)
        let pop = store.justBuilt == def.id
        VStack(spacing: -8) {
            ZStack {
                if lvl > 0 {
                    ZStack {
                        if lvl >= 3 {
                            Circle().fill(RadialGradient(colors: [def.color.opacity(lvl >= 4 ? 0.55 : 0.35), .clear], center: .center, startRadius: 0, endRadius: 85))
                                .frame(width: 180, height: 180)
                        }
                        BuildingArt(style: def.style).frame(width: 150, height: 150)
                        if lvl >= 2 {
                            HStack { CandyView(candy: .lolly).frame(width: 30, height: 30); Spacer(); CandyView(candy: .lolly).frame(width: 30, height: 30) }
                                .frame(width: 168).offset(y: 52)
                        }
                        if lvl >= 5 { Sparkles().frame(width: 170, height: 170) }
                    }
                    .transition(.scale(scale: 0.2, anchor: .bottom).combined(with: .opacity))
                } else {
                    LockedPlot(def: def).transition(.opacity)
                }
                if pop { Confetti(start: Date(), count: 40).frame(width: 220, height: 220).offset(y: -40) }
            }
            .scaleEffect(pop ? 1.08 : 1)
            .animation(.spring(duration: 0.5, bounce: 0.5), value: pop)

            HStack(spacing: 4) {
                Text(def.name).font(F.bold(13)).foregroundStyle(.white).lineLimit(1)
                if lvl > 0 {
                    HStack(spacing: 1) {
                        ForEach(0..<lvl, id: \.self) { _ in Image(systemName: "star.fill").font(.system(size: 8, weight: .black)).foregroundStyle(C.lemon) }
                    }
                }
            }
            .padding(.horizontal, 12).padding(.vertical, 5)
            .background(Capsule().fill(LinearGradient(colors: [def.color, def.dark], startPoint: .top, endPoint: .bottom)))
            .overlay(Capsule().strokeBorder(.white, lineWidth: 2))
            .shadow(color: .black.opacity(0.18), radius: 3, y: 2)
        }
        .contentShape(Rectangle())
        .onTapGesture {
            Sound.shared.play(.click); Haptic.tap()
            withAnimation(.spring(duration: 0.35)) { store.selected = def.id }
        }
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
    }
}

struct LockedPlot: View {
    @Environment(Store.self) private var store
    let def: BuildingDef
    @State private var pulse = false

    var body: some View {
        let open = store.s.level >= def.level
        ZStack {
            Ellipse().fill(Color(hex: 0xD9A46A)).frame(width: 140, height: 46).offset(y: 50)
            Ellipse().strokeBorder(Color(hex: 0xB07A40), style: StrokeStyle(lineWidth: 2, dash: [6, 5])).frame(width: 140, height: 46).offset(y: 50)
            BuildingArt(style: def.style, animated: false)
                .frame(width: 150, height: 150)
                .saturation(0).opacity(0.22)
            // fence
            HStack(spacing: 10) {
                ForEach(0..<7, id: \.self) { i in
                    RoundedRectangle(cornerRadius: 2).fill(i % 2 == 0 ? .white : C.pink).frame(width: 6, height: 20)
                }
            }
            .background(Rectangle().fill(.white).frame(height: 3).offset(y: -4))
            .offset(y: 56)
            VStack(spacing: 4) {
                Image(systemName: open ? "hammer.fill" : "lock.fill")
                    .font(.system(size: 22, weight: .black)).foregroundStyle(.white)
                    .frame(width: 46, height: 46)
                    .background(Circle().fill(open ? C.mint : C.grape))
                    .overlay(Circle().strokeBorder(.white, lineWidth: 3))
                    .shadow(color: .black.opacity(0.2), radius: 3, y: 2)
                    .scaleEffect(open && pulse ? 1.12 : 1)
                Group {
                    if open {
                        HStack(spacing: 3) { CoinIcon(size: 14); Text(short(def.cost)).font(F.bold(13)).foregroundStyle(C.chocoDark) }
                    } else {
                        Text("LVL \(def.level)").font(F.bold(13)).foregroundStyle(C.grapeDeep)
                    }
                }
                .padding(.horizontal, 10).padding(.vertical, 3)
                .background(Capsule().fill(.white))
            }
            .offset(y: -6)
        }
        .frame(width: 150, height: 150)
        .onAppear { withAnimation(.easeInOut(duration: 0.8).repeatForever()) { pulse = true } }
    }
}

struct Sparkles: View {
    var body: some View {
        TimelineView(.animation(minimumInterval: 1 / 20)) { tl in
            let t = tl.date.timeIntervalSinceReferenceDate
            Canvas { ctx, size in
                for k in 0..<8 {
                    let ph = (t * 0.5 + Double(k) / 8).truncatingRemainder(dividingBy: 1)
                    let a = sin(ph * .pi)
                    let ang = Double(k) / 8 * 2 * .pi + t * 0.2
                    let q = CGPoint(x: size.width / 2 + CGFloat(cos(ang)) * size.width * 0.42, y: size.height / 2 + CGFloat(sin(ang)) * size.height * 0.38)
                    ctx.fill(CandyArt.star(q, 6 * CGFloat(a) + 1, 2 * CGFloat(a) + 0.5, points: 4), with: .color(C.lemon.opacity(a)))
                }
            }
        }
        .allowsHitTesting(false)
    }
}

// MARK: - Bank

struct BankPlot: View {
    @Environment(Store.self) private var store
    @State private var frame: CGRect = .zero

    var body: some View {
        VStack(spacing: -8) {
            ZStack(alignment: .top) {
                BuildingArt(style: nil, skin: store.skin).frame(width: 128, height: 128)
                TimelineView(.periodic(from: .now, by: 1)) { tl in
                    let n = store.bank(at: tl.date)
                    if n > 0 {
                        HStack(spacing: 3) { CoinIcon(size: 16); Text(fmt(n)).font(F.bold(13)).foregroundStyle(C.chocoDark) }
                            .padding(.horizontal, 9).padding(.vertical, 4)
                            .background(Capsule().fill(.white))
                            .overlay(Capsule().strokeBorder(C.gold, lineWidth: 2))
                            .shadow(color: .black.opacity(0.15), radius: 3, y: 2)
                            .offset(y: -8)
                            .phaseAnimator([0, 1]) { v, p in v.offset(y: p == 1 ? -4 : 0) } animation: { _ in .easeInOut(duration: 0.7) }
                    }
                }
            }
            Text("Piggy Bank").font(F.bold(13)).foregroundStyle(.white)
                .padding(.horizontal, 12).padding(.vertical, 5)
                .background(Capsule().fill(LinearGradient(colors: [C.pink, C.berry], startPoint: .top, endPoint: .bottom)))
                .overlay(Capsule().strokeBorder(.white, lineWidth: 2))
        }
        .onGeometryChange(for: CGRect.self) { $0.frame(in: .global) } action: { frame = $0 }
        .contentShape(Rectangle())
        .onTapGesture {
            if store.bank(at: Date()) > 0 {
                store.collectBank(from: CGPoint(x: frame.midX, y: frame.midY - 20))
            } else {
                store.show(toast: "The piggy is still saving up")
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Piggy Bank, collect coins")
    }
}

// MARK: - Gift

struct GiftButton: View {
    @Environment(Store.self) private var store
    @State private var frame: CGRect = .zero

    var body: some View {
        TimelineView(.periodic(from: .now, by: 1)) { tl in
            let left = store.giftLeft(at: tl.date)
            Button {
                if left == 0 { store.collectGift(from: CGPoint(x: frame.midX, y: frame.midY)) }
                else { store.show(toast: "Next gift in \(clock(left))") }
            } label: {
                ZStack(alignment: .bottom) {
                    Image(systemName: "gift.fill").font(.system(size: 20, weight: .bold)).foregroundStyle(.white)
                        .frame(width: 38, height: 38)
                        .background(Circle().fill(left == 0 ? C.berry : C.pink.opacity(0.7)))
                        .overlay(Circle().strokeBorder(.white, lineWidth: 2))
                        .rotationEffect(.degrees(left == 0 ? sin(tl.date.timeIntervalSinceReferenceDate * 6) * 8 : 0))
                    Text(left == 0 ? "FREE" : clock(left)).font(F.bold(9)).foregroundStyle(.white)
                        .padding(.horizontal, 4).padding(.vertical, 1)
                        .background(Capsule().fill(left == 0 ? C.mintDeep : C.chocoDark))
                        .offset(y: 8)
                        .fixedSize()
                }
            }
            .buttonStyle(PressScale())
        }
        .onGeometryChange(for: CGRect.self) { $0.frame(in: .global) } action: { frame = $0 }
        .accessibilityLabel("Free gift")
    }

    func clock(_ s: TimeInterval) -> String {
        let n = Int(s)
        return n >= 3600 ? String(format: "%d:%02d", n / 3600, (n % 3600) / 60) : String(format: "%d:%02d", n / 60, n % 60)
    }
}

// MARK: - Building sheet

struct BuildingSheet: View {
    @Environment(Store.self) private var store
    let def: BuildingDef

    var body: some View {
        let lvl = store.level(of: def.id)
        ZStack(alignment: .bottom) {
            Color.black.opacity(0.4).ignoresSafeArea()
                .onTapGesture { close() }
            VStack(spacing: 12) {
                ZStack {
                    TimelineView(.animation(minimumInterval: 1 / 30)) { tl in
                        Rays(color: def.color.opacity(0.7)).rotationEffect(.degrees(tl.date.timeIntervalSinceReferenceDate * 12))
                    }
                    .frame(width: 280, height: 280)
                    .mask(Circle())
                    Group {
                        if lvl > 0 { BuildingArt(style: def.style) } else { BuildingArt(style: def.style).saturation(0.3).opacity(0.8) }
                    }
                    .frame(width: 190, height: 190)
                }
                .frame(height: 190)
                .padding(.top, -70)

                Text(def.name).font(F.display(30)).candyTitle(def.dark).multilineTextAlignment(.center)
                Text(def.district.uppercased()).font(F.bold(12)).tracking(2).foregroundStyle(def.dark.opacity(0.8))
                Text(def.tagline).font(F.body(15, .medium)).foregroundStyle(C.ink.opacity(0.8)).multilineTextAlignment(.center)

                VStack(spacing: 8) {
                    info(def.match ? "square.grid.3x3.fill" : "die.face.5.fill", def.match ? "Game" : "Slot", def.slot)
                    info("sparkles", "Feature", def.feature)
                    info("circle.circle.fill", def.match ? "Entry" : "Bets", "\(fmt(def.bets.first!)) – \(fmt(def.bets.last!))")
                    if lvl > 0 {
                        info("star.fill", "Level", "\(lvl) of 5 · payouts +\(Int((store.bonus(def) - 1) * 100))%")
                    }
                }
                .padding(14)
                .background(RoundedRectangle(cornerRadius: 18).fill(.white))

                actions(lvl)
            }
            .padding(.horizontal, 20).padding(.top, 20).padding(.bottom, 26)
            .frame(maxWidth: .infinity)
            .background(UnevenRoundedRectangle(topLeadingRadius: 34, topTrailingRadius: 34).fill(C.cream).ignoresSafeArea())
            .overlay(alignment: .topTrailing) {
                Button { close() } label: {
                    Image(systemName: "xmark").font(.system(size: 15, weight: .black)).foregroundStyle(.white)
                        .frame(width: 34, height: 34).background(Circle().fill(def.dark))
                }
                .buttonStyle(PressScale())
                .padding(16)
                .accessibilityLabel("Close")
            }
            .transition(.move(edge: .bottom))
        }
    }

    @ViewBuilder
    private func actions(_ lvl: Int) -> some View {
        if lvl > 0 {
            VStack(spacing: 10) {
                Button("PLAY") {
                    Sound.shared.play(.whoosh)
                    store.selected = nil
                    store.go(.slot(def.id))
                }
                .buttonStyle(JellyButton(color: C.mint, dark: C.mintDeep, wide: true, big: true))
                if lvl < 5 {
                    let cost = def.upgradeCost(to: lvl + 1)
                    let can = store.s.coins >= cost
                    Button {
                        withAnimation(.spring(duration: 0.5, bounce: 0.5)) { store.upgrade(def) }
                    } label: {
                        HStack(spacing: 6) { Text("UPGRADE"); CoinIcon(size: 20); Text(short(cost)) }
                    }
                    .buttonStyle(JellyButton(color: can ? def.color : .gray.opacity(0.6), dark: can ? def.dark : .gray, wide: true))
                    .disabled(!can)
                }
            }
        } else if store.s.level >= def.level {
            let can = store.s.coins >= def.cost
            VStack(spacing: 6) {
                Button {
                    withAnimation(.spring(duration: 0.6, bounce: 0.5)) { store.build(def) }
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { close() }
                } label: {
                    HStack(spacing: 6) { Text("BUILD"); CoinIcon(size: 22); Text(fmt(def.cost)) }
                }
                .buttonStyle(JellyButton(color: can ? C.pink : .gray.opacity(0.6), dark: can ? C.berry : .gray, wide: true, big: true))
                .disabled(!can)
                if !can {
                    Text("You need \(fmt(def.cost - store.s.coins)) more coins").font(F.body(14)).foregroundStyle(C.berry)
                }
            }
        } else {
            HStack(spacing: 8) {
                Image(systemName: "lock.fill")
                Text("Reach level \(def.level) to build")
            }
            .font(F.bold(17)).foregroundStyle(.white)
            .frame(maxWidth: .infinity).padding(.vertical, 16)
            .background(Capsule().fill(C.grape.opacity(0.8)))
        }
    }

    private func info(_ icon: String, _ k: String, _ v: String) -> some View {
        HStack(spacing: 10) {
            Image(systemName: icon).font(.system(size: 15, weight: .bold)).foregroundStyle(def.color).frame(width: 22)
            Text(k).font(F.body(14)).foregroundStyle(C.ink.opacity(0.6))
            Spacer(minLength: 8)
            Text(v).font(F.bold(14)).foregroundStyle(C.ink).multilineTextAlignment(.trailing)
        }
    }

    private func close() {
        withAnimation(.spring(duration: 0.35)) { store.selected = nil }
    }
}

// MARK: - Decor plot

struct DecorPlot: View {
    @Environment(Store.self) private var store
    let def: DecorDef

    var body: some View {
        let owned = store.has(def.id)
        Group {
            if owned {
                VStack(spacing: -10) {
                    DecorArt(id: def.id).frame(width: 128, height: 128)
                    Text(def.name).font(F.bold(11)).foregroundStyle(.white).lineLimit(1)
                        .padding(.horizontal, 10).padding(.vertical, 4)
                        .background(Capsule().fill(def.color))
                        .overlay(Capsule().strokeBorder(.white, lineWidth: 2))
                }
                .transition(.scale(scale: 0.2, anchor: .bottom).combined(with: .opacity))
            } else {
                VStack(spacing: 4) {
                    Image(systemName: "bag.fill").font(.system(size: 15, weight: .black)).foregroundStyle(.white)
                        .frame(width: 34, height: 34)
                        .background(Circle().fill(def.color.opacity(0.85)))
                        .overlay(Circle().strokeBorder(.white, lineWidth: 2.5))
                    Text("DECOR").font(F.bold(10)).tracking(1).foregroundStyle(def.color)
                        .padding(.horizontal, 8).padding(.vertical, 2)
                        .background(Capsule().fill(.white.opacity(0.9)))
                }
                .padding(18)
                .background(Ellipse().strokeBorder(.white.opacity(0.8), style: StrokeStyle(lineWidth: 2, dash: [5, 5])).frame(width: 96, height: 40).offset(y: 30))
            }
        }
        .contentShape(Rectangle())
        .onTapGesture {
            Sound.shared.play(.click); Haptic.tap()
            if owned { store.show(toast: def.perk) }
            else {
                store.shopSection = 2
                withAnimation(.spring(duration: 0.35)) { store.tab = .shop }
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel(owned ? def.name : "Buy \(def.name) in the shop")
    }
}
