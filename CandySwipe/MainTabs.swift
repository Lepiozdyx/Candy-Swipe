import SwiftUI

// MARK: - Main view with the tab bar

struct MainView: View {
    @Environment(Store.self) private var store

    var body: some View {
        ZStack(alignment: .bottom) {
            Group {
                switch store.tab {
                case .city: CityView()
                case .progress: ProgressPage()
                case .shop: ShopPage()
                case .settings: SettingsPage()
                }
            }
            .transition(.opacity)

            if store.selected == nil {
                TabBar()
                    .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
        .animation(.spring(duration: 0.3), value: store.tab)
        .onAppear { store.rollDay() }
    }
}

struct TabBar: View {
    @Environment(Store.self) private var store

    private let items: [(Tab, String, String)] = [
        (.city, "house.fill", "City"),
        (.progress, "trophy.fill", "Progress"),
        (.shop, "bag.fill", "Shop"),
        (.settings, "gearshape.fill", "Settings")
    ]

    var body: some View {
        HStack(spacing: 0) {
            ForEach(items, id: \.0) { it in
                let on = store.tab == it.0
                Button {
                    guard !on else { return }
                    Sound.shared.play(.click); Haptic.tap()
                    store.tab = it.0
                } label: {
                    VStack(spacing: 3) {
                        ZStack(alignment: .topTrailing) {
                            Image(systemName: it.1).font(.system(size: on ? 22 : 19, weight: .bold))
                                .foregroundStyle(on ? .white : C.grape.opacity(0.75))
                                .frame(width: 48, height: 34)
                                .background(Capsule().fill(on ? AnyShapeStyle(LinearGradient(colors: [C.pink, C.berry], startPoint: .top, endPoint: .bottom)) : AnyShapeStyle(.clear)))
                                .offset(y: on ? -4 : 0)
                            if it.0 == .progress && store.questBadge {
                                Circle().fill(C.lemon).frame(width: 12, height: 12)
                                    .overlay(Circle().strokeBorder(.white, lineWidth: 2))
                                    .offset(x: 2, y: -4)
                            }
                        }
                        Text(it.2).font(F.bold(11)).foregroundStyle(on ? C.berry : C.grape.opacity(0.75))
                    }
                    .frame(maxWidth: .infinity)
                    .contentShape(Rectangle())
                    .animation(.spring(duration: 0.35, bounce: 0.5), value: on)
                }
                .buttonStyle(PressScale())
                .accessibilityLabel(it.2)
                .accessibilityAddTraits(on ? .isSelected : [])
            }
        }
        .padding(.horizontal, 8).padding(.top, 10).padding(.bottom, 6)
        .background(
            RoundedRectangle(cornerRadius: 28)
                .fill(.white.opacity(0.95))
                .shadow(color: C.berry.opacity(0.25), radius: 12, y: 4)
        )
        .overlay(RoundedRectangle(cornerRadius: 28).strokeBorder(C.pink.opacity(0.35), lineWidth: 2))
        .padding(.horizontal, 14)
        .padding(.bottom, 2)
    }
}

/// Title row shared by the progress, shop and settings pages.
struct PageHeader: View {
    let title: String
    var color: Color = C.berry
    var body: some View {
        HStack {
            Text(title).font(F.display(30)).candyTitle(color)
            Spacer()
            CoinPill()
        }
        .padding(.horizontal, 18).padding(.top, 6)
    }
}

struct PageBackground: View {
    var top: Color
    var body: some View {
        CandySky(top: top.opacity(0.5), bottom: Color(hex: 0xFFE7C7))
    }
}

// MARK: - Progress

struct ProgressPage: View {
    @Environment(Store.self) private var store

    var completion: Double {
        let built = Double(store.s.built.values.reduce(0, +)) / Double(BuildingDef.all.count * 5)
        let decor = Double(store.s.decor.count) / Double(DecorDef.all.count)
        let skins = Double(store.s.piggies.count) / Double(PiggySkin.all.count)
        let themes = Double(store.s.themes.count) / Double(MapTheme.all.count)
        return built * 0.55 + decor * 0.2 + skins * 0.15 + themes * 0.1
    }

    var body: some View {
        ZStack {
            PageBackground(top: C.grape)
            VStack(spacing: 0) {
                PageHeader(title: "Progress", color: C.grapeDeep)
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 16) {
                        levelCard
                        questsCard
                        statsCard
                        casinosCard
                    }
                    .padding(.horizontal, 16).padding(.top, 10).padding(.bottom, 110)
                }
            }
        }
    }

