import SwiftUI

// MARK: - Reel model

struct Cell: Identifiable, Equatable {
    let id = UUID()
    var candy: Candy
}

@Observable
final class ReelCol {
    var cells: [Cell]
    var strip: [Candy] = []
    var offset: CGFloat = 0
    var spinning = false
    var bounce: CGFloat = 0

    init() { cells = (0..<3).map { _ in Cell(candy: .random()) } }

    /// Spins down with deceleration and lands with a bounce.
    @MainActor
    func spin(to final: [Candy], index i: Int, cell: CGFloat, quick: Bool) async {
        let current = cells.map(\.candy)
        let n = (quick ? 8 : 12) + i * 3
        let filler = (0..<n).map { _ in Candy.random() }
        var tx = Transaction()
        tx.disablesAnimations = true
        withTransaction(tx) {
            strip = final + filler + current
            offset = -CGFloat(n + 3) * cell
            spinning = true
        }
        try? await Task.sleep(for: .milliseconds(20))
        let d = (quick ? 0.55 : 0.85) + Double(i) * (quick ? 0.12 : 0.22)
        withAnimation(.timingCurve(0.3, 0.6, 0.3, 1, duration: d)) { offset = 0 }
        try? await Task.sleep(for: .seconds(d * 0.8))
        spinning = false
        try? await Task.sleep(for: .seconds(d * 0.2))
        withTransaction(tx) {
            cells = final.map { Cell(candy: $0) }
            strip = []
            offset = 0
            bounce = 12
        }
        withAnimation(.spring(duration: 0.35, bounce: 0.6)) { bounce = 0 }
        Sound.shared.play(.click)
        Haptic.soft()
    }
}

enum Lines {
    static let five: [[Int]] = [
        [1, 1, 1, 1, 1], [0, 0, 0, 0, 0], [2, 2, 2, 2, 2], [0, 1, 2, 1, 0], [2, 1, 0, 1, 2],
        [0, 0, 1, 2, 2], [2, 2, 1, 0, 0], [1, 0, 0, 0, 1], [1, 2, 2, 2, 1], [0, 1, 1, 1, 0]
    ]
    static let three: [[Int]] = [[1, 1, 1], [0, 0, 0], [2, 2, 2], [0, 1, 2], [2, 1, 0]]
    static let colors: [Color] = [C.pink, C.mint, C.grape, C.orange, C.sky, C.berry, C.mintDeep, C.goldDeep, C.skyDeep, C.grapeDeep]
}

struct Burst: Identifiable {
    let id = UUID()
    let p: CGPoint
    let color: Color
    let born = Date()
}

struct BigWin: Identifiable {
    let id = UUID()
    let amount: Int
    let title: String
}

// MARK: - Slot screen

struct SlotView: View {
    @Environment(Store.self) private var store
    let def: BuildingDef

    @State private var cols: [ReelCol]
    @State private var betIndex = 0
    @State private var busy = false
    @State private var availableSize: CGSize = .zero

    private var cell: CGFloat {
        guard availableSize != .zero else { return 64 }
        // Keep room for the header, controls, board trim and optional coin button.
        let height = availableSize.height - 370 - (lowCoins ? 58 : 0)
        let n = CGFloat(def.reels)
        let width = availableSize.width - 32 - 48 - gap * (n - 1)
        return max(1, min(def.reels == 3 ? 96 : 70, width / n, height / 3).rounded(.down))
    }

    @State private var winIDs: Set<UUID> = []
    @State private var popIDs: Set<UUID> = []
    @State private var winLines: [Int] = []
    @State private var lastWin = 0
    @State private var mult = 1
    @State private var message = "Swipe down on the reels to spin"
    @State private var bursts: [Burst] = []
    @State private var big: BigWin?
    @State private var gridFrame: CGRect = .zero
    @State private var pull: CGFloat = 0
    @State private var lowCoins = false
    @State private var paytable = false

