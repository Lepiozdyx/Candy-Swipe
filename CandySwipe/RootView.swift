import SwiftUI

@main
struct CandySwipeApp: App {
    @State private var store = Store()
    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(store)
                .preferredColorScheme(.light)
        }
    }
}

struct RootView: View {
    @Environment(Store.self) private var store

    var body: some View {
        ZStack {
            switch store.screen {
            case .onboarding:
                OnboardingView().transition(.opacity)
            case .city:
                MainView().transition(.opacity.combined(with: .scale(scale: 1.05)))
            case .slot(let id):
                Group {
                    if BuildingDef.all[id].match { MatchView(def: BuildingDef.all[id]) } else { SlotView(def: BuildingDef.all[id]) }
                }
                    .id(id)
                    .transition(.asymmetric(insertion: .scale(scale: 0.85).combined(with: .opacity), removal: .opacity))
            }
        }
        .overlay { CoinFlightLayer() }
        .overlay(alignment: .top) { ToastView() }
        .overlay { LevelUpView() }
    }
}

// MARK: - HUD

struct CoinPill: View {
    @Environment(Store.self) private var store
    var body: some View {
        HStack(spacing: 6) {
            CoinIcon(size: 28)
                .onGeometryChange(for: CGRect.self) { $0.frame(in: .global) } action: { store.coinTarget = CGPoint(x: $0.midX, y: $0.midY) }
            Text(fmt(store.displayCoins))
                .font(F.display(18)).foregroundStyle(.white)
                .contentTransition(.numericText(value: Double(store.displayCoins)))
                .shadow(color: C.chocoDark.opacity(0.6), radius: 0, y: 1.5)
                .lineLimit(1).minimumScaleFactor(0.6)
                .padding(.trailing, 10)
        }
        .padding(3)
        .background(Capsule().fill(LinearGradient(colors: [C.choco, C.chocoDark], startPoint: .top, endPoint: .bottom)))
        .overlay(Capsule().strokeBorder(C.gold, lineWidth: 2))
        .shadow(color: .black.opacity(0.2), radius: 4, y: 3)
    }
}

struct LevelBadge: View {
    @Environment(Store.self) private var store
    var body: some View {
        let p = Double(store.s.xp) / Double(store.need(store.s.level))
        HStack(spacing: -10) {
            ZStack {
                CandyArt.starView.frame(width: 44, height: 44)
                Text("\(store.s.level)").font(F.display(16)).foregroundStyle(.white).shadow(color: C.berry, radius: 0, y: 1.5)
            }
            .zIndex(1)
            ZStack(alignment: .leading) {
                Capsule().fill(C.chocoDark.opacity(0.85))
                GeometryReader { g in
                    Capsule().fill(LinearGradient(colors: [C.mint, Color(hex: 0x8CF5D9)], startPoint: .top, endPoint: .bottom))
                        .frame(width: max(14, g.size.width * p))
                        .animation(.spring, value: p)
                }
                .padding(3)
            }
            .frame(width: 74, height: 20)
            .overlay(Capsule().strokeBorder(C.gold, lineWidth: 2))
        }
        .accessibilityElement().accessibilityLabel("Level \(store.s.level)")
    }
}

extension CandyArt {
    static var starView: some View {
        Canvas { ctx, size in
            let s = size.width / 100
            ctx.scaleBy(x: s, y: s)
            let st = star(CGPoint(x: 50, y: 52), 48, 26)
            ctx.fill(st, with: .linearGradient(Gradient(colors: [C.lemon, C.orange]), startPoint: CGPoint(x: 50, y: 4), endPoint: CGPoint(x: 50, y: 96)))
            ctx.stroke(st, with: .color(.white), style: StrokeStyle(lineWidth: 6, lineJoin: .round))
            ctx.stroke(st, with: .color(C.goldDeep), style: StrokeStyle(lineWidth: 2.5, lineJoin: .round))
        }
    }
}

// MARK: - Coins in flight