    private var levelCard: some View {
        let p = Double(store.s.xp) / Double(store.need(store.s.level))
        return HStack(spacing: 16) {
            ZStack {
                Circle().stroke(C.grape.opacity(0.18), lineWidth: 12)
                Circle().trim(from: 0, to: completion)
                    .stroke(AngularGradient(colors: [C.pink, C.lemon, C.mint, C.sky, C.grape, C.pink], center: .center), style: StrokeStyle(lineWidth: 12, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                VStack(spacing: 0) {
                    Text("\(Int((completion * 100).rounded()))%").font(F.display(26)).foregroundStyle(C.grapeDeep)
                    Text("CITY").font(F.bold(10)).tracking(1.5).foregroundStyle(C.grape)
                }
            }
            .frame(width: 104, height: 104)
            .animation(.spring, value: completion)

            VStack(alignment: .leading, spacing: 8) {
                HStack(spacing: 6) {
                    ZStack {
                        CandyArt.starView.frame(width: 36, height: 36)
                        Text("\(store.s.level)").font(F.display(14)).foregroundStyle(.white).shadow(color: C.berry, radius: 0, y: 1)
                    }
                    Text("Level \(store.s.level)").font(F.display(22)).foregroundStyle(C.ink)
                }
                ZStack(alignment: .leading) {
                    Capsule().fill(C.grape.opacity(0.15))
                    GeometryReader { g in
                        Capsule().fill(LinearGradient(colors: [C.mint, Color(hex: 0x8CF5D9)], startPoint: .top, endPoint: .bottom))
                            .frame(width: max(12, g.size.width * p))
                    }
                }
                .frame(height: 14)
                Text("\(store.s.xp) / \(store.need(store.s.level)) XP · next reward \(fmt(store.levelReward(store.s.level + 1)))")
                    .font(F.body(12, .medium)).foregroundStyle(C.ink.opacity(0.65))
                if let next = BuildingDef.all.first(where: { $0.level > store.s.level }) {
                    Text("Level \(next.level) unlocks \(next.name)").font(F.bold(12)).foregroundStyle(next.dark)
                }
            }
        }
        .card()
    }

    private var questsCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Label("Daily quests", systemImage: "calendar").font(F.display(19)).foregroundStyle(C.ink)
                Spacer()
                TimelineView(.periodic(from: .now, by: 30)) { tl in
                    let end = Calendar.current.startOfDay(for: tl.date).addingTimeInterval(86_400)
                    let left = Int(end.timeIntervalSince(tl.date))
                    Text("New in \(left / 3600)h \((left % 3600) / 60)m").font(F.bold(11)).foregroundStyle(C.grape)
                        .padding(.horizontal, 8).padding(.vertical, 3)
                        .background(Capsule().fill(C.grape.opacity(0.12)))
                }
            }
            ForEach(Quest.all) { q in QuestRow(quest: q) }
            ChestRow()
        }
        .card()
    }

    private var statsCard: some View {
        let skins = store.s.piggies.count + store.s.themes.count + store.s.decor.count
        let total = PiggySkin.all.count + MapTheme.all.count + DecorDef.all.count
        let stats: [(String, String, String, Color)] = [
            ("arrow.down.circle.fill", "Spins", fmt(store.s.spins), C.pink),
            ("crown.fill", "Biggest win", fmt(store.s.biggestWin), C.goldDeep),
            ("sparkles", "Total won", short(store.s.totalWon), C.mintDeep),
            ("building.2.fill", "Casinos", "\(store.s.built.count) / \(BuildingDef.all.count)", C.grape),
            ("bag.fill", "Collection", "\(skins) / \(total)", C.skyDeep),
            ("star.fill", "Upgrades", "\(store.s.built.values.reduce(0, +)) / \(BuildingDef.all.count * 5)", C.orange)
        ]
        return VStack(alignment: .leading, spacing: 12) {
            Label("Stats", systemImage: "chart.bar.fill").font(F.display(19)).foregroundStyle(C.ink)
            LazyVGrid(columns: [GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10), GridItem(.flexible())], spacing: 10) {
                ForEach(stats, id: \.1) { s in
                    VStack(spacing: 4) {
                        Image(systemName: s.0).font(.system(size: 18, weight: .bold)).foregroundStyle(s.3)
                        Text(s.2).font(F.display(16)).foregroundStyle(C.ink).lineLimit(1).minimumScaleFactor(0.6)
                        Text(s.1).font(F.body(11, .medium)).foregroundStyle(C.ink.opacity(0.6))
                    }
                    .frame(maxWidth: .infinity).padding(.vertical, 10)
                    .background(RoundedRectangle(cornerRadius: 16).fill(s.3.opacity(0.1)))
                }
            }
        }
        .card()
    }

    private var casinosCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("Casinos", systemImage: "building.columns.fill").font(F.display(19)).foregroundStyle(C.ink)
            ForEach(BuildingDef.ordered) { b in
                let lvl = store.level(of: b.id)
                HStack(spacing: 12) {
                    BuildingArt(style: b.style, animated: false).frame(width: 52, height: 52)
                        .saturation(lvl > 0 ? 1 : 0).opacity(lvl > 0 ? 1 : 0.45)
                    VStack(alignment: .leading, spacing: 3) {
                        Text(b.name).font(F.bold(15)).foregroundStyle(C.ink)
                        if lvl > 0 {
                            HStack(spacing: 2) {
                                ForEach(0..<5, id: \.self) { i in
                                    Image(systemName: "star.fill").font(.system(size: 11, weight: .black))
                                        .foregroundStyle(i < lvl ? C.lemon : C.ink.opacity(0.15))
                                }
                            }
                        } else {
                            Text(store.s.level >= b.level ? "Ready to build" : "Unlocks at level \(b.level)")
                                .font(F.body(12, .medium)).foregroundStyle(store.s.level >= b.level ? C.mintDeep : C.ink.opacity(0.5))
                        }
                    }
                    Spacer()
                    Text(b.slot).font(F.bold(11)).foregroundStyle(b.dark)
                        .padding(.horizontal, 8).padding(.vertical, 4)
                        .background(Capsule().fill(b.color.opacity(0.15)))
                }
            }
        }
        .card()
    }
}

