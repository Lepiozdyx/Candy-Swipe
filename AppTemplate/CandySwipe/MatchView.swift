import SwiftUI

// MARK: - Model

enum Special: Equatable { case none, lineH, lineV, bomb, rainbow }

struct MTile: Identifiable, Equatable {
    let id: Int
    var kind: Int          // index into MatchView.kinds, -1 for the rainbow star
    var special: Special = .none
    var r: Int
    var c: Int
}

struct ScorePop: Identifiable { let id = UUID(); let text: String; let p: CGPoint; let color: Color }
struct Beam: Identifiable { let id = UUID(); let row: Bool; let index: Int }
struct Blast: Identifiable { let id = UUID(); let p: CGPoint }

/// Gummy Match: a match-3 round played in the Gummy Club.
/// A round costs coins up front and has a fixed number of moves; the score turns into coins at the end.
struct MatchView: View {
    @Environment(Store.self) private var store
    let def: BuildingDef

    static let n = 7
    static let movesPerRound = 20
    static let pointsPerBet = 1_700          // score needed to win back the entry fee
    static let kinds: [Candy] = [.heart, .bean, .wrap, .lolly, .donut, .bear]
    static let stars = [1_000, 2_000, 3_200]

    @State private var tiles: [MTile] = []
    @State private var nextID = 0
    @State private var availableSize: CGSize = .zero

    private var cell: CGFloat {
        guard availableSize != .zero else { return 48 }
        // Keep room for the header, controls, board trim and optional coin button.
        let height = availableSize.height - 310 - (lowCoins ? 58 : 0)
        let side = min(availableSize.width - 32 - 28, height)
        return max(1, min(52, (side / CGFloat(MatchView.n)).rounded(.down)))
    }

    @State private var betIndex = 0
    @State private var playing = false
    @State private var busy = false
    @State private var moves = MatchView.movesPerRound
    @State private var score = 0
    @State private var pops: [ScorePop] = []
    @State private var beams: [Beam] = []
    @State private var blasts: [Blast] = []
    @State private var clearing: Set<Int> = []
    @State private var banner: String?
    @State private var result: Int?
    @State private var boardFrame: CGRect = .zero
    @State private var hint: Set<Int> = []
    @State private var idle = 0
    @State private var swiped = false
    @State private var lowCoins = false
    @State private var rules = false

    var bet: Int { def.bets[betIndex] }
    var coinsSoFar: Int { Int((Double(score * bet) / Double(MatchView.pointsPerBet) * store.bonus(def)).rounded()) }

    var body: some View {
        GeometryReader { g in
            ZStack {
                CandySky(top: def.color.opacity(0.55), bottom: Color(hex: 0xFFE7C7))
                LinearGradient(colors: [def.color.opacity(0.35), .clear], startPoint: .top, endPoint: .center).ignoresSafeArea()

                VStack(spacing: g.size.height < 700 ? 8 : 10) {
                    topBar
                    Spacer(minLength: 0)
                    Text(def.slot).font(F.display(32)).candyTitle(def.dark).lineLimit(1).minimumScaleFactor(0.6)
                    Text(def.feature).font(F.bold(13)).foregroundStyle(def.dark)
                        .padding(.horizontal, 12).padding(.vertical, 4)
                        .background(Capsule().fill(.white.opacity(0.8)))
                    statusRow
                    board
                    controls
                    Spacer(minLength: 0)
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 8)

                if let r = result {
                    RoundResult(def: def, score: score, coins: r) { collect(r) }
                        .transition(.opacity.combined(with: .scale(scale: 1.15)))
                        .zIndex(2)
                }
                if rules {
                    MatchRules(def: def) { withAnimation(.spring(duration: 0.35)) { rules = false } }
                        .transition(.opacity).zIndex(3)
                }
            }
            .onChange(of: g.size, initial: true) { _, size in availableSize = size }
        }
        .onAppear { if tiles.isEmpty { newBoard() } }
        .task(id: idle) {
            hint = []
            try? await Task.sleep(for: .seconds(5))
            guard !Task.isCancelled, playing, !busy else { return }
            if let m = findMove() { withAnimation { hint = [m.0, m.1] } }
        }
    }

    // MARK: Parts

