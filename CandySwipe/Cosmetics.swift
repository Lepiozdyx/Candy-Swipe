import SwiftUI

// MARK: - Piggy skins

enum PiggyPattern { case none, zebra, tiger, panda, leopard, unicorn, gold }

struct PiggySkin: Identifiable {
    let id: String
    let name: String
    let price: Int
    let blurb: String
    let light: Color
    let mid: Color
    let dark: Color
    let line: Color
    let snout: (Color, Color)
    let limb: (Color, Color)
    let pattern: PiggyPattern

    static let all: [PiggySkin] = [
        PiggySkin(id: "classic", name: "Classic Piggy", price: 0, blurb: "Pink, round and always hungry for coins.",
                  light: Color(hex: 0xFFE0EE), mid: Color(hex: 0xFF9EC6), dark: Color(hex: 0xE65A96), line: C.berry,
                  snout: (Color(hex: 0xFFC8DE), Color(hex: 0xF077A8)), limb: (Color(hex: 0xFFA8CB), Color(hex: 0xF077A8)), pattern: .none),
        PiggySkin(id: "zebra", name: "Zebra Piggy", price: 6_000, blurb: "Black and white stripes, very fancy.",
                  light: .white, mid: Color(hex: 0xF4F4F4), dark: Color(hex: 0xC9C9D2), line: Color(hex: 0x24232B),
                  snout: (Color(hex: 0xFFD3E3), Color(hex: 0xF29BBE)), limb: (Color(hex: 0x3A3942), Color(hex: 0x1C1B22)), pattern: .zebra),
        PiggySkin(id: "tiger", name: "Tiger Piggy", price: 10_000, blurb: "Roars every time a coin drops in.",
                  light: Color(hex: 0xFFE1B0), mid: Color(hex: 0xFFA347), dark: Color(hex: 0xE0701A), line: Color(hex: 0x8A3B0F),
                  snout: (Color(hex: 0xFFF1DE), Color(hex: 0xFFCF9E)), limb: (Color(hex: 0xFFB566), Color(hex: 0xE0701A)), pattern: .tiger),
        PiggySkin(id: "panda", name: "Panda Piggy", price: 15_000, blurb: "Sleepy eyes, big savings.",
                  light: .white, mid: Color(hex: 0xF6F3F0), dark: Color(hex: 0xD8D2CC), line: Color(hex: 0x2A2626),
                  snout: (Color(hex: 0xFFE4EC), Color(hex: 0xF3B5C8)), limb: (Color(hex: 0x3B3535), Color(hex: 0x1D1A1A)), pattern: .panda),
        PiggySkin(id: "leopard", name: "Leopard Piggy", price: 22_000, blurb: "Spotted in all the best casinos.",
                  light: Color(hex: 0xFFF0C4), mid: Color(hex: 0xF5C15B), dark: Color(hex: 0xD9962B), line: Color(hex: 0x7A4A0E),
                  snout: (Color(hex: 0xFFE7D2), Color(hex: 0xF0B98A)), limb: (Color(hex: 0xF7CB72), Color(hex: 0xD9962B)), pattern: .leopard),
        PiggySkin(id: "unicorn", name: "Unicorn Piggy", price: 40_000, blurb: "Rainbow mane and a golden horn.",
                  light: .white, mid: Color(hex: 0xF3E8FF), dark: Color(hex: 0xC9B2F0), line: Color(hex: 0x8E6CD8),
                  snout: (Color(hex: 0xFFE0F0), Color(hex: 0xF7B4D8)), limb: (Color(hex: 0xEFE2FF), Color(hex: 0xC9B2F0)), pattern: .unicorn),
        PiggySkin(id: "gold", name: "Golden Piggy", price: 75_000, blurb: "Solid gold shine. The rarest pig in town.",
                  light: Color(hex: 0xFFF6C2), mid: Color(hex: 0xFFD04A), dark: Color(hex: 0xD99A00), line: Color(hex: 0x9A6A00),
                  snout: (Color(hex: 0xFFE98A), Color(hex: 0xE8B21C)), limb: (Color(hex: 0xFFDC6A), Color(hex: 0xD99A00)), pattern: .gold)
    ]
}

// MARK: - Map themes