struct QuestRow: View {
    @Environment(Store.self) private var store
    let quest: Quest
    @State private var frame: CGRect = .zero

    var body: some View {
        let p = store.progress(quest)
        let done = store.s.claimed.contains(quest.id)
        let ready = store.canClaim(quest)
        HStack(spacing: 12) {
            Image(systemName: done ? "checkmark.circle.fill" : quest.icon)
                .font(.system(size: 24, weight: .bold))
                .foregroundStyle(done ? C.mintDeep : C.pink)
                .frame(width: 34)
            VStack(alignment: .leading, spacing: 5) {
                Text(quest.title).font(F.bold(14)).foregroundStyle(C.ink.opacity(done ? 0.5 : 1)).strikethrough(done)
                ZStack(alignment: .leading) {
                    Capsule().fill(C.pink.opacity(0.15))
                    GeometryReader { g in
                        Capsule().fill(LinearGradient(colors: [C.pink, C.berry], startPoint: .leading, endPoint: .trailing))
                            .frame(width: max(8, g.size.width * Double(p) / Double(quest.goal)))
                    }
                }
                .frame(height: 8)
                Text("\(short(p)) / \(short(quest.goal))").font(F.body(11, .medium)).foregroundStyle(C.ink.opacity(0.55))
            }
            Spacer(minLength: 6)
            Button {
                store.claim(quest, from: CGPoint(x: frame.midX, y: frame.midY))
            } label: {
                HStack(spacing: 3) {
                    if done { Image(systemName: "checkmark") } else { CoinIcon(size: 16); Text(short(quest.reward)) }
                }
                .font(F.bold(13)).foregroundStyle(.white)
                .frame(width: 78, height: 34)
                .background(Capsule().fill(ready ? AnyShapeStyle(LinearGradient(colors: [C.mint, C.mintDeep], startPoint: .top, endPoint: .bottom))
                                                 : AnyShapeStyle(done ? C.mintDeep.opacity(0.5) : Color.gray.opacity(0.35))))
                .scaleEffect(ready ? 1.05 : 1)
            }
            .buttonStyle(PressScale())
            .disabled(!ready)
            .onGeometryChange(for: CGRect.self) { $0.frame(in: .global) } action: { frame = $0 }
            .phaseAnimator(ready ? [0, 1] : [0]) { v, ph in v.rotationEffect(.degrees(ph == 1 ? 3 : -3)) } animation: { _ in .easeInOut(duration: 0.25) }
        }
    }
}

