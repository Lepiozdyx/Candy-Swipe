import SwiftUI

// MARK: - Buildings

enum BuildingStyle { case stand, club, hall, factory, saloon, palace, grand }

struct BuildingDef: Identifiable {
    let id: Int
    let name: String
    let slot: String
    let tagline: String
    let feature: String
    let district: String
    let style: BuildingStyle
    let cost: Int
    let level: Int
    let reels: Int
    let bets: [Int]
    let cascade: Bool
    let multStep: Int
    let wildMult: Int
    let payScale: Double
    let color: Color
    let dark: Color
    /// Plot on the city map: x as a share of width, y in map points.
    let x: CGFloat
    let y: CGFloat
    /// true = match-3 game instead of a slot machine.
    var match = false

    static let all: [BuildingDef] = [
        BuildingDef(id: 0, name: "Lollipop Stand", slot: "Lollipop Lane", tagline: "A tiny kiosk where every sweet story begins.",
                    feature: "Classic 3×3 reels, 5 lines", district: "Caramel Street", style: .stand,
                    cost: 0, level: 1, reels: 3, bets: [50, 100, 200], cascade: false, multStep: 0, wildMult: 1, payScale: 3.6,
                    color: C.pink, dark: C.berry, x: 0.3, y: 1830),
        BuildingDef(id: 1, name: "Gummy Club", slot: "Gummy Match", tagline: "Neon lights and a dance floor where gummies line up in threes.",
                    feature: "Match 3 · 20 moves per round", district: "Gummy Quarter", style: .club,
                    cost: 8_000, level: 2, reels: 0, bets: [200, 500, 1000], cascade: true, multStep: 0, wildMult: 1, payScale: 1,
                    color: C.grape, dark: C.grapeDeep, x: 0.7, y: 1560, match: true),
        BuildingDef(id: 2, name: "Chocolate Factory", slot: "Cocoa Conveyor", tagline: "Smoking chimneys and rivers of melted chocolate.",
                    feature: "Cascades + Wild Star pays ×2", district: "Chocolate Riverside", style: .factory,
                    cost: 25_000, level: 4, reels: 5, bets: [250, 500, 1000], cascade: true, multStep: 1, wildMult: 2, payScale: 1.05,
                    color: C.choco, dark: C.chocoDark, x: 0.7, y: 1020),
        BuildingDef(id: 3, name: "Gingerbread Saloon", slot: "Ginger Gulch", tagline: "Icing on the roof, swing doors and a piano that never stops.",
                    feature: "Multiplier grows +2 per cascade", district: "Gingerbread Hills", style: .saloon,
                    cost: 60_000, level: 6, reels: 5, bets: [500, 1000, 2500], cascade: true, multStep: 2, wildMult: 2, payScale: 0.87,
                    color: C.caramel, dark: Color(hex: 0xB0571A), x: 0.3, y: 750),
        BuildingDef(id: 4, name: "Cotton Candy Palace", slot: "Cloud Nine", tagline: "Fluffy towers floating above the clouds.",
                    feature: "Wild ×3 and +2 cascades", district: "Cotton Cloud Heights", style: .palace,
                    cost: 150_000, level: 9, reels: 5, bets: [1000, 2500, 5000], cascade: true, multStep: 2, wildMult: 3, payScale: 0.67,
                    color: C.sky, dark: C.skyDeep, x: 0.7, y: 480),
        BuildingDef(id: 5, name: "Sugar Crown Grand", slot: "Royal Sugar Rush", tagline: "The brightest casino in town, crowned in gold.",
                    feature: "Wild ×3 and +3 cascades", district: "Sugar Crown Isle", style: .grand,
                    cost: 400_000, level: 12, reels: 5, bets: [2500, 5000, 10000], cascade: true, multStep: 3, wildMult: 3, payScale: 0.57,
                    color: C.gold, dark: C.goldDeep, x: 0.36, y: 210),
        BuildingDef(id: 6, name: "Bear Party Hall", slot: "Gummy Bear Party", tagline: "A disco ball, a bear on the roof and a party every night.",
                    feature: "5×3 reels with candy cascades", district: "Party Plaza", style: .hall,
                    cost: 15_000, level: 3, reels: 5, bets: [100, 250, 500], cascade: true, multStep: 1, wildMult: 1, payScale: 1.5,
                    color: C.orange, dark: Color(hex: 0xC8551A), x: 0.3, y: 1290)
    ]