struct CoinFlightLayer: View {
    @Environment(Store.self) private var store
    var body: some View {
        TimelineView(.animation(paused: store.flights.isEmpty)) { tl in
            Canvas { ctx, size in
                guard let coin = ctx.resolveSymbol(id: 0) else { return }
                for f in store.flights {
                    let t = tl.date.timeIntervalSince(f.born) - f.delay
                    guard t > 0, t < 0.8 else { continue }
                    let k = t / 0.8
                    let e = k * k * (3 - 2 * k)
                    let to = store.coinTarget
                    let ctrl = CGPoint(x: (f.from.x + to.x) / 2 + 60, y: min(f.from.y, to.y) - 80)
                    let x = pow(1 - e, 2) * f.from.x + 2 * (1 - e) * e * ctrl.x + e * e * to.x
                    let y = pow(1 - e, 2) * f.from.y + 2 * (1 - e) * e * ctrl.y + e * e * to.y
                    var c = ctx
                    c.translateBy(x: x, y: y)
                    c.scaleBy(x: 1.1 - 0.4 * e, y: 1.1 - 0.4 * e)
                    c.draw(coin, at: .zero)
                }
            } symbols: {
                CoinIcon(size: 26).tag(0)
            }
        }
        .ignoresSafeArea()
        .allowsHitTesting(false)
    }
}

// MARK: - Toast and level up

struct ToastView: View {
    @Environment(Store.self) private var store
    var body: some View {
        if let t = store.toast {
            Text(t)
                .font(F.bold(16)).foregroundStyle(.white)
                .padding(.horizontal, 20).padding(.vertical, 12)
                .background(Capsule().fill(LinearGradient(colors: [C.mint, C.mintDeep], startPoint: .top, endPoint: .bottom)))
                .overlay(Capsule().strokeBorder(.white, lineWidth: 2))
                .shadow(color: .black.opacity(0.2), radius: 8, y: 4)
                .padding(.top, 64)
                .transition(.move(edge: .top).combined(with: .opacity))
                .allowsHitTesting(false)
        }
    }
}

struct LevelUpView: View {
    @Environment(Store.self) private var store
    @State private var start = Date()

    var body: some View {
        if let lvl = store.levelUp {
            ZStack {
                Color.black.opacity(0.45).ignoresSafeArea()
                Confetti(start: start).ignoresSafeArea()
                VStack(spacing: 14) {
                    ZStack {
                        TimelineView(.animation) { tl in
                            Rays(color: C.lemon).rotationEffect(.degrees(tl.date.timeIntervalSinceReferenceDate * 20))
                        }
                        .frame(width: 260, height: 260)
                        CandyArt.starView.frame(width: 130, height: 130)
                        Text("\(lvl)").font(F.display(46)).foregroundStyle(.white).shadow(color: C.berry, radius: 0, y: 3)
                    }
                    .frame(height: 180)
                    Text("LEVEL UP!").font(F.display(40)).candyTitle()
                    VStack(spacing: 6) {
                        HStack(spacing: 8) {
                            CoinIcon(size: 30)
                            Text("+\(fmt(store.levelReward(lvl)))").font(F.display(26)).foregroundStyle(C.chocoDark)
                        }
                        let unlocked = BuildingDef.all.filter { $0.level == lvl }
                        ForEach(unlocked) { b in
                            Text("New casino to build: \(b.name)").font(F.body(15)).foregroundStyle(C.berry)
                        }
                    }
                    Button("Collect") {
                        let reward = store.levelReward(lvl)
                        withAnimation(.spring(duration: 0.35)) { store.levelUp = nil }
                        store.add(coins: reward, from: CGPoint(x: UIScreen.main.bounds.midX, y: UIScreen.main.bounds.midY))
                    }
                    .buttonStyle(JellyButton(color: C.mint, dark: C.mintDeep, big: true))
                }
                .padding(28)
                .background(RoundedRectangle(cornerRadius: 34).fill(C.cream))
                .overlay(RoundedRectangle(cornerRadius: 34).strokeBorder(C.pink, lineWidth: 5))
                .padding(.horizontal, 30)
                .transition(.scale(scale: 0.6).combined(with: .opacity))
            }
            .onAppear { start = Date() }
        }
    }
}

struct Rays: View {
    var color: Color
    var count = 14
    var body: some View {
        Canvas { ctx, size in
            let c = CGPoint(x: size.width / 2, y: size.height / 2)
            let r = min(size.width, size.height) / 2
            for i in 0..<count {
                let a0 = Double(i) / Double(count) * 2 * .pi
                let a1 = a0 + .pi / Double(count)
                var p = Path()
                p.move(to: c)
                p.addLine(to: CGPoint(x: c.x + CGFloat(cos(a0)) * r, y: c.y + CGFloat(sin(a0)) * r))
                p.addLine(to: CGPoint(x: c.x + CGFloat(cos(a1)) * r, y: c.y + CGFloat(sin(a1)) * r))
                p.closeSubpath()
                ctx.fill(p, with: .radialGradient(Gradient(colors: [color.opacity(0.8), color.opacity(0)]), center: c, startRadius: 0, endRadius: r))
            }
        }
    }
}