    private let gap: CGFloat = 6

    init(def: BuildingDef) {
        self.def = def
        _cols = State(initialValue: (0..<def.reels).map { _ in ReelCol() })
    }

    var lines: [[Int]] { def.reels == 3 ? Lines.three : Lines.five }
    var bet: Int { def.bets[betIndex] }

    var body: some View {
        GeometryReader { g in
            ZStack {
                CandySky(top: def.color.opacity(0.55), bottom: Color(hex: 0xFFE7C7))
                LinearGradient(colors: [def.color.opacity(0.35), .clear], startPoint: .top, endPoint: .center).ignoresSafeArea()

                VStack(spacing: g.size.height < 700 ? 8 : 12) {
                    topBar
                    Spacer(minLength: 0)
                    Text(def.slot).font(F.display(32)).candyTitle(def.dark).lineLimit(1).minimumScaleFactor(0.6)
                    Text(def.feature).font(F.bold(13)).foregroundStyle(def.dark)
                        .padding(.horizontal, 12).padding(.vertical, 4)
                        .background(Capsule().fill(.white.opacity(0.8)))
                    machine
                    statusRow
                    controls
                    Spacer(minLength: 0)
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 8)

                if let b = big {
                    BigWinView(win: b) { withAnimation(.spring(duration: 0.4)) { big = nil } }
                        .transition(.opacity.combined(with: .scale(scale: 1.2)))
                        .zIndex(2)
                }
                if paytable {
                    PaytableView(def: def, bet: bet, lines: lines.count) { withAnimation(.spring(duration: 0.35)) { paytable = false } }
                        .transition(.opacity).zIndex(3)
                }
            }
            .onChange(of: g.size, initial: true) { _, size in availableSize = size }
        }
    }

    // MARK: Parts

    private var topBar: some View {
        HStack(spacing: 10) {
            Button {
                guard !busy else { return }
                Sound.shared.play(.click)
                store.go(.city)
            } label: {
                Image(systemName: "house.fill").font(.system(size: 18, weight: .bold)).foregroundStyle(.white)
                    .frame(width: 42, height: 42)
                    .background(Circle().fill(def.dark)).overlay(Circle().strokeBorder(.white, lineWidth: 2))
            }
            .buttonStyle(PressScale())
            .accessibilityLabel("Back to the city")
            LevelBadge()
            Spacer(minLength: 4)
            CoinPill()
        }
        .padding(.top, 4)
    }

    private var machine: some View {
        let w = CGFloat(def.reels) * cell + CGFloat(def.reels - 1) * gap
        return VStack(spacing: 0) {
            HStack(spacing: gap) {
                ForEach(Array(cols.enumerated()), id: \.offset) { _, c in
                    ReelColView(col: c, cell: cell, winIDs: winIDs, popIDs: popIDs, pull: pull)
                }
            }
            .overlay { WinLinesOverlay(lines: winLines.map { lines[$0] }, ids: winLines, cell: cell, gap: gap) }
            .overlay { BurstLayer(bursts: bursts) }
            .overlay { if !busy && store.s.spins < 3 && big == nil { SwipeHint() } }
            .frame(width: w, height: cell * 3)
            .onGeometryChange(for: CGRect.self) { $0.frame(in: .global) } action: { gridFrame = $0 }
            .padding(10)
            .background(RoundedRectangle(cornerRadius: 18).fill(Color(hex: 0xFFF9F2)))
            .overlay(RoundedRectangle(cornerRadius: 18).strokeBorder(def.dark.opacity(0.35), lineWidth: 2))
        }
        .padding(14)
        .background {
            ZStack {
                RoundedRectangle(cornerRadius: 30).fill(def.dark).offset(y: 6)
                RoundedRectangle(cornerRadius: 30).fill(LinearGradient(colors: [def.color, def.dark], startPoint: .top, endPoint: .bottom))
                RoundedRectangle(cornerRadius: 30).strokeBorder(.white.opacity(0.8), lineWidth: 3)
                MarqueeBulbs().padding(5)
            }
        }
        .shadow(color: def.dark.opacity(0.4), radius: 12, y: 8)
        .contentShape(Rectangle())
        .gesture(
            DragGesture(minimumDistance: 8)
                .onChanged { v in if !busy { pull = max(0, min(60, v.translation.height)) * 0.5 } }
                .onEnded { v in
                    let go = v.translation.height > 45 || v.predictedEndTranslation.height > 140
                    withAnimation(.spring(duration: 0.35, bounce: 0.5)) { pull = 0 }
                    if go { spin(quick: v.predictedEndTranslation.height > 400) }
                }
        )
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Reels. Swipe down to spin")
        .accessibilityAddTraits(.isButton)
        .accessibilityAction { spin(quick: false) }
    }