enum ThemeFX { case none, stars, snow, dunes, bubbles }

struct MapTheme: Identifiable {
    let id: String
    let name: String
    let price: Int
    let blurb: String
    let stops: [Color]       // sky → ground, at 0, 0.2, 0.42, 0.75, 1
    let patch: Color
    let base: Color          // behind the map
    let fade: Color          // under the HUD
    let fx: ThemeFX
    var dark: Bool { fx == .stars }

    static let all: [MapTheme] = [
        MapTheme(id: "meadow", name: "Candy Meadow", price: 0, blurb: "Mint grass and pink skies.",
                 stops: [Color(hex: 0xFFC9E3), Color(hex: 0xE9D9FF), Color(hex: 0xD3F5E6), C.grass, Color(hex: 0x9BE8C0)],
                 patch: C.grassDeep, base: Color(hex: 0xC9F2E0), fade: Color(hex: 0xFFB6D9), fx: .none),
        MapTheme(id: "dunes", name: "Caramel Dunes", price: 12_000, blurb: "Warm sunset over caramel sand.",
                 stops: [Color(hex: 0xFF9A6B), Color(hex: 0xFFC48A), Color(hex: 0xFFE2B0), Color(hex: 0xF7CF8C), Color(hex: 0xF0BB6E)],
                 patch: Color(hex: 0xD99A4E), base: Color(hex: 0xF3C47F), fade: Color(hex: 0xFF9A6B), fx: .dunes),
        MapTheme(id: "bubble", name: "Bubblegum Bay", price: 18_000, blurb: "Everything pink, even the clouds.",
                 stops: [Color(hex: 0xFF9FD0), Color(hex: 0xFFC2E2), Color(hex: 0xFFD9EC), Color(hex: 0xFFC0DF), Color(hex: 0xFFA9D3)],
                 patch: Color(hex: 0xF27DB6), base: Color(hex: 0xFFB8DA), fade: Color(hex: 0xFF9FD0), fx: .bubbles),
        MapTheme(id: "frost", name: "Frosty Sugar", price: 25_000, blurb: "Powdered-sugar snow on every roof.",
                 stops: [Color(hex: 0xBFE2FF), Color(hex: 0xDDEEFF), Color(hex: 0xF4FAFF), Color(hex: 0xE3F1FB), Color(hex: 0xD2E7F7)],
                 patch: Color(hex: 0xA9CFEA), base: Color(hex: 0xD6EAF8), fade: Color(hex: 0xA9D6FF), fx: .snow),
        MapTheme(id: "night", name: "Starry Night", price: 40_000, blurb: "Neon casinos under a sky full of stars.",
                 stops: [Color(hex: 0x1E1448), Color(hex: 0x3B2675), Color(hex: 0x37407F), Color(hex: 0x2C5D74), Color(hex: 0x23505E)],
                 patch: Color(hex: 0x173E4A), base: Color(hex: 0x23505E), fade: Color(hex: 0x1E1448), fx: .stars)
    ]