struct ChestRow: View {
    @Environment(Store.self) private var store
    @State private var frame: CGRect = .zero

    var body: some View {
        let ready = store.allClaimed && !store.s.chest
        let count = Quest.all.filter { store.s.claimed.contains($0.id) }.count
        HStack(spacing: 12) {
            Image(systemName: store.s.chest ? "shippingbox.and.arrow.backward.fill" : "shippingbox.fill")
                .font(.system(size: 28, weight: .bold)).foregroundStyle(C.goldDeep)
                .phaseAnimator(ready ? [0, 1] : [0]) { v, ph in v.scaleEffect(ph == 1 ? 1.15 : 1) } animation: { _ in .spring(duration: 0.5, bounce: 0.6) }
            VStack(alignment: .leading, spacing: 2) {
                Text("Sweet Chest").font(F.display(16)).foregroundStyle(C.ink)
                Text(store.s.chest ? "Opened today. See you tomorrow!" : "Finish all quests: \(count)/\(Quest.all.count)")
                    .font(F.body(12, .medium)).foregroundStyle(C.ink.opacity(0.6))
            }
            Spacer()
            Button {
                store.claimChest(from: CGPoint(x: frame.midX, y: frame.midY))
            } label: {
                HStack(spacing: 3) { CoinIcon(size: 16); Text(short(Store.chestReward)) }
                    .font(F.bold(13)).foregroundStyle(.white)
                    .frame(width: 78, height: 34)
                    .background(Capsule().fill(ready ? AnyShapeStyle(LinearGradient(colors: [C.lemon, C.goldDeep], startPoint: .top, endPoint: .bottom)) : AnyShapeStyle(Color.gray.opacity(0.35))))
            }
            .buttonStyle(PressScale())
            .disabled(!ready)
            .onGeometryChange(for: CGRect.self) { $0.frame(in: .global) } action: { frame = $0 }
        }
        .padding(12)
        .background(RoundedRectangle(cornerRadius: 16).fill(C.lemon.opacity(0.2)))
        .overlay(RoundedRectangle(cornerRadius: 16).strokeBorder(C.gold.opacity(0.6), style: StrokeStyle(lineWidth: 2, dash: [6, 4])))
    }
}

// MARK: - Shop

struct ShopPage: View {
    @Environment(Store.self) private var store
    private let sections = ["Piggies", "Themes", "Decor"]