    private var statusRow: some View {
        HStack(spacing: 10) {
            VStack(spacing: 0) {
                Text("WIN").font(F.bold(11)).foregroundStyle(.white.opacity(0.8))
                Text(fmt(lastWin)).font(F.display(22)).foregroundStyle(C.lemon)
                    .contentTransition(.numericText(value: Double(lastWin)))
                    .lineLimit(1).minimumScaleFactor(0.6)
            }
            .frame(width: 104, height: 52)
            .background(RoundedRectangle(cornerRadius: 14).fill(C.chocoDark.opacity(0.9)))
            .overlay(RoundedRectangle(cornerRadius: 14).strokeBorder(C.gold, lineWidth: 2))

            Text(message)
                .font(F.bold(14)).foregroundStyle(C.ink)
                .multilineTextAlignment(.center).lineLimit(2).minimumScaleFactor(0.8)
                .frame(maxWidth: .infinity, minHeight: 52)
                .padding(.horizontal, 8)
                .background(RoundedRectangle(cornerRadius: 14).fill(.white.opacity(0.85)))
                .contentTransition(.opacity)

            if def.cascade {
                VStack(spacing: 0) {
                    Text("MULTI").font(F.bold(11)).foregroundStyle(.white.opacity(0.85))
                    Text("×\(mult)").font(F.display(22)).foregroundStyle(.white)
                        .contentTransition(.numericText(value: Double(mult)))
                }
                .frame(width: 64, height: 52)
                .background(RoundedRectangle(cornerRadius: 14).fill(mult > 1 ? C.berry : def.dark.opacity(0.85)))
                .overlay(RoundedRectangle(cornerRadius: 14).strokeBorder(.white.opacity(0.8), lineWidth: 2))
                .scaleEffect(mult > 1 ? 1.08 : 1)
                .animation(.spring(duration: 0.3, bounce: 0.6), value: mult)
            }
        }
    }

    private var controls: some View {
        VStack(spacing: 10) {
            HStack(spacing: 14) {
                Button { paytable = true } label: {
                    Image(systemName: "info").font(.system(size: 18, weight: .black)).foregroundStyle(.white)
                        .frame(width: 44, height: 44).background(Circle().fill(C.sky)).overlay(Circle().strokeBorder(.white, lineWidth: 2))
                }
                .buttonStyle(PressScale())
                .accessibilityLabel("Paytable")

                HStack(spacing: 6) {
                    stepButton("minus", enabled: betIndex > 0 && !busy) { betIndex -= 1 }
                    VStack(spacing: 0) {
                        Text("BET").font(F.bold(10)).foregroundStyle(C.ink.opacity(0.6))
                        HStack(spacing: 3) { CoinIcon(size: 16); Text(fmt(bet)).font(F.display(17)).foregroundStyle(C.ink) }
                    }
                    .frame(minWidth: 74)
                    stepButton("plus", enabled: betIndex < def.bets.count - 1 && !busy) { betIndex += 1 }
                }
                .padding(4)
                .background(Capsule().fill(.white))
                .overlay(Capsule().strokeBorder(def.color, lineWidth: 2))

                SpinButton(busy: busy, color: def.color, dark: def.dark) { spin(quick: false) }
            }
            if lowCoins {
                Button {
                    lowCoins = false
                    store.add(coins: 3_000, from: CGPoint(x: gridFrame.midX, y: gridFrame.maxY))
                    message = "Sugar rescue! Enjoy 3,000 free coins"
                } label: {
                    HStack(spacing: 6) { Text("Get free coins").fixedSize(); CoinIcon(size: 20); Text("3,000") }
                }
                .buttonStyle(JellyButton(color: C.mint, dark: C.mintDeep))
                .transition(.scale.combined(with: .opacity))
            }
        }
    }