    private var topBar: some View {
        HStack(spacing: 10) {
            Button {
                guard !busy else { return }
                Sound.shared.play(.click)
                if playing { endRound() } else { store.go(.city) }
            } label: {
                Image(systemName: "house.fill").font(.system(size: 18, weight: .bold)).foregroundStyle(.white)
                    .frame(width: 42, height: 42)
                    .background(Circle().fill(def.dark)).overlay(Circle().strokeBorder(.white, lineWidth: 2))
            }
            .buttonStyle(PressScale())
            .accessibilityLabel(playing ? "End round" : "Back to the city")
            LevelBadge()
            Spacer(minLength: 4)
            CoinPill()
        }
        .padding(.top, 4)
    }

    private var statusRow: some View {
        HStack(spacing: 8) {
            stat("MOVES", "\(moves)", value: moves, tint: moves <= 3 && playing ? C.berry : def.dark)
            stat("SCORE", fmt(score), value: score, tint: C.chocoDark, wide: true)
            stat("COINS", fmt(coinsSoFar), value: coinsSoFar, tint: C.chocoDark, gold: true)
        }
    }

    private func stat(_ k: String, _ v: String, value: Int, tint: Color, wide: Bool = false, gold: Bool = false) -> some View {
        VStack(spacing: 0) {
            Text(k).font(F.bold(11)).foregroundStyle(.white.opacity(0.8))
            Text(v).font(F.display(21)).foregroundStyle(gold ? C.lemon : .white)
                .contentTransition(.numericText(value: Double(value)))
                .lineLimit(1).minimumScaleFactor(0.6)
        }
        .frame(maxWidth: wide ? .infinity : 96, minHeight: 50)
        .background(RoundedRectangle(cornerRadius: 14).fill(tint.opacity(0.9)))
        .overlay(RoundedRectangle(cornerRadius: 14).strokeBorder(gold ? C.gold : .white.opacity(0.7), lineWidth: 2))
        .animation(.snappy, value: value)
    }

    private var board: some View {
        let n = MatchView.n
        let side = cell * CGFloat(n)
        return ZStack(alignment: .topLeading) {
            ForEach(0..<(n * n), id: \.self) { i in
                RoundedRectangle(cornerRadius: 9)
                    .fill(Color(hex: (i / n + i % n) % 2 == 0 ? 0x2B2260 : 0x241C52))
                    .frame(width: cell - 3, height: cell - 3)
                    .position(x: CGFloat(i % n) * cell + cell / 2, y: CGFloat(i / n) * cell + cell / 2)
            }
            ForEach(tiles) { t in
                MatchTileView(tile: t, clearing: clearing.contains(t.id), hint: hint.contains(t.id))
                    .frame(width: cell, height: cell)
                    .position(x: CGFloat(t.c) * cell + cell / 2, y: CGFloat(t.r) * cell + cell / 2)
            }
            ForEach(beams) { b in
                Capsule()
                    .fill(LinearGradient(colors: [.white.opacity(0), .white, .white.opacity(0)], startPoint: b.row ? .leading : .top, endPoint: b.row ? .trailing : .bottom))
                    .shadow(color: C.lemon, radius: 8)
                    .frame(width: b.row ? side : cell * 0.5, height: b.row ? cell * 0.5 : side)
                    .position(x: b.row ? side / 2 : CGFloat(b.index) * cell + cell / 2, y: b.row ? CGFloat(b.index) * cell + cell / 2 : side / 2)
                    .transition(.opacity)
                    .allowsHitTesting(false)
            }
            ForEach(blasts) { b in
                Circle().strokeBorder(C.lemon, lineWidth: 6)
                    .background(Circle().fill(.white.opacity(0.35)))
                    .frame(width: cell * 3, height: cell * 3)
                    .position(b.p)
                    .transition(.scale(scale: 0.2).combined(with: .opacity))
                    .allowsHitTesting(false)
            }
            ForEach(pops) { p in
                Text(p.text).font(F.display(22)).foregroundStyle(.white)
                    .shadow(color: p.color, radius: 0, x: 0, y: 2).shadow(color: .black.opacity(0.4), radius: 3)
                    .position(p.p)
                    .transition(.asymmetric(insertion: .scale(scale: 0.3).combined(with: .opacity), removal: .move(edge: .top).combined(with: .opacity)))
                    .allowsHitTesting(false)
            }
            if let b = banner {
                Text(b).font(F.display(36)).candyTitle(def.dark)
                    .rotationEffect(.degrees(-6))
                    .position(x: side / 2, y: side / 2)
                    .transition(.scale(scale: 0.3).combined(with: .opacity))
                    .allowsHitTesting(false)
            }
            if !playing && result == nil {
                startCard.frame(width: side, height: side)
            }
        }
        .frame(width: side, height: side)
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .contentShape(Rectangle())
        .gesture(swipe)
        .onGeometryChange(for: CGRect.self) { $0.frame(in: .global) } action: { boardFrame = $0 }
        .padding(8)
        .background(RoundedRectangle(cornerRadius: 20).fill(Color(hex: 0x1A1440)))
        .padding(6)
        .background {
            ZStack {
                RoundedRectangle(cornerRadius: 26).fill(def.dark).offset(y: 5)
                RoundedRectangle(cornerRadius: 26).fill(LinearGradient(colors: [def.color, def.dark], startPoint: .top, endPoint: .bottom))
                RoundedRectangle(cornerRadius: 26).strokeBorder(.white.opacity(0.8), lineWidth: 3)
            }
        }
        .accessibilityLabel("Candy board")
    }