    var body: some View {
        @Bindable var store = store
        ZStack {
            PageBackground(top: C.pink)
            VStack(spacing: 0) {
                PageHeader(title: "Shop")
                HStack(spacing: 6) {
                    ForEach(sections.indices, id: \.self) { i in
                        let on = store.shopSection == i
                        Button {
                            Sound.shared.play(.click)
                            withAnimation(.spring(duration: 0.35)) { store.shopSection = i }
                        } label: {
                            Text(sections[i]).font(F.bold(15))
                                .foregroundStyle(on ? .white : C.berry)
                                .frame(maxWidth: .infinity).padding(.vertical, 9)
                                .background(Capsule().fill(on ? C.berry : .clear))
                        }
                        .buttonStyle(PressScale())
                    }
                }
                .padding(4)
                .background(Capsule().fill(.white.opacity(0.85)))
                .padding(.horizontal, 16).padding(.top, 10)

                ScrollView(showsIndicators: false) {
                    LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible())], spacing: 12) {
                        switch store.shopSection {
                        case 0:
                            ForEach(PiggySkin.all) { k in
                                ShopCard(name: k.name, blurb: k.blurb, price: k.price, color: C.pink,
                                         owned: store.s.piggies.contains(k.id), equipped: store.s.piggy == k.id,
                                         buy: { store.buy(k.id, price: k.price, name: k.name, kind: 0) },
                                         equip: { store.s.piggy = k.id }) {
                                    BuildingArt(style: nil, skin: k).frame(width: 120, height: 120)
                                }
                            }
                        case 1:
                            ForEach(MapTheme.all) { th in
                                ShopCard(name: th.name, blurb: th.blurb, price: th.price, color: C.grape,
                                         owned: store.s.themes.contains(th.id), equipped: store.s.theme == th.id,
                                         buy: { store.buy(th.id, price: th.price, name: th.name, kind: 1) },
                                         equip: { store.s.theme = th.id }) {
                                    ThemeSwatch(theme: th).frame(width: 130, height: 110)
                                        .clipShape(RoundedRectangle(cornerRadius: 16))
                                        .overlay(RoundedRectangle(cornerRadius: 16).strokeBorder(.white, lineWidth: 3))
                                }
                            }
                        default:
                            ForEach(DecorDef.all) { d in
                                ShopCard(name: d.name, blurb: d.perk, price: d.price, color: d.color,
                                         owned: store.s.decor.contains(d.id), equipped: store.s.decor.contains(d.id),
                                         equippedLabel: "IN CITY",
                                         buy: { store.buy(d.id, price: d.price, name: d.name, kind: 2) },
                                         equip: {}) {
                                    DecorArt(id: d.id).frame(width: 120, height: 120)
                                }
                            }
                        }
                    }
                    .padding(.horizontal, 16).padding(.top, 14).padding(.bottom, 12)
                    Text("Everything here is bought with virtual coins you win in the game. No real money.")
                        .font(F.body(12, .medium)).foregroundStyle(C.ink.opacity(0.55)).multilineTextAlignment(.center)
                        .padding(.horizontal, 30).padding(.bottom, 110)
                }
            }
        }
    }
}

struct ShopCard<Art: View>: View {
    let name: String
    let blurb: String
    let price: Int
    let color: Color
    let owned: Bool
    let equipped: Bool
    var equippedLabel = "EQUIPPED"
    let buy: () -> Bool
    let equip: () -> Void
    @ViewBuilder let art: () -> Art
    @State private var pop = false

    init(name: String, blurb: String, price: Int, color: Color, owned: Bool, equipped: Bool, equippedLabel: String = "EQUIPPED",
         buy: @escaping () -> Bool, equip: @escaping () -> Void, @ViewBuilder art: @escaping () -> Art) {
        self.name = name; self.blurb = blurb; self.price = price; self.color = color
        self.owned = owned; self.equipped = equipped; self.equippedLabel = equippedLabel
        self.buy = buy; self.equip = equip; self.art = art
    }

    var body: some View {
        VStack(spacing: 6) {
            ZStack {
                Circle().fill(RadialGradient(colors: [color.opacity(0.3), .clear], center: .center, startRadius: 0, endRadius: 70))
                art()
                if pop { Confetti(start: Date(), count: 30).frame(width: 160, height: 160).allowsHitTesting(false) }
            }
            .frame(height: 120)
            .scaleEffect(pop ? 1.1 : 1)
            Text(name).font(F.display(15)).foregroundStyle(C.ink).lineLimit(1).minimumScaleFactor(0.7)
            Text(blurb).font(F.body(11, .medium)).foregroundStyle(C.ink.opacity(0.6))
                .multilineTextAlignment(.center).lineLimit(2, reservesSpace: true)
            button
        }
        .padding(10)
        .background(RoundedRectangle(cornerRadius: 22).fill(.white))
        .overlay(RoundedRectangle(cornerRadius: 22).strokeBorder(equipped ? color : color.opacity(0.2), lineWidth: equipped ? 3 : 1.5))
        .shadow(color: color.opacity(0.15), radius: 6, y: 3)
    }