    private func stepButton(_ icon: String, enabled: Bool, _ act: @escaping () -> Void) -> some View {
        Button {
            Sound.shared.play(.tick); Haptic.tap()
            withAnimation(.snappy) { act() }
        } label: {
            Image(systemName: icon).font(.system(size: 14, weight: .black)).foregroundStyle(.white)
                .frame(width: 34, height: 34).background(Circle().fill(enabled ? def.color : .gray.opacity(0.4)))
        }
        .buttonStyle(PressScale())
        .disabled(!enabled)
        .accessibilityLabel(icon == "plus" ? "Raise bet" : "Lower bet")
    }

    // MARK: Spin logic

    private func spin(quick: Bool) {
        guard !busy, big == nil else { return }
        guard store.spend(bet) else {
            withAnimation(.spring) { lowCoins = true }
            message = "Not enough coins for this bet"
            Haptic.heavy()
            return
        }
        busy = true
        lowCoins = false
        winIDs = []; winLines = []; popIDs = []
        withAnimation(.snappy) { lastWin = 0; mult = 1 }
        store.trackSpin()
        store.add(xp: max(5, bet / 10))
        Sound.shared.play(.whoosh)
        Haptic.tap()
        message = quick ? "Turbo swipe!" : "Spinning…"
        let finals = cols.map { _ in (0..<3).map { _ in Candy.random() } }
        let size = cell
        Task { @MainActor in
            await withTaskGroup(of: Void.self) { group in
                for (i, c) in cols.enumerated() {
                    group.addTask { await c.spin(to: finals[i], index: i, cell: size, quick: quick) }
                }
            }
            await resolve(bet: bet)
            busy = false
        }
    }

    private struct Eval { var win = 0; var ids: Set<UUID> = []; var lines: [Int] = [] }

    private func evaluate(bet: Int, mult: Int) -> Eval {
        var r = Eval()
        let lineBet = Double(bet) / Double(lines.count)
        for (li, ln) in lines.enumerated() {
            let seq = ln.enumerated().map { cols[$0.offset].cells[$0.element] }
            let target = seq.first { $0.candy != .wild }?.candy ?? .wild
            var n = 0
            var hasWild = false
            for c in seq {
                guard c.candy == target || c.candy == .wild else { break }
                n += 1
                if c.candy == .wild { hasWild = true }
            }
            guard n >= 3 else { continue }
            var pay = Double(target.pays[n - 3]) * lineBet * Double(mult) * def.payScale
            if hasWild && def.wildMult > 1 { pay *= Double(def.wildMult) }
            r.win += max(1, Int(pay.rounded()))
            r.lines.append(li)
            for k in 0..<n { r.ids.insert(seq[k].id) }
        }
        return r
    }