    private var startCard: some View {
        ZStack {
            Color.black.opacity(0.45)
            VStack(spacing: 10) {
                Text("\(MatchView.movesPerRound) moves").font(F.display(26)).foregroundStyle(.white)
                Text("Swipe a candy to swap it and match 3 or more. Your score turns into coins at the end of the round.")
                    .font(F.body(13, .medium)).foregroundStyle(.white.opacity(0.9)).multilineTextAlignment(.center)
                    .padding(.horizontal, 20)
                Button { startRound() } label: {
                    HStack(spacing: 6) { Text("PLAY"); CoinIcon(size: 22); Text(fmt(bet)) }
                }
                .buttonStyle(JellyButton(color: C.mint, dark: C.mintDeep, big: true))
            }
        }
        .transition(.opacity)
    }

    private var controls: some View {
        VStack(spacing: 10) {
            HStack(spacing: 14) {
                Button { withAnimation(.spring(duration: 0.35)) { rules = true } } label: {
                    Image(systemName: "info").font(.system(size: 18, weight: .black)).foregroundStyle(.white)
                        .frame(width: 44, height: 44).background(Circle().fill(C.sky)).overlay(Circle().strokeBorder(.white, lineWidth: 2))
                }
                .buttonStyle(PressScale())
                .accessibilityLabel("How to play")

                HStack(spacing: 6) {
                    step("minus", enabled: betIndex > 0 && !playing) { betIndex -= 1 }
                    VStack(spacing: 0) {
                        Text("ENTRY").font(F.bold(10)).foregroundStyle(C.ink.opacity(0.6))
                        HStack(spacing: 3) { CoinIcon(size: 16); Text(fmt(bet)).font(F.display(17)).foregroundStyle(C.ink) }
                    }
                    .frame(minWidth: 74)
                    step("plus", enabled: betIndex < def.bets.count - 1 && !playing) { betIndex += 1 }
                }
                .padding(4)
                .background(Capsule().fill(.white))
                .overlay(Capsule().strokeBorder(def.color, lineWidth: 2))
            }
            if lowCoins {
                Button {
                    lowCoins = false
                    store.add(coins: 3_000, from: CGPoint(x: boardFrame.midX, y: boardFrame.maxY))
                } label: {
                    HStack(spacing: 6) { Text("Get free coins").fixedSize(); CoinIcon(size: 20); Text("3,000") }
                }
                .buttonStyle(JellyButton(color: C.mint, dark: C.mintDeep))
                .transition(.scale.combined(with: .opacity))
            }
        }
    }

    private func step(_ icon: String, enabled: Bool, _ act: @escaping () -> Void) -> some View {
        Button {
            Sound.shared.play(.tick); Haptic.tap()
            withAnimation(.snappy) { act() }
        } label: {
            Image(systemName: icon).font(.system(size: 14, weight: .black)).foregroundStyle(.white)
                .frame(width: 34, height: 34).background(Circle().fill(enabled ? def.color : .gray.opacity(0.4)))
        }
        .buttonStyle(PressScale())
        .disabled(!enabled)
        .accessibilityLabel(icon == "plus" ? "Raise entry" : "Lower entry")
    }

    // MARK: Input

