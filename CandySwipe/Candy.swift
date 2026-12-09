import SwiftUI

/// Slot symbols. Everything is drawn in code in a 100×100 space.
enum Candy: Int, CaseIterable, Codable, Identifiable {
    case heart, bean, wrap, lolly, donut, cupcake, bear, wild

    var id: Int { rawValue }

    var name: String {
        switch self {
        case .heart: "Heart Drop"; case .bean: "Jelly Bean"; case .wrap: "Lemon Wrap"; case .lolly: "Swirl Pop"
        case .donut: "Sprinkle Donut"; case .cupcake: "Cherry Cupcake"; case .bear: "Gummy Bear"; case .wild: "Wild Star"
        }
    }

    /// Weight on the reel strip.
    var weight: Int {
        switch self {
        case .heart: 24; case .bean: 22; case .wrap: 18; case .lolly: 15
        case .donut: 10; case .cupcake: 7; case .bear: 5; case .wild: 3
        }
    }

    /// Pay for 3, 4, 5 in a row, in line-bet units.
    var pays: [Int] {
        switch self {
        case .heart: [4, 10, 25]; case .bean: [4, 10, 25]; case .wrap: [5, 15, 40]; case .lolly: [8, 20, 60]
        case .donut: [12, 40, 120]; case .cupcake: [18, 70, 220]; case .bear: [30, 120, 500]; case .wild: [50, 250, 1000]
        }
    }

    var glow: Color {
        switch self {
        case .heart: Color(hex: 0xFF3D7F); case .bean: C.mint; case .wrap: C.lemon; case .lolly: C.grape
        case .donut: C.pink; case .cupcake: C.sky; case .bear: C.orange; case .wild: C.gold
        }
    }

    static func random() -> Candy {
        let total = allCases.reduce(0) { $0 + $1.weight }
        var r = Int.random(in: 0..<total)
        for c in allCases { r -= c.weight; if r < 0 { return c } }
        return .heart
    }
}

struct CandyView: View {
    let candy: Candy
    var body: some View {
        Canvas { ctx, size in
            let s = min(size.width, size.height) / 100
            ctx.translateBy(x: (size.width - 100 * s) / 2, y: (size.height - 100 * s) / 2)
            ctx.scaleBy(x: s, y: s)
            CandyArt.draw(candy, in: ctx)
        }
    }
}