    /// Extra sky and ground details drawn over the base gradient.
    func drawFX(_ ctx: GraphicsContext, _ size: CGSize) {
        let w = size.width, h = size.height
        switch fx {
        case .none: break
        case .stars:
            for i in 0..<70 {
                let x = CGFloat((i * 73) % 101) / 101 * w
                let y = CGFloat((i * 37) % 97) / 97 * h * 0.55
                let r: CGFloat = i % 7 == 0 ? 2.6 : 1.4
                ctx.fill(Path(ellipseIn: CGRect(x: x - r, y: y - r, width: 2 * r, height: 2 * r)), with: .color(.white.opacity(i % 3 == 0 ? 0.95 : 0.6)))
            }
            let m = CGPoint(x: w * 0.82, y: 120)
            ctx.fill(Path(ellipseIn: CGRect(x: m.x - 60, y: m.y - 60, width: 120, height: 120)), with: .radialGradient(Gradient(colors: [Color(hex: 0xFFF3B0).opacity(0.5), .clear]), center: m, startRadius: 20, endRadius: 60))
            ctx.fill(Path(ellipseIn: CGRect(x: m.x - 28, y: m.y - 28, width: 56, height: 56)), with: .color(Color(hex: 0xFFF3B0)))
            ctx.fill(Path(ellipseIn: CGRect(x: m.x - 14, y: m.y - 36, width: 56, height: 56)), with: .color(stops[0]))
        case .snow:
            for i in 0..<120 {
                let x = CGFloat((i * 61) % 103) / 103 * w
                let y = CGFloat((i * 47) % 101) / 101 * h
                let r: CGFloat = i % 5 == 0 ? 3 : 1.8
                ctx.fill(Path(ellipseIn: CGRect(x: x - r, y: y - r, width: 2 * r, height: 2 * r)), with: .color(.white.opacity(0.9)))
            }
            for i in 0..<14 {
                let x = CGFloat((i * 59 + 11) % 100) / 100 * w
                let y = 700 + CGFloat((i * 83) % 91) / 91 * (h - 760)
                ctx.fill(Path(ellipseIn: CGRect(x: x - 22, y: y - 8, width: 44, height: 16)), with: .color(.white))
            }
        case .dunes:
            let sun = CGPoint(x: w * 0.25, y: 150)
            ctx.fill(Path(ellipseIn: CGRect(x: sun.x - 90, y: sun.y - 90, width: 180, height: 180)), with: .radialGradient(Gradient(colors: [Color(hex: 0xFFF2B0).opacity(0.7), .clear]), center: sun, startRadius: 30, endRadius: 90))
            ctx.fill(Path(ellipseIn: CGRect(x: sun.x - 40, y: sun.y - 40, width: 80, height: 80)), with: .color(Color(hex: 0xFFF0A8)))
            for i in 0..<6 {
                let y = 620 + CGFloat(i) * 190
                var p = Path()
                p.move(to: CGPoint(x: -10, y: y))
                p.addQuadCurve(to: CGPoint(x: w + 10, y: y + 10), control: CGPoint(x: w * (i % 2 == 0 ? 0.3 : 0.7), y: y - 50))
                ctx.stroke(p, with: .color(Color(hex: 0xE5A85C).opacity(0.45)), style: StrokeStyle(lineWidth: 6, lineCap: .round))
            }
        case .bubbles:
            for i in 0..<36 {
                let x = CGFloat((i * 67) % 101) / 101 * w
                let y = CGFloat((i * 43) % 97) / 97 * h
                let r = CGFloat(6 + (i * 13) % 16)
                let rect = CGRect(x: x - r, y: y - r, width: 2 * r, height: 2 * r)
                ctx.fill(Path(ellipseIn: rect), with: .color(.white.opacity(0.22)))
                ctx.stroke(Path(ellipseIn: rect), with: .color(.white.opacity(0.7)), lineWidth: 1.5)
                ctx.fill(Path(ellipseIn: CGRect(x: x - r * 0.5, y: y - r * 0.6, width: r * 0.5, height: r * 0.35)), with: .color(.white.opacity(0.8)))
            }
        }
    }
}

// MARK: - Decor

struct DecorDef: Identifiable {
    let id: String
    let name: String
    let price: Int
    let perk: String
    let x: CGFloat      // share of the map width
    let y: CGFloat      // map points
    let color: Color

    static let all: [DecorDef] = [
        DecorDef(id: "wheel", name: "Ferris Wheel", price: 20_000, perk: "Piggy Bank fills 25% faster", x: 0.25, y: 1550, color: C.sky),
        DecorDef(id: "carousel", name: "Gummy Carousel", price: 35_000, perk: "+25% XP from every spin", x: 0.74, y: 1280, color: C.pink),
        DecorDef(id: "fountain", name: "Chocolate Fountain", price: 50_000, perk: "Free gift is 50% bigger", x: 0.27, y: 470, color: C.choco),
        DecorDef(id: "statue", name: "Golden Gummy Statue", price: 90_000, perk: "+5% on all slot wins", x: 0.27, y: 1015, color: C.goldDeep)
    ]
}

struct DecorArt: View {
    let id: String
    var body: some View {
        TimelineView(.animation(minimumInterval: 1 / 24)) { tl in
            let t = tl.date.timeIntervalSinceReferenceDate
            Canvas { ctx, size in
                let s = min(size.width, size.height) / 140
                ctx.translateBy(x: (size.width - 140 * s) / 2, y: (size.height - 140 * s) / 2)
                ctx.scaleBy(x: s, y: s)
                DecorPainter.draw(id, ctx, t)
            }
        }
    }
}