    private var swipe: some Gesture {
        DragGesture(minimumDistance: 6)
            .onChanged { v in
                guard !swiped, playing, !busy else { return }
                let dx = v.translation.width, dy = v.translation.height
                guard max(abs(dx), abs(dy)) > cell * 0.35 else { return }
                swiped = true
                let c = Int(v.startLocation.x / cell), r = Int(v.startLocation.y / cell)
                let (r2, c2) = abs(dx) > abs(dy) ? (r, c + (dx > 0 ? 1 : -1)) : (r + (dy > 0 ? 1 : -1), c)
                Task { @MainActor in await swap(r, c, r2, c2) }
            }
            .onEnded { _ in swiped = false }
    }

    // MARK: Board helpers

    private func inside(_ r: Int, _ c: Int) -> Bool { r >= 0 && c >= 0 && r < MatchView.n && c < MatchView.n }

    private func grid() -> [[Int?]] {
        var g = Array(repeating: Array(repeating: Int?.none, count: MatchView.n), count: MatchView.n)
        for (i, t) in tiles.enumerated() where inside(t.r, t.c) { g[t.r][t.c] = i }
        return g
    }

    private func make(_ kind: Int, _ r: Int, _ c: Int) -> MTile {
        nextID += 1
        return MTile(id: nextID, kind: kind, r: r, c: c)
    }

    private func newBoard() {
        let n = MatchView.n
        var kinds = Array(repeating: Array(repeating: 0, count: n), count: n)
        repeat {
            for r in 0..<n {
                for c in 0..<n {
                    var k: Int
                    repeat { k = Int.random(in: 0..<MatchView.kinds.count) } while
                        (c >= 2 && kinds[r][c - 1] == k && kinds[r][c - 2] == k) || (r >= 2 && kinds[r - 1][c] == k && kinds[r - 2][c] == k)
                    kinds[r][c] = k
                }
            }
        } while !MatchView.hasMove(kinds)
        var t: [MTile] = []
        for r in 0..<n { for c in 0..<n { t.append(make(kinds[r][c], r, c)) } }
        tiles = t
    }

    /// Runs of 3+ equal kinds. Each run is a list of tile indices plus its direction.
    private func runs() -> [(cells: [Int], row: Bool)] {
        let g = grid(), n = MatchView.n
        var out: [(cells: [Int], row: Bool)] = []
        func kind(_ r: Int, _ c: Int) -> Int { g[r][c].map { tiles[$0].kind } ?? -2 }
        for r in 0..<n {
            var c = 0
            while c < n {
                let k = kind(r, c); var e = c
                while e + 1 < n && kind(r, e + 1) == k { e += 1 }
                if k >= 0 && e - c >= 2 { out.append(((c...e).compactMap { g[r][$0] }, true)) }
                c = e + 1
            }
        }
        for c in 0..<n {
            var r = 0
            while r < n {
                let k = kind(r, c); var e = r
                while e + 1 < n && kind(e + 1, c) == k { e += 1 }
                if k >= 0 && e - r >= 2 { out.append(((r...e).compactMap { g[$0][c] }, false)) }
                r = e + 1
            }
        }
        return out
    }

    static func hasMove(_ k: [[Int]]) -> Bool { findMove(k) != nil }

    static func findMove(_ k: [[Int]]) -> ((Int, Int), (Int, Int))? {
        let n = k.count
        var g = k
        func line(_ r: Int, _ c: Int) -> Bool {
            let v = g[r][c]
            guard v >= 0 else { return false }
            var h = 1, x = c - 1
            while x >= 0 && g[r][x] == v { h += 1; x -= 1 }
            x = c + 1
            while x < n && g[r][x] == v { h += 1; x += 1 }
            var vv = 1, y = r - 1
            while y >= 0 && g[y][c] == v { vv += 1; y -= 1 }
            y = r + 1
            while y < n && g[y][c] == v { vv += 1; y += 1 }
            return h >= 3 || vv >= 3
        }
        for r in 0..<n {
            for c in 0..<n {
                for (dr, dc) in [(0, 1), (1, 0)] {
                    let r2 = r + dr, c2 = c + dc
                    guard r2 < n, c2 < n else { continue }
                    if g[r][c] == -1 || g[r2][c2] == -1 { return ((r, c), (r2, c2)) }
                    g[r][c] = k[r2][c2]; g[r2][c2] = k[r][c]
                    let ok = line(r, c) || line(r2, c2)
                    g[r][c] = k[r][c]; g[r2][c2] = k[r2][c2]
                    if ok { return ((r, c), (r2, c2)) }
                }
            }
        }
        return nil
    }