    /// Buildings in unlock order (the order of the road through the city).
    static var ordered: [BuildingDef] { all.sorted { $0.level < $1.level } }

    func upgradeCost(to lvl: Int) -> Int { max(3_000, cost) * lvl * 3 / 5 }
}

// MARK: - State

struct GameState: Codable {
    var coins = 15_000
    var xp = 0
    var level = 1
    var built: [Int: Int] = [0: 1]
    var bankAt = Date()
    var giftAt = Date.distantPast
    var onboarded = false
    var spins = 0
    var biggestWin = 0
    var sound = true
    var haptics = true
    // cosmetics (virtual coins only)
    var piggy = "classic"
    var piggies: Set<String> = ["classic"]
    var theme = "meadow"
    var themes: Set<String> = ["meadow"]
    var decor: Set<String> = []
    // stats and daily quests
    var totalWon = 0
    var day = ""
    var daySpins = 0
    var dayWon = 0
    var dayBank = 0
    var dayBuild = 0
    var claimed: Set<Int> = []
    var chest = false

    init() {}

    init(from d: Decoder) throws {
        let c = try d.container(keyedBy: CodingKeys.self)
        let z = GameState()
        func v<T: Decodable>(_ k: CodingKeys, _ def: T) -> T { (try? c.decodeIfPresent(T.self, forKey: k)) ?? def }
        coins = v(.coins, z.coins); xp = v(.xp, z.xp); level = v(.level, z.level); built = v(.built, z.built)
        bankAt = v(.bankAt, z.bankAt); giftAt = v(.giftAt, z.giftAt); onboarded = v(.onboarded, z.onboarded)
        spins = v(.spins, z.spins); biggestWin = v(.biggestWin, z.biggestWin); sound = v(.sound, z.sound); haptics = v(.haptics, z.haptics)
        piggy = v(.piggy, z.piggy); piggies = v(.piggies, z.piggies); theme = v(.theme, z.theme); themes = v(.themes, z.themes)
        decor = v(.decor, z.decor); totalWon = v(.totalWon, z.totalWon); day = v(.day, z.day)
        daySpins = v(.daySpins, 0); dayWon = v(.dayWon, 0); dayBank = v(.dayBank, 0); dayBuild = v(.dayBuild, 0)
        claimed = v(.claimed, z.claimed); chest = v(.chest, false)
    }
}

enum Screen: Equatable { case onboarding, city, slot(Int) }

enum Tab: Int, CaseIterable { case city, progress, shop, settings }

struct CoinFlight: Identifiable {
    let id = UUID()
    let from: CGPoint
    let delay: Double
    let born = Date()
}

@Observable
final class Store {
    var s: GameState { didSet { save() } }
    var screen: Screen
    var displayCoins: Int
    var toast: String?
    var levelUp: Int?
    var flights: [CoinFlight] = []
    var coinTarget: CGPoint = CGPoint(x: 200, y: 60)
    var justBuilt: Int?
    var selected: Int?
    var tab: Tab = .city
    var shopSection = 0

    private static let key = "candyswipe.state.v1"

    init() {
        var st = GameState()
        if let d = UserDefaults.standard.data(forKey: Store.key), let v = try? JSONDecoder().decode(GameState.self, from: d) { st = v }
        #if DEBUG
        if let i = ProcessInfo.processInfo.arguments.firstIndex(of: "-demoTheme"), i + 1 < ProcessInfo.processInfo.arguments.count {
            st.theme = ProcessInfo.processInfo.arguments[i + 1]
        }
        if ProcessInfo.processInfo.arguments.contains("-demoState") {
            st.onboarded = true; st.level = 3; st.coins = 60_000; st.built = [0: 1, 1: 1]
        }
        #endif
        s = st
        displayCoins = st.coins
        screen = st.onboarded ? .city : .onboarding
        apply()
        rollDay()
    }