enum CandyArt {
    static func pt(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: x, y: y) }

    /// Glossy fill: radial gradient, outline and a highlight.
    static func glossy(_ ctx: GraphicsContext, _ p: Path, light: Color, base: Color, dark: Color,
                       center: CGPoint = CGPoint(x: 38, y: 32), radius: CGFloat = 60, line: CGFloat = 3) {
        ctx.fill(p, with: .radialGradient(Gradient(colors: [light, base, dark]), center: center, startRadius: 2, endRadius: radius))
        ctx.stroke(p, with: .color(dark), lineWidth: line)
    }

    static func shine(_ ctx: GraphicsContext, _ rect: CGRect, angle: Double = -30, alpha: Double = 0.75) {
        var c = ctx
        c.translateBy(x: rect.midX, y: rect.midY)
        c.rotate(by: .degrees(angle))
        c.fill(Path(ellipseIn: CGRect(x: -rect.width / 2, y: -rect.height / 2, width: rect.width, height: rect.height)), with: .color(.white.opacity(alpha)))
    }

    static func shadow(_ ctx: GraphicsContext, y: CGFloat = 92, w: CGFloat = 56) {
        ctx.fill(Path(ellipseIn: CGRect(x: 50 - w / 2, y: y - 4, width: w, height: 8)), with: .color(.black.opacity(0.12)))
    }

    static func draw(_ c: Candy, in ctx: GraphicsContext) {
        switch c {
        case .heart: heart(ctx)
        case .bean: bean(ctx)
        case .wrap: wrap(ctx)
        case .lolly: lolly(ctx)
        case .donut: donut(ctx)
        case .cupcake: cupcake(ctx)
        case .bear: bear(ctx)
        case .wild: wild(ctx)
        }
    }

    static func heart(_ ctx: GraphicsContext) {
        shadow(ctx)
        var p = Path()
        p.move(to: pt(50, 86))
        p.addCurve(to: pt(10, 40), control1: pt(28, 70), control2: pt(10, 58))
        p.addCurve(to: pt(50, 26), control1: pt(10, 12), control2: pt(42, 8))
        p.addCurve(to: pt(90, 40), control1: pt(58, 8), control2: pt(90, 12))
        p.addCurve(to: pt(50, 86), control1: pt(90, 58), control2: pt(72, 70))
        p.closeSubpath()
        glossy(ctx, p, light: Color(hex: 0xFFC2D8), base: Color(hex: 0xFF3D7F), dark: Color(hex: 0xB0124F))
        shine(ctx, CGRect(x: 18, y: 26, width: 20, height: 11), angle: -40)
        ctx.fill(Path(ellipseIn: CGRect(x: 64, y: 30, width: 6, height: 6)), with: .color(.white.opacity(0.7)))
    }

    static func bean(_ ctx: GraphicsContext) {
        shadow(ctx, y: 84, w: 62)
        var p = Path()
        p.move(to: pt(20, 62))
        p.addCurve(to: pt(30, 26), control1: pt(8, 50), control2: pt(14, 30))
        p.addCurve(to: pt(56, 32), control1: pt(42, 22), control2: pt(48, 30))
        p.addCurve(to: pt(80, 30), control1: pt(64, 34), control2: pt(70, 24))
        p.addCurve(to: pt(84, 66), control1: pt(94, 38), control2: pt(94, 58))
        p.addCurve(to: pt(20, 62), control1: pt(70, 82), control2: pt(34, 80))
        p.closeSubpath()
        glossy(ctx, p, light: Color(hex: 0xC8FFF0), base: C.mint, dark: C.mintDeep, center: pt(40, 38))
        for d in [pt(34, 56), pt(56, 62), pt(72, 48), pt(46, 46), pt(66, 66)] {
            ctx.fill(Path(ellipseIn: CGRect(x: d.x, y: d.y, width: 4, height: 4)), with: .color(.white.opacity(0.55)))
        }
        shine(ctx, CGRect(x: 22, y: 32, width: 22, height: 9), angle: -25)
    }

    static func wrap(_ ctx: GraphicsContext) {
        shadow(ctx, y: 80, w: 70)
        // twisted ends
        for left in [true, false] {
            var e = Path()
            let x0: CGFloat = left ? 32 : 68, x1: CGFloat = left ? 6 : 94
            e.move(to: pt(x0, 44))
            e.addLine(to: pt(x1, 28)); e.addLine(to: pt(left ? 12 : 88, 40)); e.addLine(to: pt(x1, 50))
            e.addLine(to: pt(left ? 12 : 88, 62)); e.addLine(to: pt(x1, 74)); e.addLine(to: pt(x0, 58))
            e.closeSubpath()
            glossy(ctx, e, light: Color(hex: 0xFFE6A8), base: C.orange, dark: Color(hex: 0xC85A10), center: pt(left ? 18 : 82, 40), radius: 40)
        }
        let body = Path(ellipseIn: CGRect(x: 24, y: 28, width: 52, height: 46))
        glossy(ctx, body, light: Color(hex: 0xFFF8C8), base: C.lemon, dark: Color(hex: 0xD9A400), center: pt(40, 38), radius: 40)
        var c = ctx
        c.clip(to: body)
        for i in 0..<5 {
            var s = Path()
            let x = 18 + CGFloat(i) * 16
            s.move(to: pt(x, 80)); s.addLine(to: pt(x + 22, 20)); s.addLine(to: pt(x + 28, 20)); s.addLine(to: pt(x + 6, 80))
            c.fill(s, with: .color(C.orange.opacity(0.55)))
        }
        ctx.stroke(body, with: .color(Color(hex: 0xD9A400)), lineWidth: 3)
        shine(ctx, CGRect(x: 32, y: 32, width: 18, height: 9))
    }

    static func lolly(_ ctx: GraphicsContext) {
        shadow(ctx, y: 95, w: 30)
        let stick = Path(roundedRect: CGRect(x: 46, y: 54, width: 8, height: 40), cornerRadius: 4)
        ctx.fill(stick, with: .linearGradient(Gradient(colors: [.white, Color(hex: 0xE6D6DE)]), startPoint: pt(46, 0), endPoint: pt(54, 0)))
        ctx.stroke(stick, with: .color(Color(hex: 0xB7A0AC)), lineWidth: 2)
        let disc = Path(ellipseIn: CGRect(x: 14, y: 6, width: 72, height: 72))
        glossy(ctx, disc, light: Color(hex: 0xE7D2FF), base: C.grape, dark: C.grapeDeep, center: pt(36, 26), radius: 52)
        var sp = Path()
        var first = true
        for k in stride(from: 0.0, through: 760.0, by: 8) {
            let a = k * .pi / 180
            let r = 3 + k / 760 * 31
            let q = pt(50 + CGFloat(cos(a) * r), 42 + CGFloat(sin(a) * r))
            if first { sp.move(to: q); first = false } else { sp.addLine(to: q) }
        }
        var c = ctx
        c.clip(to: disc)
        c.stroke(sp, with: .color(.white.opacity(0.85)), style: StrokeStyle(lineWidth: 6, lineCap: .round))
        c.stroke(sp, with: .color(C.pink.opacity(0.8)), style: StrokeStyle(lineWidth: 2.5, lineCap: .round))
        ctx.stroke(disc, with: .color(C.grapeDeep), lineWidth: 3)
        shine(ctx, CGRect(x: 22, y: 16, width: 22, height: 11), angle: -35)
    }

    static func donut(_ ctx: GraphicsContext) {
        shadow(ctx, y: 90, w: 70)
        var dough = Path(ellipseIn: CGRect(x: 12, y: 16, width: 76, height: 72))
        dough.addEllipse(in: CGRect(x: 39, y: 42, width: 22, height: 20))
        ctx.fill(dough, with: .radialGradient(Gradient(colors: [Color(hex: 0xFFD9A0), C.caramel, Color(hex: 0xB8652A)]), center: pt(40, 34), startRadius: 2, endRadius: 60), style: FillStyle(eoFill: true))
        ctx.stroke(dough, with: .color(Color(hex: 0xA2541E)), lineWidth: 3)
        var icing = Path()
        for k in stride(from: 0.0, through: 360.0, by: 6) {
            let a = k * .pi / 180
            let r = 31 + 3 * sin(a * 7)
            let q = pt(50 + CGFloat(cos(a) * r), 50 + CGFloat(sin(a) * r * 0.94))
            if k == 0 { icing.move(to: q) } else { icing.addLine(to: q) }
        }
        icing.closeSubpath()
        icing.addEllipse(in: CGRect(x: 37, y: 40, width: 26, height: 24))
        ctx.fill(icing, with: .radialGradient(Gradient(colors: [Color(hex: 0xFFD6EA), C.pink, C.berry]), center: pt(38, 32), startRadius: 2, endRadius: 50), style: FillStyle(eoFill: true))
        let sprinkles: [(CGFloat, CGFloat, Double, Color)] = [(30, 34, 20, C.lemon), (62, 28, -30, C.mint), (74, 50, 60, .white), (68, 70, 10, C.sky),
                                                              (36, 68, -50, C.lemon), (24, 52, 80, C.mint), (48, 26, 0, C.sky), (52, 76, 40, .white)]
        for s in sprinkles {
            var c = ctx
            c.translateBy(x: s.0, y: s.1); c.rotate(by: .degrees(s.2))
            c.fill(Path(roundedRect: CGRect(x: -5, y: -1.6, width: 10, height: 3.2), cornerRadius: 1.6), with: .color(s.3))
        }
        shine(ctx, CGRect(x: 22, y: 26, width: 16, height: 8), angle: -40, alpha: 0.6)
    }

    static func cupcake(_ ctx: GraphicsContext) {
        shadow(ctx, y: 94, w: 50)
        var cup = Path()
        cup.move(to: pt(22, 56)); cup.addLine(to: pt(78, 56)); cup.addLine(to: pt(70, 92)); cup.addLine(to: pt(30, 92)); cup.closeSubpath()
        glossy(ctx, cup, light: Color(hex: 0xD8F0FF), base: C.sky, dark: C.skyDeep, center: pt(40, 60), radius: 40)
        var c = ctx
        c.clip(to: cup)
        for i in 0..<6 {
            let x = 24 + CGFloat(i) * 10
            c.stroke(Path { p in p.move(to: pt(x, 56)); p.addLine(to: pt(x + 3, 92)) }, with: .color(.white.opacity(0.5)), lineWidth: 2.5)
        }
        var cream = Path()
        cream.addEllipse(in: CGRect(x: 14, y: 40, width: 30, height: 24))
        cream.addEllipse(in: CGRect(x: 56, y: 40, width: 30, height: 24))
        cream.addEllipse(in: CGRect(x: 30, y: 36, width: 40, height: 28))
        cream.addEllipse(in: CGRect(x: 24, y: 24, width: 34, height: 26))
        cream.addEllipse(in: CGRect(x: 42, y: 22, width: 32, height: 26))
        cream.addEllipse(in: CGRect(x: 36, y: 12, width: 26, height: 22))
        let creamFill = Path(cream.cgPath.normalized())
        glossy(ctx, creamFill, light: .white, base: Color(hex: 0xFFC2DD), dark: Color(hex: 0xE76AA2), center: pt(38, 22), radius: 50, line: 2.5)
        var stem = Path()
        stem.move(to: pt(52, 8)); stem.addQuadCurve(to: pt(60, -2), control: pt(54, 0))
        ctx.stroke(stem, with: .color(Color(hex: 0x3F8C3A)), style: StrokeStyle(lineWidth: 2.5, lineCap: .round))
        let cherry = Path(ellipseIn: CGRect(x: 42, y: 4, width: 16, height: 16))
        glossy(ctx, cherry, light: Color(hex: 0xFF9AA8), base: Color(hex: 0xE8193C), dark: Color(hex: 0x9C0A22), center: pt(47, 8), radius: 14, line: 2)
        shine(ctx, CGRect(x: 45, y: 7, width: 5, height: 3), alpha: 0.9)
        shine(ctx, CGRect(x: 28, y: 30, width: 14, height: 7), angle: -30, alpha: 0.7)
    }

    static func bear(_ ctx: GraphicsContext) {
        shadow(ctx, y: 95, w: 56)
        var b = Path()
        b.addEllipse(in: CGRect(x: 26, y: 8, width: 14, height: 14))
        b.addEllipse(in: CGRect(x: 60, y: 8, width: 14, height: 14))
        b.addEllipse(in: CGRect(x: 30, y: 12, width: 40, height: 34))
        b.addEllipse(in: CGRect(x: 26, y: 40, width: 48, height: 46))
        b.addEllipse(in: CGRect(x: 14, y: 46, width: 20, height: 16))
        b.addEllipse(in: CGRect(x: 66, y: 46, width: 20, height: 16))
        b.addEllipse(in: CGRect(x: 24, y: 76, width: 22, height: 16))
        b.addEllipse(in: CGRect(x: 54, y: 76, width: 22, height: 16))
        let bear = Path(b.cgPath.normalized())
        ctx.fill(bear, with: .radialGradient(Gradient(colors: [Color(hex: 0xFFD3A8), C.orange.opacity(0.95), Color(hex: 0xD9480F)]), center: pt(40, 30), startRadius: 2, endRadius: 70))
        ctx.stroke(bear, with: .color(Color(hex: 0xC2410C)), lineWidth: 3)
        ctx.fill(Path(ellipseIn: CGRect(x: 36, y: 48, width: 28, height: 26)), with: .color(.white.opacity(0.18)))
        ctx.fill(Path(ellipseIn: CGRect(x: 39, y: 24, width: 5, height: 6)), with: .color(C.chocoDark))
        ctx.fill(Path(ellipseIn: CGRect(x: 56, y: 24, width: 5, height: 6)), with: .color(C.chocoDark))
        ctx.fill(Path(ellipseIn: CGRect(x: 46, y: 31, width: 8, height: 6)), with: .color(Color(hex: 0x8A2A06)))
        var smile = Path()
        smile.move(to: pt(44, 38)); smile.addQuadCurve(to: pt(56, 38), control: pt(50, 43))
        ctx.stroke(smile, with: .color(Color(hex: 0x8A2A06)), style: StrokeStyle(lineWidth: 2, lineCap: .round))
        ctx.fill(Path(ellipseIn: CGRect(x: 33, y: 31, width: 7, height: 4)), with: .color(C.pink.opacity(0.6)))
        ctx.fill(Path(ellipseIn: CGRect(x: 60, y: 31, width: 7, height: 4)), with: .color(C.pink.opacity(0.6)))
        shine(ctx, CGRect(x: 34, y: 16, width: 14, height: 7), angle: -30)
        shine(ctx, CGRect(x: 32, y: 48, width: 10, height: 16), angle: 20, alpha: 0.5)
    }

    static func star(_ c: CGPoint, _ r1: CGFloat, _ r2: CGFloat, points: Int = 5) -> Path {
        var p = Path()
        for i in 0..<(points * 2) {
            let a = Double(i) * .pi / Double(points) - .pi / 2
            let r = i % 2 == 0 ? r1 : r2
            let q = pt(c.x + CGFloat(cos(a)) * r, c.y + CGFloat(sin(a)) * r)
            if i == 0 { p.move(to: q) } else { p.addLine(to: q) }
        }
        p.closeSubpath()
        return p
    }

    static func wild(_ ctx: GraphicsContext) {
        let s = star(pt(50, 46), 46, 22)
        ctx.fill(s, with: .conicGradient(Gradient(colors: [C.pink, C.orange, C.lemon, C.mint, C.sky, C.grape, C.pink]), center: pt(50, 46)))
        ctx.stroke(s, with: .color(.white), style: StrokeStyle(lineWidth: 5, lineJoin: .round))
        ctx.stroke(s, with: .color(C.berry), style: StrokeStyle(lineWidth: 2, lineJoin: .round))
        ctx.fill(Path(ellipseIn: CGRect(x: 32, y: 30, width: 36, height: 34)), with: .radialGradient(Gradient(colors: [.white.opacity(0.85), .white.opacity(0)]), center: pt(50, 44), startRadius: 0, endRadius: 22))
        let label = Path(roundedRect: CGRect(x: 18, y: 68, width: 64, height: 22), cornerRadius: 11)
        ctx.fill(label, with: .linearGradient(Gradient(colors: [C.pink, C.berry]), startPoint: pt(0, 68), endPoint: pt(0, 90)))
        ctx.stroke(label, with: .color(.white), lineWidth: 2.5)
        ctx.draw(Text("WILD").font(.system(size: 15, weight: .black, design: .rounded)).foregroundColor(.white), at: pt(50, 79.5))
    }
}