    private func kindGrid() -> [[Int]] {
        var k = Array(repeating: Array(repeating: -3, count: MatchView.n), count: MatchView.n)
        for t in tiles where inside(t.r, t.c) { k[t.r][t.c] = t.kind }
        return k
    }

    private func findMove() -> (Int, Int)? {
        guard let m = MatchView.findMove(kindGrid()) else { return nil }
        let g = grid()
        guard let a = g[m.0.0][m.0.1], let b = g[m.1.0][m.1.1] else { return nil }
        return (tiles[a].id, tiles[b].id)
    }

    private func center(_ r: Int, _ c: Int) -> CGPoint { CGPoint(x: CGFloat(c) * cell + cell / 2, y: CGFloat(r) * cell + cell / 2) }

    // MARK: Round

    private func startRound() {
        guard !playing else { return }
        guard store.spend(bet) else {
            withAnimation(.spring) { lowCoins = true }
            store.show(toast: "Not enough coins for this entry")
            return
        }
        Sound.shared.play(.whoosh); Haptic.tap()
        withAnimation(.spring(duration: 0.4)) {
            score = 0
            moves = MatchView.movesPerRound
            playing = true
            lowCoins = false
        }
        idle += 1
    }

    private func endRound() {
        playing = false
        hint = []
        Sound.shared.play(.win)
        withAnimation(.spring(duration: 0.45, bounce: 0.4)) { result = coinsSoFar }
    }

    private func collect(_ coins: Int) {
        withAnimation(.spring(duration: 0.35)) { result = nil }
        if coins > 0 {
            store.add(coins: coins, from: CGPoint(x: boardFrame.midX, y: boardFrame.midY))
            store.trackWin(coins)
        }
        withAnimation(.snappy) { score = 0; moves = MatchView.movesPerRound }
        if store.s.coins + coins < def.bets[0] { withAnimation(.spring) { lowCoins = true } }
    }

    // MARK: Swap and cascade

    @MainActor
    private func swap(_ r: Int, _ c: Int, _ r2: Int, _ c2: Int) async {
        guard inside(r, c), inside(r2, c2), !busy, playing else { return }
        let g = grid()
        guard let a = g[r][c], let b = g[r2][c2] else { return }
        busy = true
        idle += 1
        Haptic.soft()
        withAnimation(.spring(duration: 0.22)) {
            tiles[a].r = r2; tiles[a].c = c2
            tiles[b].r = r; tiles[b].c = c
        }
        try? await Task.sleep(for: .seconds(0.22))

        let ta = tiles[a], tb = tiles[b]
        var first: Set<Int> = []
        if ta.special == .rainbow || tb.special == .rainbow {
            let other = ta.special == .rainbow ? tb : ta
            if other.special == .rainbow {
                first = Set(tiles.map(\.id))
            } else {
                first = Set(tiles.filter { $0.kind == other.kind }.map(\.id)).union([ta.id, tb.id])
                // the rainbow itself is consumed without picking another colour
                if let i = tiles.firstIndex(where: { $0.id == (ta.special == .rainbow ? ta.id : tb.id) }) { tiles[i].special = .none; tiles[i].kind = -2 }
            }
        } else if ta.special != .none && tb.special != .none {
            first = [ta.id, tb.id]
        } else if runs().isEmpty {
            Sound.shared.play(.tick)
            withAnimation(.spring(duration: 0.22)) {
                tiles[a].r = r; tiles[a].c = c
                tiles[b].r = r2; tiles[b].c = c2
            }
            try? await Task.sleep(for: .seconds(0.22))
            busy = false
            return
        }

        withAnimation(.snappy) { moves -= 1 }
        store.add(xp: max(3, bet / 20))
        await cascade(first: first, preferred: [ta.id, tb.id])
        busy = false
        if moves <= 0 { endRound() } else { idle += 1 }
    }