enum DecorPainter {
    typealias G = GraphicsContext
    static let pt = BuildingPainter.pt
    static let r = BuildingPainter.r

    static func draw(_ id: String, _ ctx: G, _ t: Double) {
        switch id {
        case "wheel": wheel(ctx, t)
        case "carousel": carousel(ctx, t)
        case "fountain": fountain(ctx, t)
        default: statue(ctx, t)
        }
    }

    static func wheel(_ ctx: G, _ t: Double) {
        BuildingPainter.ground(ctx, w: 110)
        let c = pt(70, 58), R: CGFloat = 46
        // legs
        for dx in [CGFloat(-30), 30] {
            var leg = Path(); leg.move(to: c); leg.addLine(to: pt(70 + dx, 122))
            ctx.stroke(leg, with: .color(Color(hex: 0x6A3FB0)), style: StrokeStyle(lineWidth: 7, lineCap: .round))
            ctx.stroke(leg, with: .color(C.grape), style: StrokeStyle(lineWidth: 4, lineCap: .round))
        }
        let a0 = t * 0.4
        // spokes
        for i in 0..<12 {
            let a = a0 + Double(i) / 12 * 2 * .pi
            var sp = Path(); sp.move(to: c); sp.addLine(to: pt(c.x + CGFloat(cos(a)) * R, c.y + CGFloat(sin(a)) * R))
            ctx.stroke(sp, with: .color(.white.opacity(0.9)), lineWidth: 1.5)
        }
        let rim = Path(ellipseIn: r(c.x - R, c.y - R, 2 * R, 2 * R))
        ctx.stroke(rim, with: .color(C.pink), lineWidth: 5)
        ctx.stroke(rim, with: .color(.white), style: StrokeStyle(lineWidth: 2, dash: [4, 5]))
        // cabins stay upright
        let colors = [C.pink, C.mint, C.lemon, C.sky, C.grape, C.orange]
        for i in 0..<8 {
            let a = a0 + Double(i) / 8 * 2 * .pi
            let p = pt(c.x + CGFloat(cos(a)) * R, c.y + CGFloat(sin(a)) * R)
            ctx.fill(Path(roundedRect: r(p.x - 7, p.y, 14, 11), cornerRadius: 4), with: .color(colors[i % colors.count]))
            ctx.stroke(Path(roundedRect: r(p.x - 7, p.y, 14, 11), cornerRadius: 4), with: .color(.white), lineWidth: 1.5)
            ctx.fill(Path(ellipseIn: r(p.x - 2, p.y - 2, 4, 4)), with: .color(.white))
        }
        BuildingPainter.candy(ctx, .lolly, c, 22, rot: a0 * 57)
    }