    @MainActor
    private func resolve(bet: Int) async {
        var total = 0
        var m = 1
        while true {
            let r = evaluate(bet: bet, mult: m)
            guard r.win > 0 else { break }
            total += r.win
            withAnimation(.spring(duration: 0.3)) { winIDs = r.ids; winLines = r.lines }
            withAnimation(.snappy) { lastWin = total }
            message = m > 1 ? "Cascade ×\(m)!  +\(fmt(r.win))" : "\(r.lines.count) line\(r.lines.count > 1 ? "s" : "")!  +\(fmt(r.win))"
            Sound.shared.play(.win)
            Haptic.success()
            try? await Task.sleep(for: .seconds(1.0))
            guard def.cascade else { break }

            addBursts(r.ids)
            Sound.shared.play(.pop)
            withAnimation(.easeIn(duration: 0.18)) { popIDs = r.ids; winLines = [] }
            try? await Task.sleep(for: .seconds(0.2))
            withAnimation(.spring(duration: 0.55, bounce: 0.35)) {
                for c in cols {
                    let keep = c.cells.filter { !r.ids.contains($0.id) }
                    c.cells = (0..<(3 - keep.count)).map { _ in Cell(candy: .random()) } + keep
                }
                winIDs = []
                popIDs = []
            }
            m += def.multStep
            withAnimation(.spring) { mult = m }
            Sound.shared.play(.click)
            try? await Task.sleep(for: .seconds(0.6))
        }
        guard total > 0 else {
            message = ["No win this time. Swipe again!", "Sweet try! Swipe again", "The candies are shuffling… swipe!"].randomElement()!
            return
        }
        let pay = Int((Double(total) * store.bonus(def)).rounded())
        withAnimation(.snappy) { lastWin = pay }
        store.add(coins: pay, from: CGPoint(x: gridFrame.midX, y: gridFrame.midY))
        store.trackWin(pay)
        message = "You won \(fmt(pay)) coins!"
        let x = Double(pay) / Double(bet)
        if x >= 10 {
            try? await Task.sleep(for: .seconds(0.3))
            Sound.shared.play(.bigWin)
            Haptic.heavy()
            withAnimation(.spring(duration: 0.5, bounce: 0.4)) {
                big = BigWin(amount: pay, title: x >= 50 ? "SUGAR RUSH!" : x >= 25 ? "MEGA WIN!" : "BIG WIN!")
            }
        }
    }

    private func addBursts(_ ids: Set<UUID>) {
        bursts.removeAll { Date().timeIntervalSince($0.born) > 1 }
        for (ci, c) in cols.enumerated() {
            for (ri, cl) in c.cells.enumerated() where ids.contains(cl.id) {
                let p = CGPoint(x: CGFloat(ci) * (cell + gap) + cell / 2, y: CGFloat(ri) * cell + cell / 2)
                bursts.append(Burst(p: p, color: cl.candy.glow))
            }
        }
    }
}

// MARK: - Reel column

struct ReelColView: View {
    let col: ReelCol
    let cell: CGFloat
    let winIDs: Set<UUID>
    let popIDs: Set<UUID>
    let pull: CGFloat

    var body: some View {
        ZStack(alignment: .top) {
            LinearGradient(colors: [.white, Color(hex: 0xFFF0F6), .white], startPoint: .top, endPoint: .bottom)
            if !col.strip.isEmpty {
                VStack(spacing: 0) {
                    ForEach(Array(col.strip.enumerated()), id: \.offset) { _, c in
                        CandyView(candy: c).padding(cell * 0.1).frame(width: cell, height: cell)
                    }
                }
                .scaleEffect(x: 1, y: col.spinning ? 1.15 : 1, anchor: .top)
                .blur(radius: col.spinning ? 2.2 : 0)
                .offset(y: col.offset)
            } else {
                VStack(spacing: 0) {
                    ForEach(col.cells) { c in
                        CellView(cell: c, size: cell, win: winIDs.contains(c.id), popping: popIDs.contains(c.id))
                            .transition(.asymmetric(insertion: .offset(y: -cell * 3), removal: .opacity))
                    }
                }
                .offset(y: col.bounce + pull)
            }
        }
        .frame(width: cell, height: cell * 3, alignment: .top)
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .overlay(
            LinearGradient(stops: [.init(color: .black.opacity(0.12), location: 0), .init(color: .clear, location: 0.18),
                                   .init(color: .clear, location: 0.82), .init(color: .black.opacity(0.12), location: 1)],
                           startPoint: .top, endPoint: .bottom)
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .allowsHitTesting(false)
        )
    }
}