    @MainActor
    private func cascade(first: Set<Int>, preferred: Set<Int>) async {
        var pending = first
        var prefer = preferred
        var combo = 0
        while true {
            let found = runs()
            if found.isEmpty && pending.isEmpty { break }

            // 1. decide which tiles become specials
            var created: [Int: Special] = [:]      // tile id -> new special
            var count: [Int: Int] = [:]
            for run in found { for i in run.cells { count[tiles[i].id, default: 0] += 1 } }
            for (id, k) in count where k >= 2 {
                if let i = tiles.firstIndex(where: { $0.id == id }), tiles[i].special == .none { created[id] = .bomb }
            }
            for run in found where run.cells.count >= 4 {
                let ids = run.cells.map { tiles[$0].id }
                guard !ids.contains(where: { created[$0] != nil }) else { continue }
                let free = run.cells.filter { tiles[$0].special == .none }
                guard !free.isEmpty else { continue }
                let pick = free.first { prefer.contains(tiles[$0].id) } ?? free[free.count / 2]
                created[tiles[pick].id] = run.cells.count >= 5 ? .rainbow : (run.row ? .lineH : .lineV)
            }

            // 2. collect the tiles to clear, then let specials blow up their area
            var clear = pending
            for run in found { for i in run.cells { clear.insert(tiles[i].id) } }
            for id in created.keys { clear.remove(id) }
            var queue = Array(clear)
            var fired: Set<Int> = []
            var newBeams: [Beam] = [], newBlasts: [Blast] = []
            while let id = queue.popLast() {
                guard !fired.contains(id), let t = tiles.first(where: { $0.id == id }), t.special != .none else { continue }
                fired.insert(id)
                var hit: [MTile] = []
                switch t.special {
                case .lineH: hit = tiles.filter { $0.r == t.r }; newBeams.append(Beam(row: true, index: t.r))
                case .lineV: hit = tiles.filter { $0.c == t.c }; newBeams.append(Beam(row: false, index: t.c))
                case .bomb: hit = tiles.filter { abs($0.r - t.r) <= 1 && abs($0.c - t.c) <= 1 }; newBlasts.append(Blast(p: center(t.r, t.c)))
                case .rainbow:
                    let common = Dictionary(grouping: tiles.filter { $0.kind >= 0 }, by: \.kind).max { $0.value.count < $1.value.count }?.key ?? 0
                    hit = tiles.filter { $0.kind == common }
                case .none: break
                }
                for h in hit where created[h.id] == nil && !clear.contains(h.id) {
                    clear.insert(h.id); queue.append(h.id)
                }
            }
            if clear.isEmpty && created.isEmpty { break }

            // 3. score
            let gained = clear.count * 10 * (combo + 1) + created.count * 30
            let pts = tiles.filter { clear.contains($0.id) }.map { center($0.r, $0.c) }
            let mid = pts.isEmpty ? CGPoint(x: cell * 3.5, y: cell * 3.5)
                : CGPoint(x: pts.map(\.x).reduce(0, +) / CGFloat(pts.count), y: pts.map(\.y).reduce(0, +) / CGFloat(pts.count))
            let pop = ScorePop(text: "+\(gained)", p: mid, color: combo > 0 ? C.berry : def.dark)
            withAnimation(.spring(duration: 0.3, bounce: 0.5)) {
                score += gained
                pops.append(pop)
                beams += newBeams
                blasts += newBlasts
            }
            if !newBeams.isEmpty || !newBlasts.isEmpty { Sound.shared.play(.bigWin); Haptic.heavy() }
            else { Sound.shared.play(combo == 0 ? .pop : .win); Haptic.tap() }
            if combo >= 1 {
                let words = ["Sweet!", "Yummy!", "Gummy-licious!", "Sugar-tastic!"]
                let word = words[min(combo - 1, words.count - 1)]
                withAnimation(.spring(duration: 0.35, bounce: 0.6)) { banner = word }
                Task { @MainActor in
                    try? await Task.sleep(for: .seconds(0.9))
                    if banner == word { withAnimation(.easeOut(duration: 0.25)) { banner = nil } }
                }
            }
            let popID = pop.id, beamIDs = Set(newBeams.map(\.id)), blastIDs = Set(newBlasts.map(\.id))
            Task { @MainActor in
                try? await Task.sleep(for: .seconds(0.7))
                withAnimation(.easeOut(duration: 0.3)) { pops.removeAll { $0.id == popID } }
            }
            Task { @MainActor in
                try? await Task.sleep(for: .seconds(0.3))
                withAnimation(.easeOut(duration: 0.25)) {
                    beams.removeAll { beamIDs.contains($0.id) }
                    blasts.removeAll { blastIDs.contains($0.id) }
                }
            }

            // 4. pop the candies and turn on new specials
            withAnimation(.easeIn(duration: 0.18)) { clearing = clear }
            withAnimation(.spring(duration: 0.35, bounce: 0.6)) {
                for (id, sp) in created {
                    if let i = tiles.firstIndex(where: { $0.id == id }) {
                        tiles[i].special = sp
                        if sp == .rainbow { tiles[i].kind = -1 }
                    }
                }
            }
            try? await Task.sleep(for: .seconds(0.2))
            var tr = Transaction(); tr.disablesAnimations = true
            withTransaction(tr) {
                tiles.removeAll { clear.contains($0.id) }
                clearing = []
            }

            // 5. gravity and refill from above
            await refill()
            combo += 1
            pending = []
            prefer = []
        }
        if !MatchView.hasMove(kindGrid()) { await shuffle() }
    }