    static func carousel(_ ctx: G, _ t: Double) {
        BuildingPainter.ground(ctx, w: 120)
        // back half of the riders
        let riders = 5
        func rider(_ front: Bool) {
            for i in 0..<riders {
                let a = t * 0.9 + Double(i) / Double(riders) * 2 * .pi
                let isFront = sin(a) > 0
                guard isFront == front else { continue }
                let x = 70 + CGFloat(cos(a)) * 42
                let bob = CGFloat(sin(t * 3 + Double(i))) * 4
                let sc = 0.8 + 0.2 * CGFloat(sin(a))
                var pole = Path(); pole.move(to: pt(x, 50)); pole.addLine(to: pt(x, 104))
                ctx.stroke(pole, with: .color(C.gold), lineWidth: 2.5)
                BuildingPainter.candy(ctx, i % 2 == 0 ? .bear : .heart, pt(x, 82 + bob), 26 * sc)
            }
        }
        // platform back
        ctx.fill(Path(ellipseIn: r(18, 96, 104, 22)), with: .color(Color(hex: 0xC0457E)))
        rider(false)
        // center column
        BuildingPainter.box(ctx, Path(roundedRect: r(62, 46, 16, 60), cornerRadius: 4), Color(hex: 0xFFF1F7), Color(hex: 0xFFC2DC), C.berry, 2)
        // platform front rim
        ctx.fill(Path(ellipseIn: r(18, 94, 104, 24)).intersection(Path(r(0, 106, 140, 30))), with: .color(C.berry))
        rider(true)
        // striped roof
        var roof = Path(); roof.move(to: pt(70, 10)); roof.addLine(to: pt(124, 46)); roof.addQuadCurve(to: pt(16, 46), control: pt(70, 60)); roof.closeSubpath()
        ctx.fill(roof, with: .color(.white))
        for i in 0..<7 where i % 2 == 0 {
            let x0 = 16 + CGFloat(i) * 108 / 7, x1 = 16 + CGFloat(i + 1) * 108 / 7
            var st = Path(); st.move(to: pt(70, 10)); st.addLine(to: pt(x1, 50)); st.addLine(to: pt(x0, 50)); st.closeSubpath()
            ctx.fill(st.intersection(roof), with: .color(C.pink))
        }
        ctx.stroke(roof, with: .color(C.berry), style: StrokeStyle(lineWidth: 2.5, lineJoin: .round))
        BuildingPainter.bulbs(ctx, r(18, 46, 104, 0.1), t, step: 9)
        // flag
        var pole = Path(); pole.move(to: pt(70, 10)); pole.addLine(to: pt(70, -2))
        ctx.stroke(pole, with: .color(C.berry), lineWidth: 2)
        let wave = CGFloat(sin(t * 5)) * 2
        var flag = Path(); flag.move(to: pt(70, -2)); flag.addLine(to: pt(84, 1 + wave)); flag.addLine(to: pt(70, 5)); flag.closeSubpath()
        ctx.fill(flag, with: .color(C.lemon))
    }

    static func fountain(_ ctx: G, _ t: Double) {
        BuildingPainter.ground(ctx, w: 120)
        let choc = Color(hex: 0x7A3F22), chocL = Color(hex: 0xA8643C)
        // basin
        let basin = Path(roundedRect: r(14, 92, 112, 26), cornerRadius: 12)
        BuildingPainter.box(ctx, basin, Color(hex: 0xFFF1E0), Color(hex: 0xF2C9A0), C.caramel)
        ctx.fill(Path(ellipseIn: r(20, 90, 100, 14)), with: .linearGradient(Gradient(colors: [chocL, choc]), startPoint: pt(0, 90), endPoint: pt(0, 104)))
        // column and tiers
        BuildingPainter.box(ctx, Path(roundedRect: r(64, 40, 12, 56), cornerRadius: 3), Color(hex: 0xFFF1E0), Color(hex: 0xF2C9A0), C.caramel, 2)
        for (y, w) in [(CGFloat(70), CGFloat(70)), (CGFloat(44), CGFloat(44))] {
            let tier = Path(ellipseIn: r(70 - w / 2, y, w, 12))
            BuildingPainter.box(ctx, tier, Color(hex: 0xFFF1E0), Color(hex: 0xF2C9A0), C.caramel, 2)
            ctx.fill(Path(ellipseIn: r(70 - w / 2 + 4, y + 1, w - 8, 6)), with: .color(chocL))
            // curtains of chocolate
            for k in 0..<5 {
                let x = 70 - w / 2 + 6 + CGFloat(k) * (w - 12) / 4
                let ph = (t * 1.2 + Double(k) * 0.3).truncatingRemainder(dividingBy: 1)
                let len = (y == 70 ? 22 : 26) * CGFloat(0.7 + 0.3 * sin(ph * .pi))
                ctx.stroke(Path { p in p.move(to: pt(x, y + 8)); p.addLine(to: pt(x, y + 8 + len)) }, with: .color(choc), style: StrokeStyle(lineWidth: 4, lineCap: .round))
            }
        }
        // top jet
        let jet = 1 + 0.15 * CGFloat(sin(t * 4))
        ctx.fill(Path(ellipseIn: r(64, 30 - 10 * jet, 12, 16 * jet)), with: .color(chocL))
        BuildingPainter.candy(ctx, .heart, pt(70, 22 - 10 * jet), 18)
        // splashes
        for k in 0..<6 {
            let ph = (t * 0.9 + Double(k) / 6).truncatingRemainder(dividingBy: 1)
            let x = 30 + CGFloat(k) * 16
            let y = 96 - CGFloat(sin(ph * .pi)) * 10
            ctx.fill(Path(ellipseIn: r(x - 2, y - 2, 4, 4)), with: .color(chocL.opacity(1 - ph)))
        }
    }