struct CellView: View {
    let cell: Cell
    let size: CGFloat
    let win: Bool
    let popping: Bool

    var body: some View {
        ZStack {
            if win {
                RoundedRectangle(cornerRadius: 12)
                    .fill(RadialGradient(colors: [cell.candy.glow.opacity(0.55), cell.candy.glow.opacity(0.1)], center: .center, startRadius: 0, endRadius: size * 0.6))
                    .overlay(RoundedRectangle(cornerRadius: 12).strokeBorder(cell.candy.glow, lineWidth: 2.5))
                    .padding(3)
            }
            CandyView(candy: cell.candy)
                .padding(size * 0.1)
                .phaseAnimator([false, true], trigger: win) { v, p in
                    v.scaleEffect(win && p ? 1.12 : 1).rotationEffect(.degrees(win && p ? 4 : 0))
                } animation: { _ in .spring(duration: 0.3, bounce: 0.6) }
        }
        .frame(width: size, height: size)
        .scaleEffect(popping ? 0.05 : 1)
        .opacity(popping ? 0 : 1)
    }
}

// MARK: - Overlays

struct WinLinesOverlay: View {
    let lines: [[Int]]
    let ids: [Int]
    let cell: CGFloat
    let gap: CGFloat

    var body: some View {
        Canvas { ctx, _ in
            for (k, ln) in lines.enumerated() {
                var p = Path()
                for (c, r) in ln.enumerated() {
                    let q = CGPoint(x: CGFloat(c) * (cell + gap) + cell / 2, y: CGFloat(r) * cell + cell / 2)
                    if c == 0 { p.move(to: q) } else { p.addLine(to: q) }
                }
                let color = Lines.colors[ids[k] % Lines.colors.count]
                ctx.stroke(p, with: .color(.white), style: StrokeStyle(lineWidth: 9, lineCap: .round, lineJoin: .round))
                ctx.stroke(p, with: .color(color), style: StrokeStyle(lineWidth: 5, lineCap: .round, lineJoin: .round))
            }
        }
        .opacity(0.85)
        .allowsHitTesting(false)
        .transition(.opacity)
    }
}

struct BurstLayer: View {
    let bursts: [Burst]
    var body: some View {
        TimelineView(.animation(paused: bursts.isEmpty)) { tl in
            Canvas { ctx, _ in
                for b in bursts {
                    let t = tl.date.timeIntervalSince(b.born)
                    guard t < 0.7 else { continue }
                    let k = t / 0.7
                    ctx.stroke(Path(ellipseIn: CGRect(x: b.p.x - 10 - k * 40, y: b.p.y - 10 - k * 40, width: 20 + k * 80, height: 20 + k * 80)),
                               with: .color(b.color.opacity(1 - k)), lineWidth: 4 * (1 - k) + 0.5)
                    for i in 0..<10 {
                        let a = Double(i) / 10 * 2 * .pi + Double(i % 3) * 0.2
                        let d = 8 + k * (50 + Double(i % 4) * 10)
                        let q = CGPoint(x: b.p.x + CGFloat(cos(a) * d), y: b.p.y + CGFloat(sin(a) * d) + CGFloat(k * k * 20))
                        let r = CGFloat(5 * (1 - k)) + 1
                        let color: Color = i % 2 == 0 ? b.color : .white
                        ctx.fill(CandyArt.star(q, r * 1.6, r * 0.6, points: 4), with: .color(color.opacity(1 - k * 0.8)))
                    }
                }
            }
        }
        .allowsHitTesting(false)
    }
}