    @MainActor
    private func refill() async {
        let n = MatchView.n
        var add: [MTile] = []
        var target: [Int: Int] = [:]   // tile id -> row
        for c in 0..<n {
            let col = tiles.filter { $0.c == c }.sorted { $0.r > $1.r }
            var r = n - 1
            for t in col { target[t.id] = r; r -= 1 }
            let missing = r + 1
            for k in 0..<missing {
                let t = make(Int.random(in: 0..<MatchView.kinds.count), -1 - k, c)
                add.append(t)
                target[t.id] = missing - 1 - k
            }
        }
        var tr = Transaction(); tr.disablesAnimations = true
        withTransaction(tr) { tiles += add }
        try? await Task.sleep(for: .milliseconds(16))
        withAnimation(.spring(duration: 0.38, bounce: 0.25)) {
            for i in tiles.indices { if let r = target[tiles[i].id] { tiles[i].r = r } }
        }
        try? await Task.sleep(for: .seconds(0.36))
    }

    @MainActor
    private func shuffle() async {
        withAnimation(.spring(duration: 0.35, bounce: 0.6)) { banner = "Shuffle!" }
        try? await Task.sleep(for: .seconds(0.5))
        var tries = 0
        repeat {
            var pool = tiles.filter { $0.special == .none }.map(\.kind).shuffled()
            for i in tiles.indices where tiles[i].special == .none { tiles[i].kind = pool.removeLast() }
            tries += 1
        } while (!runs().isEmpty || !MatchView.hasMove(kindGrid())) && tries < 50
        if tries >= 50 {
            withAnimation { newBoard() }
        }
        withAnimation(.easeOut(duration: 0.25)) { banner = nil }
    }
}

// MARK: - Tile

struct MatchTileView: View {
    let tile: MTile
    let clearing: Bool
    let hint: Bool

    var body: some View {
        GeometryReader { g in
            let s = g.size.width
            ZStack {
                if tile.special != .none {
                    Circle().fill(RadialGradient(colors: [.white.opacity(0.7), .clear], center: .center, startRadius: 0, endRadius: s * 0.5))
                        .phaseAnimator([0.8, 1.1]) { v, p in v.scaleEffect(p) } animation: { _ in .easeInOut(duration: 0.6) }
                }
                if tile.special == .rainbow || tile.kind == -1 {
                    CandyView(candy: .wild)
                        .phaseAnimator([0, 1]) { v, p in v.rotationEffect(.degrees(p == 1 ? 8 : -8)) } animation: { _ in .easeInOut(duration: 0.5) }
                } else if tile.kind >= 0 {
                    CandyView(candy: MatchView.kinds[tile.kind])
                }
                switch tile.special {
                case .lineH, .lineV:
                    VStack(spacing: s * 0.1) {
                        ForEach(0..<3, id: \.self) { _ in Capsule().fill(.white.opacity(0.9)).frame(width: s * 0.62, height: s * 0.07) }
                    }
                    .shadow(color: .black.opacity(0.3), radius: 1)
                    .rotationEffect(.degrees(tile.special == .lineV ? 90 : 0))
                case .bomb:
                    Circle().strokeBorder(AngularGradient(colors: [C.pink, C.lemon, C.mint, C.sky, C.grape, C.pink], center: .center), lineWidth: s * 0.08)
                        .padding(s * 0.02)
                    Image(systemName: "burst.fill").font(.system(size: s * 0.22, weight: .black)).foregroundStyle(C.lemon)
                        .shadow(color: .black.opacity(0.4), radius: 1)
                        .offset(x: s * 0.3, y: s * 0.3)
                default: EmptyView()
                }
            }
            .padding(s * 0.07)
        }
        .scaleEffect(clearing ? 1.35 : 1)
        .opacity(clearing ? 0 : 1)
        .phaseAnimator(hint ? [0, 1] : [0]) { v, p in v.scaleEffect(p == 1 ? 1.14 : 1) } animation: { _ in .easeInOut(duration: 0.45) }
    }
}