    static func statue(_ ctx: G, _ t: Double) {
        BuildingPainter.ground(ctx, w: 100)
        let ped = Path(roundedRect: r(36, 92, 68, 28), cornerRadius: 5)
        BuildingPainter.box(ctx, ped, Color(hex: 0xF4ECFF), Color(hex: 0xCDBCEB), C.grapeDeep)
        BuildingPainter.box(ctx, Path(roundedRect: r(30, 86, 80, 10), cornerRadius: 4), .white, Color(hex: 0xE5DAF7), C.grapeDeep, 2)
        BuildingPainter.text(ctx, "WINNER", pt(70, 106), 9, C.grapeDeep)
        // golden gummy bear
        let bob = CGFloat(sin(t * 1.5)) * 1.5
        ctx.drawLayer { l in
            l.addFilter(.colorMultiply(Color(hex: 0xFFE27A)))
            l.addFilter(.brightness(0.08))
            BuildingPainter.candy(l, .bear, pt(70, 52 + bob), 80)
        }
        // shimmer stars
        for k in 0..<5 {
            let ph = (t * 0.6 + Double(k) / 5).truncatingRemainder(dividingBy: 1)
            let a = sin(ph * .pi)
            let ang = Double(k) * 1.3
            let q = pt(70 + CGFloat(cos(ang)) * 44, 50 + CGFloat(sin(ang)) * 34)
            ctx.fill(CandyArt.star(q, 6 * CGFloat(a) + 1, 2, points: 4), with: .color(.white.opacity(a)))
        }
    }
}

// MARK: - Piggy pattern painting

extension BuildingPainter {
    static func piggyPattern(_ g: G, _ skin: PiggySkin, _ body: Path, _ t: Double) {
        var c = g
        c.clip(to: body)
        switch skin.pattern {
        case .none, .unicorn, .panda: break
        case .zebra:
            for i in 0..<8 {
                let x = 30 + CGFloat(i) * 12
                var p = Path()
                p.move(to: pt(x, 28)); p.addQuadCurve(to: pt(x + 4, 100), control: pt(x + 12, 62))
                c.stroke(p, with: .color(skin.line), style: StrokeStyle(lineWidth: i % 2 == 0 ? 5 : 3.5, lineCap: .round))
            }
        case .tiger:
            c.fill(Path(ellipseIn: r(42, 72, 58, 26)), with: .color(Color(hex: 0xFFF1DE)))
            let dark = Color(hex: 0x3A1D0E)
            for i in 0..<7 {
                let x = 36 + CGFloat(i) * 12
                let top = i % 2 == 0
                var p = Path()
                if top { p.move(to: pt(x, 30)); p.addQuadCurve(to: pt(x + 5, 52 + CGFloat(i % 3) * 4), control: pt(x - 3, 42)) }
                else { p.move(to: pt(x, 98)); p.addQuadCurve(to: pt(x + 4, 80), control: pt(x + 8, 90)) }
                c.stroke(p, with: .color(dark), style: StrokeStyle(lineWidth: 4, lineCap: .round))
            }
        case .leopard:
            let spots: [(CGFloat, CGFloat, CGFloat)] = [(40, 52, 6), (54, 44, 5), (66, 58, 6), (48, 70, 5), (80, 46, 5),
                                                        (34, 66, 4), (62, 80, 5), (78, 70, 6), (92, 80, 4), (100, 62, 4)]
            for s in spots {
                let rect = r(s.0 - s.2, s.1 - s.2, 2 * s.2, 2 * s.2)
                c.fill(Path(ellipseIn: rect.insetBy(dx: 1.5, dy: 1.5)), with: .color(Color(hex: 0xC98A2E)))
                var ring = Path()
                ring.addArc(center: pt(s.0, s.1), radius: s.2, startAngle: .degrees(Double(s.0) * 7), endAngle: .degrees(Double(s.0) * 7 + 250), clockwise: false)
                c.stroke(ring, with: .color(Color(hex: 0x5A3410)), style: StrokeStyle(lineWidth: 2.5, lineCap: .round))
            }
        case .gold:
            let x = CGFloat((t * 70).truncatingRemainder(dividingBy: 220)) - 50
            var band = Path()
            band.move(to: pt(x, 30)); band.addLine(to: pt(x + 18, 30)); band.addLine(to: pt(x - 4, 100)); band.addLine(to: pt(x - 22, 100)); band.closeSubpath()
            c.fill(band, with: .color(.white.opacity(0.55)))
        }
    }