struct SwipeHint: View {
    var body: some View {
        Image(systemName: "hand.point.up.left.fill")
            .font(.system(size: 44)).foregroundStyle(.white)
            .shadow(color: .black.opacity(0.35), radius: 4, y: 2)
            .phaseAnimator([0, 1, 2]) { v, p in
                v.offset(y: p == 1 ? 50 : -40).opacity(p == 2 ? 0 : 1).scaleEffect(p == 0 ? 0.9 : 1)
            } animation: { p in p == 1 ? .easeIn(duration: 0.7) : p == 2 ? .easeOut(duration: 0.3) : .easeOut(duration: 0.4) }
            .allowsHitTesting(false)
    }
}

struct MarqueeBulbs: View {
    var body: some View {
        TimelineView(.animation(minimumInterval: 1 / 8)) { tl in
            let phase = Int(tl.date.timeIntervalSinceReferenceDate * 6)
            Canvas { ctx, size in
                let step: CGFloat = 20
                var pts: [CGPoint] = []
                let rr = CGRect(origin: .zero, size: size).insetBy(dx: 2, dy: 2)
                var x = rr.minX + 22
                while x < rr.maxX - 22 { pts.append(CGPoint(x: x, y: rr.minY)); x += step }
                var y = rr.minY + 22
                while y < rr.maxY - 22 { pts.append(CGPoint(x: rr.maxX, y: y)); y += step }
                x = rr.maxX - 22
                while x > rr.minX + 22 { pts.append(CGPoint(x: x, y: rr.maxY)); x -= step }
                y = rr.maxY - 22
                while y > rr.minY + 22 { pts.append(CGPoint(x: rr.minX, y: y)); y -= step }
                for (i, q) in pts.enumerated() {
                    let lit = (i + phase) % 3 == 0
                    if lit { ctx.fill(Path(ellipseIn: CGRect(x: q.x - 6, y: q.y - 6, width: 12, height: 12)), with: .color(C.lemon.opacity(0.5))) }
                    ctx.fill(Path(ellipseIn: CGRect(x: q.x - 3, y: q.y - 3, width: 6, height: 6)), with: .color(lit ? Color(hex: 0xFFF7C2) : .white.opacity(0.5)))
                }
            }
        }
        .allowsHitTesting(false)
    }
}

struct SpinButton: View {
    let busy: Bool
    let color: Color
    let dark: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            ZStack {
                Circle().fill(dark).offset(y: 5)
                Circle().fill(RadialGradient(colors: [.white.opacity(0.6), color, dark], center: UnitPoint(x: 0.4, y: 0.3), startRadius: 2, endRadius: 50))
                Circle().strokeBorder(.white, lineWidth: 4)
                Image(systemName: "arrow.triangle.2.circlepath")
                    .font(.system(size: 30, weight: .black)).foregroundStyle(.white.opacity(0.35))
                    .rotationEffect(.degrees(busy ? 360 : 0))
                    .animation(busy ? .linear(duration: 0.8).repeatForever(autoreverses: false) : .default, value: busy)
                Text("SPIN").font(F.display(20)).foregroundStyle(.white).shadow(color: dark, radius: 0, y: 2)
            }
            .frame(width: 82, height: 82)
        }
        .buttonStyle(PressScale())
        .disabled(busy)
        .opacity(busy ? 0.8 : 1)
        .accessibilityLabel("Spin")
    }
}

// MARK: - Big win

struct BigWinView: View {
    let win: BigWin
    let done: () -> Void
    @State private var start = Date()