// MARK: - Result and rules

struct RoundResult: View {
    let def: BuildingDef
    let score: Int
    let coins: Int
    let collect: () -> Void
    @State private var start = Date()

    var body: some View {
        let stars = MatchView.stars.filter { score >= $0 }.count
        ZStack {
            Color.black.opacity(0.5).ignoresSafeArea()
            if stars >= 2 { Confetti(start: start).ignoresSafeArea().allowsHitTesting(false) }
            VStack(spacing: 12) {
                Text(stars == 3 ? "AMAZING!" : stars == 2 ? "GREAT ROUND!" : stars == 1 ? "NICE ROUND!" : "ROUND OVER").font(F.display(32)).candyTitle(def.dark)
                HStack(spacing: 8) {
                    ForEach(0..<3, id: \.self) { i in
                        CandyArt.starView.frame(width: i == 1 ? 70 : 54, height: i == 1 ? 70 : 54)
                            .saturation(i < stars ? 1 : 0).opacity(i < stars ? 1 : 0.35)
                            .offset(y: i == 1 ? -8 : 0)
                            .phaseAnimator(i < stars ? [0, 1] : [1]) { v, p in v.scaleEffect(p == 0 ? 0.3 : 1) } animation: { _ in .spring(duration: 0.5, bounce: 0.6).delay(Double(i) * 0.2) }
                    }
                }
                Text("Score \(fmt(score))").font(F.bold(18)).foregroundStyle(C.ink.opacity(0.7))
                HStack(spacing: 8) {
                    CoinIcon(size: 34)
                    Text("+\(fmt(coins))").font(F.display(34)).foregroundStyle(C.chocoDark)
                }
                Button("Collect", action: collect)
                    .buttonStyle(JellyButton(color: C.mint, dark: C.mintDeep, big: true))
            }
            .padding(26)
            .background(RoundedRectangle(cornerRadius: 32).fill(C.cream))
            .overlay(RoundedRectangle(cornerRadius: 32).strokeBorder(def.color, lineWidth: 5))
            .padding(.horizontal, 30)
        }
        .onAppear { start = Date() }
    }
}

struct MatchRules: View {
    let def: BuildingDef
    let close: () -> Void

    var body: some View {
        ZStack {
            Color.black.opacity(0.45).ignoresSafeArea().onTapGesture(perform: close)
            VStack(alignment: .leading, spacing: 12) {
                Text("How to play").font(F.display(28)).candyTitle(def.dark).frame(maxWidth: .infinity)
                rule(AnyView(CandyView(candy: .heart)), "Swipe a candy into its neighbour to make a line of 3 or more.")
                rule(AnyView(MatchTileView(tile: MTile(id: 0, kind: 0, special: .lineH, r: 0, c: 0), clearing: false, hint: false)), "Match 4 to make a Striped candy. It clears a whole row or column.")
                rule(AnyView(MatchTileView(tile: MTile(id: 0, kind: 1, special: .bomb, r: 0, c: 0), clearing: false, hint: false)), "Match in an L or T shape for a Gummy Bomb that clears a 3×3 area.")
                rule(AnyView(CandyView(candy: .wild)), "Match 5 for a Rainbow Star. Swap it with any candy to clear every candy of that colour.")
                Text("Each round costs its entry and gives \(MatchView.movesPerRound) moves. Cascades multiply your points. Every \(fmt(MatchView.pointsPerBet)) points pays back one full entry in virtual coins.")
                    .font(F.body(13, .medium)).foregroundStyle(C.ink.opacity(0.7))
                Button("Got it", action: close)
                    .buttonStyle(JellyButton(color: def.color, dark: def.dark, wide: true))
            }
            .padding(22)
            .background(RoundedRectangle(cornerRadius: 30).fill(C.cream))
            .overlay(RoundedRectangle(cornerRadius: 30).strokeBorder(def.color, lineWidth: 4))
            .padding(.horizontal, 22)
        }
    }

    private func rule(_ art: AnyView, _ text: String) -> some View {
        HStack(spacing: 12) {
            art.frame(width: 44, height: 44)
            Text(text).font(F.body(14, .medium)).foregroundStyle(C.ink)
        }
    }
}