    @ViewBuilder private var button: some View {
        if equipped {
            Label(equippedLabel, systemImage: "checkmark").font(F.bold(13)).foregroundStyle(color)
                .frame(maxWidth: .infinity, minHeight: 36)
                .background(Capsule().fill(color.opacity(0.12)))
        } else if owned {
            Button {
                Sound.shared.play(.pop); Haptic.tap()
                withAnimation(.spring(duration: 0.35)) { equip() }
            } label: {
                Text("USE").font(F.bold(14)).foregroundStyle(.white)
                    .frame(maxWidth: .infinity, minHeight: 36)
                    .background(Capsule().fill(color))
            }
            .buttonStyle(PressScale())
        } else {
            Button {
                if buy() {
                    withAnimation(.spring(duration: 0.4, bounce: 0.6)) { pop = true }
                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.6) { withAnimation { pop = false } }
                }
            } label: {
                HStack(spacing: 4) { CoinIcon(size: 18); Text(fmt(price)) }
                    .font(F.bold(14)).foregroundStyle(.white)
                    .frame(maxWidth: .infinity, minHeight: 36)
                    .background(Capsule().fill(LinearGradient(colors: [C.pink, C.berry], startPoint: .top, endPoint: .bottom)))
            }
            .buttonStyle(PressScale())
        }
    }
}

// MARK: - Settings

struct SettingsPage: View {
    @Environment(Store.self) private var store
    @State private var confirm = false

    var body: some View {
        @Bindable var store = store
        ZStack {
            PageBackground(top: C.sky)
            VStack(spacing: 0) {
                PageHeader(title: "Settings", color: C.skyDeep)
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 16) {
                        VStack(spacing: 0) {
                            row("speaker.wave.2.fill", C.pink) { Toggle("Sound", isOn: $store.s.sound) }
                            Divider().padding(.leading, 50)
                            row("iphone.radiowaves.left.and.right", C.grape) { Toggle("Vibration", isOn: $store.s.haptics) }
                        }
                        .font(F.bold(17)).foregroundStyle(C.ink).tint(C.mint)
                        .card(padding: 6)
                        .onChange(of: store.s.sound) { store.apply() }
                        .onChange(of: store.s.haptics) { store.apply() }

                        VStack(spacing: 0) {
                            Button { store.go(.onboarding) } label: {
                                row("play.rectangle.fill", C.sky) { HStack { Text("Watch intro again"); Spacer(); Image(systemName: "chevron.right").foregroundStyle(C.ink.opacity(0.3)) } }
                            }
                            Divider().padding(.leading, 50)
                            Button {
                                if confirm {
                                    store.s = GameState(); store.s.onboarded = true
                                    store.rollDay()
                                    store.displayCoins = store.s.coins
                                    confirm = false
                                    store.tab = .city
                                    store.show(toast: "Fresh start! 15,000 coins")
                                } else { withAnimation { confirm = true } }
                            } label: {
                                row("arrow.counterclockwise", C.berry) {
                                    HStack { Text(confirm ? "Tap again to reset" : "Reset progress").foregroundStyle(confirm ? C.berry : C.ink); Spacer() }
                                }
                            }
                        }
                        .font(F.bold(17)).foregroundStyle(C.ink)
                        .buttonStyle(.plain)
                        .card(padding: 6)

                        VStack(spacing: 8) {
                            BuildingArt(style: nil, skin: store.skin).frame(width: 110, height: 110)
                            Text("Candy Swipe Casino").font(F.display(20)).candyTitle()
                            Text("A sweet casino town game played with virtual coins only. There is no real money, no prizes and no cash-out.")
                                .font(F.body(13, .medium)).foregroundStyle(C.ink.opacity(0.65)).multilineTextAlignment(.center)
                            Text("Version 1.1").font(F.body(11, .medium)).foregroundStyle(C.ink.opacity(0.4))
                        }
                        .frame(maxWidth: .infinity)
                        .card()
                    }
                    .padding(.horizontal, 16).padding(.top, 12).padding(.bottom, 110)
                }
            }
        }
    }

    private func row<V: View>(_ icon: String, _ color: Color, @ViewBuilder _ content: () -> V) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon).font(.system(size: 15, weight: .bold)).foregroundStyle(.white)
                .frame(width: 32, height: 32).background(RoundedRectangle(cornerRadius: 9).fill(color))
            content()
        }
        .padding(.horizontal, 10).padding(.vertical, 10)
        .contentShape(Rectangle())
    }
}

extension View {
    func card(padding: CGFloat = 16) -> some View {
        self.padding(padding)
            .background(RoundedRectangle(cornerRadius: 24).fill(.white.opacity(0.92)))
            .shadow(color: C.berry.opacity(0.08), radius: 8, y: 3)
    }
}