    var body: some View {
        ZStack {
            Color.black.opacity(0.55).ignoresSafeArea()
            Confetti(start: start, count: 90).ignoresSafeArea()
            TimelineView(.animation) { tl in
                let t = tl.date.timeIntervalSince(start)
                let shown = Int(Double(win.amount) * min(1, t / 1.6))
                VStack(spacing: 10) {
                    ZStack {
                        Rays(color: C.lemon, count: 16)
                            .frame(width: 420, height: 420)
                            .rotationEffect(.degrees(t * 25))
                        CandyView(candy: .wild).frame(width: 140, height: 140)
                            .scaleEffect(1 + 0.06 * sin(t * 5))
                    }
                    .frame(height: 170)
                    Text(win.title).font(F.display(48)).candyTitle(C.berry)
                        .scaleEffect(1 + 0.05 * sin(t * 6))
                    HStack(spacing: 8) {
                        CoinIcon(size: 40)
                        Text(fmt(shown)).font(F.display(44)).foregroundStyle(C.lemon)
                            .shadow(color: C.goldDeep, radius: 0, y: 3)
                            .monospacedDigit()
                    }
                    Text("Tap to continue").font(F.bold(15)).foregroundStyle(.white.opacity(0.8)).padding(.top, 20)
                }
            }
        }
        .contentShape(Rectangle())
        .onTapGesture { done() }
        .onAppear {
            start = Date()
            DispatchQueue.main.asyncAfter(deadline: .now() + 4) { done() }
        }
    }
}

// MARK: - Paytable

struct PaytableView: View {
    let def: BuildingDef
    let bet: Int
    let lines: Int
    let close: () -> Void

    var body: some View {
        ZStack {
            Color.black.opacity(0.45).ignoresSafeArea().onTapGesture { close() }
            VStack(spacing: 12) {
                Text("Paytable").font(F.display(30)).candyTitle(def.dark)
                Text("Wins for your bet of \(fmt(bet)) · \(lines) lines, left to right").font(F.body(13)).foregroundStyle(C.ink.opacity(0.7))
                    .multilineTextAlignment(.center)
                ScrollView {
                    VStack(spacing: 6) {
                        ForEach(Candy.allCases.reversed()) { c in
                            HStack(spacing: 5) {
                                CandyView(candy: c).frame(width: 44, height: 44)
                                Text(c.name).font(F.bold(14)).foregroundStyle(C.ink).lineLimit(2).minimumScaleFactor(0.8).frame(maxWidth: .infinity, alignment: .leading)
                                ForEach(def.reels == 3 ? [0] : [0, 1, 2], id: \.self) { k in
                                    VStack(spacing: 0) {
                                        Text("×\(k + 3)").font(F.bold(10)).foregroundStyle(C.ink.opacity(0.5))
                                        Text(short(value(c, k))).lineLimit(1).minimumScaleFactor(0.8).font(F.bold(13)).foregroundStyle(def.dark)
                                    }
                                    .frame(width: 50)
                                }
                            }
                            .padding(6)
                            .background(RoundedRectangle(cornerRadius: 12).fill(.white))
                        }
                    }
                }
                .frame(maxHeight: 380)
                Text("Wild Star replaces any candy\(def.wildMult > 1 ? " and multiplies the line ×\(def.wildMult)" : "").\(def.cascade ? " Winning candies pop and new ones fall in; each cascade raises the multiplier by +\(def.multStep)." : "")")
                    .font(F.body(13)).foregroundStyle(C.ink.opacity(0.75)).multilineTextAlignment(.center)
                Button("Got it", action: close).buttonStyle(JellyButton(color: def.color, dark: def.dark, wide: true))
            }
            .padding(20)
            .background(RoundedRectangle(cornerRadius: 30).fill(C.cream))
            .overlay(RoundedRectangle(cornerRadius: 30).strokeBorder(def.color, lineWidth: 4))
            .padding(.horizontal, 18)
        }
    }

    private func value(_ c: Candy, _ k: Int) -> Int {
        let v = Double(c.pays[k]) * Double(bet) / Double(lines) * def.payScale * (c == .wild && def.wildMult > 1 ? Double(def.wildMult) : 1)
        return max(1, Int(v.rounded()))
    }
}