    private func save() {
        if let d = try? JSONEncoder().encode(s) { UserDefaults.standard.set(d, forKey: Store.key) }
    }

    func apply() {
        Sound.shared.enabled = s.sound
        Haptic.enabled = s.haptics
    }

    func go(_ sc: Screen) {
        withAnimation(.spring(duration: 0.5, bounce: 0.2)) { screen = sc }
    }

    func show(toast t: String) {
        withAnimation(.spring(duration: 0.4, bounce: 0.4)) { toast = t }
        let mine = t
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.4) {
            if self.toast == mine { withAnimation { self.toast = nil } }
        }
    }

    // MARK: Coins

    func spend(_ n: Int) -> Bool {
        guard s.coins >= n else { return false }
        s.coins -= n
        withAnimation(.snappy) { displayCoins = s.coins }
        return true
    }

    /// Adds coins; when `from` is given, coins fly to the counter first.
    func add(coins n: Int, from: CGPoint?) {
        guard n > 0 else { return }
        s.coins += n
        guard let from else { withAnimation(.snappy) { displayCoins = s.coins }; return }
        let count = min(14, 5 + n / 2_000)
        for i in 0..<count {
            let jitter = CGPoint(x: from.x + .random(in: -40...40), y: from.y + .random(in: -30...30))
            flights.append(CoinFlight(from: jitter, delay: Double(i) * 0.05))
        }
        let total = s.coins
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.75) {
            Sound.shared.play(.coin)
            withAnimation(.snappy(duration: 0.6)) { self.displayCoins = total }
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.6) {
            self.flights.removeAll { Date().timeIntervalSince($0.born) > 1.4 }
        }
    }

    // MARK: Level

    func need(_ l: Int) -> Int { 60 + (l - 1) * 90 }

    func add(xp n: Int) {
        s.xp += has("carousel") ? n * 5 / 4 : n
        while s.xp >= need(s.level) {
            s.xp -= need(s.level)
            s.level += 1
            let lvl = s.level
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
                withAnimation(.spring(duration: 0.5, bounce: 0.4)) { self.levelUp = lvl }
                Sound.shared.play(.bigWin)
                Haptic.success()
            }
        }
    }

    func levelReward(_ l: Int) -> Int { 1_000 * l }

    // MARK: City

    func level(of id: Int) -> Int { s.built[id] ?? 0 }

    func build(_ b: BuildingDef) {
        guard level(of: b.id) == 0, s.level >= b.level, spend(b.cost) else { return }
        s.built[b.id] = 1
        rollDay(); s.dayBuild += 1
        justBuilt = b.id
        Sound.shared.play(.build)
        Haptic.heavy()
        show(toast: "\(b.name) is open!")
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) { if self.justBuilt == b.id { self.justBuilt = nil } }
    }

    func upgrade(_ b: BuildingDef) {
        let l = level(of: b.id)
        guard l > 0, l < 5, spend(b.upgradeCost(to: l + 1)) else { return }
        s.built[b.id] = l + 1
        rollDay(); s.dayBuild += 1
        justBuilt = b.id
        Sound.shared.play(.build)
        Haptic.heavy()
        show(toast: "\(b.name) upgraded to level \(l + 1)")
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) { if self.justBuilt == b.id { self.justBuilt = nil } }
    }

    /// Payout bonus from building upgrades: +5% per level above 1.
    func bonus(_ b: BuildingDef) -> Double { 1 + 0.05 * Double(max(0, level(of: b.id) - 1)) + (has("statue") ? 0.05 : 0) }

    // MARK: Bank and gift

    var bankRate: Int {
        let base = 400 + s.built.values.reduce(0, +) * 150
        return has("wheel") ? base * 5 / 4 : base
    }
    var bankCap: Int { bankRate * 4 }
    func bank(at d: Date) -> Int { min(bankCap, Int(d.timeIntervalSince(s.bankAt) / 3600 * Double(bankRate))) }

    func collectBank(from p: CGPoint) {
        let n = bank(at: Date())
        guard n > 0 else { return }
        s.bankAt = Date()
        rollDay(); s.dayBank += 1
        add(coins: n, from: p)
        Haptic.success()
    }

    static let giftEvery: TimeInterval = 3 * 3600
    var giftAmount: Int {
        let base = 2_000 + s.level * 250
        return has("fountain") ? base * 3 / 2 : base
    }
    func giftLeft(at d: Date) -> TimeInterval { max(0, s.giftAt.addingTimeInterval(Store.giftEvery).timeIntervalSince(d)) }

    func collectGift(from p: CGPoint) {
        guard giftLeft(at: Date()) == 0 else { return }
        s.giftAt = Date()
        add(coins: giftAmount, from: p)
        Sound.shared.play(.win)
        Haptic.success()
    }

    // MARK: Shop

    var skin: PiggySkin { PiggySkin.all.first { $0.id == s.piggy } ?? PiggySkin.all[0] }
    var mapTheme: MapTheme { MapTheme.all.first { $0.id == s.theme } ?? MapTheme.all[0] }
    func has(_ decor: String) -> Bool { s.decor.contains(decor) }

    /// Buys an item with virtual coins. Returns false when there are not enough coins.
    @discardableResult
    func buy(_ id: String, price: Int, name: String, kind: Int) -> Bool {
        guard spend(price) else {
            show(toast: "You need \(fmt(price - s.coins)) more coins")
            Haptic.tap()
            return false
        }
        switch kind {
        case 0: s.piggies.insert(id); s.piggy = id
        case 1: s.themes.insert(id); s.theme = id
        default: s.decor.insert(id)
        }
        Sound.shared.play(.build)
        Haptic.success()
        show(toast: "\(name) is yours!")
        return true
    }

    // MARK: Daily quests

    static func dayKey(_ d: Date) -> String {
        let c = Calendar.current.dateComponents([.year, .month, .day], from: d)
        return "\(c.year!)-\(c.month!)-\(c.day!)"
    }

    func rollDay() {
        let today = Store.dayKey(Date())
        guard s.day != today else { return }
        s.day = today
        s.daySpins = 0; s.dayWon = 0; s.dayBank = 0; s.dayBuild = 0
        s.claimed = []; s.chest = false
    }

    func trackSpin() { rollDay(); s.spins += 1; s.daySpins += 1 }
    func trackWin(_ n: Int) { rollDay(); s.totalWon += n; s.dayWon += n; s.biggestWin = max(s.biggestWin, n) }

    func progress(_ q: Quest) -> Int { min(q.goal, q.value(s)) }
    func canClaim(_ q: Quest) -> Bool { !s.claimed.contains(q.id) && q.value(s) >= q.goal }
    var allClaimed: Bool { Quest.all.allSatisfy { s.claimed.contains($0.id) } }
    var questBadge: Bool { Quest.all.contains { canClaim($0) } || (allClaimed && !s.chest) }

    func claim(_ q: Quest, from p: CGPoint) {
        rollDay()
        guard canClaim(q) else { return }
        s.claimed.insert(q.id)
        add(coins: q.reward, from: p)
        Sound.shared.play(.win)
        Haptic.success()
    }

    static let chestReward = 5_000
    func claimChest(from p: CGPoint) {
        guard allClaimed, !s.chest else { return }
        s.chest = true
        add(coins: Store.chestReward, from: p)
        Sound.shared.play(.bigWin)
        Haptic.success()
    }
}

struct Quest: Identifiable {
    let id: Int
    let title: String
    let icon: String
    let goal: Int
    let reward: Int
    let value: (GameState) -> Int

    static let all: [Quest] = [
        Quest(id: 0, title: "Spin 25 times", icon: "arrow.down.circle.fill", goal: 25, reward: 1_500) { $0.daySpins },
        Quest(id: 1, title: "Win 5,000 coins", icon: "star.circle.fill", goal: 5_000, reward: 2_500) { $0.dayWon },
        Quest(id: 2, title: "Collect the Piggy Bank", icon: "banknote.fill", goal: 1, reward: 1_000) { $0.dayBank },
        Quest(id: 3, title: "Build or upgrade a casino", icon: "hammer.circle.fill", goal: 1, reward: 2_000) { $0.dayBuild }
    ]
}