    static func piggyExtras(_ g: G, _ skin: PiggySkin, _ t: Double) {
        switch skin.pattern {
        case .unicorn:
            let mane = [C.pink, C.lemon, C.mint, C.sky, C.grape]
            let spots = [pt(24, 64), pt(26, 55), pt(30, 47), pt(36, 41), pt(43, 37)]
            for (i, col) in mane.enumerated() {
                let q = spots[i]
                g.fill(Path(ellipseIn: r(q.x - 6, q.y - 6, 12, 12)), with: .color(col))
                g.fill(Path(ellipseIn: r(q.x - 3, q.y - 4, 4, 3)), with: .color(.white.opacity(0.6)))
            }
            var horn = Path(); horn.move(to: pt(84, 34)); horn.addLine(to: pt(98, 6)); horn.addLine(to: pt(94, 38)); horn.closeSubpath()
            box(g, horn, Color(hex: 0xFFF3B0), C.gold, C.goldDeep, 1.8)
            for k in 0..<3 {
                let y = 30 - CGFloat(k) * 7
                g.stroke(Path { p in p.move(to: pt(86 + CGFloat(k) * 2.5, y)); p.addLine(to: pt(94 + CGFloat(k) * 1.2, y - 3)) }, with: .color(C.goldDeep), lineWidth: 1.2)
            }
        case .gold:
            for k in 0..<4 {
                let ph = (t * 0.8 + Double(k) / 4).truncatingRemainder(dividingBy: 1)
                let a = sin(ph * .pi)
                let q = [pt(30, 40), pt(112, 40), pt(40, 92), pt(106, 88)][k]
                g.fill(CandyArt.star(q, 7 * CGFloat(a) + 1, 2, points: 4), with: .color(.white.opacity(a)))
            }
        default: break
        }
    }
}

// MARK: - Theme swatch

struct ThemeSwatch: View {
    let theme: MapTheme
    var body: some View {
        Canvas { ctx, size in
            let rect = CGRect(origin: .zero, size: size)
            ctx.fill(Path(rect), with: .linearGradient(Gradient(stops: zip(theme.stops, [0, 0.2, 0.42, 0.75, 1]).map { .init(color: $0, location: $1) }),
                                                       startPoint: .zero, endPoint: CGPoint(x: 0, y: size.height)))
            var big = ctx
            big.scaleBy(x: 1, y: 1)
            theme.drawFX(big, CGSize(width: size.width, height: size.height * 2.2))
            var road = Path()
            road.move(to: CGPoint(x: size.width * 0.5, y: size.height + 10))
            road.addCurve(to: CGPoint(x: size.width * 0.5, y: size.height * 0.35), control1: CGPoint(x: size.width * 0.1, y: size.height * 0.75), control2: CGPoint(x: size.width * 0.9, y: size.height * 0.6))
            ctx.stroke(road, with: .color(C.caramel), style: StrokeStyle(lineWidth: 16, lineCap: .round))
            ctx.stroke(road, with: .color(Color(hex: 0xFFF1DE)), style: StrokeStyle(lineWidth: 12, lineCap: .round))
            ctx.stroke(road, with: .color(C.pink.opacity(0.8)), style: StrokeStyle(lineWidth: 2, lineCap: .round, dash: [5, 5]))
            BuildingPainter.candy(ctx, .lolly, CGPoint(x: size.width * 0.2, y: size.height * 0.62), 28)
            BuildingPainter.candy(ctx, .lolly, CGPoint(x: size.width * 0.82, y: size.height * 0.8), 24)
        }
    }
}
