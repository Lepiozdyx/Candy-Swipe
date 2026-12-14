import SwiftUI

/// Animated building art, drawn in a 140×140 space.
struct BuildingArt: View {
    let style: BuildingStyle?   // nil = piggy bank
    var animated = true
    var skin: PiggySkin = PiggySkin.all[0]
    var body: some View {
        TimelineView(.animation(minimumInterval: 1 / 24, paused: !animated)) { tl in
            let t = tl.date.timeIntervalSinceReferenceDate
            Canvas { ctx, size in
                let s = min(size.width, size.height) / 140
                ctx.translateBy(x: (size.width - 140 * s) / 2, y: (size.height - 140 * s) / 2)
                ctx.scaleBy(x: s, y: s)
                BuildingPainter.draw(style, ctx, t, skin: skin)
            }
        }
    }
}

enum BuildingPainter {
    typealias G = GraphicsContext
    static func pt(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: x, y: y) }
    static func r(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat) -> CGRect { CGRect(x: x, y: y, width: w, height: h) }

    static func box(_ ctx: G, _ p: Path, _ top: Color, _ bottom: Color, _ line: Color, _ lw: CGFloat = 2.5) {
        let b = p.boundingRect
        ctx.fill(p, with: .linearGradient(Gradient(colors: [top, bottom]), startPoint: pt(0, b.minY), endPoint: pt(0, b.maxY)))
        ctx.stroke(p, with: .color(line), style: StrokeStyle(lineWidth: lw, lineJoin: .round))
    }

    static func text(_ ctx: G, _ s: String, _ at: CGPoint, _ size: CGFloat, _ color: Color = .white) {
        ctx.draw(Text(s).font(.system(size: size, weight: .black, design: .rounded)).foregroundColor(color), at: at)
    }

    /// Marquee bulbs around a rectangle with a chasing light.
    static func bulbs(_ ctx: G, _ rect: CGRect, _ t: Double, step: CGFloat = 8, on: Color = Color(hex: 0xFFF3A0)) {
        var pts: [CGPoint] = []
        var x = rect.minX
        while x <= rect.maxX { pts.append(pt(x, rect.minY)); x += step }
        var y = rect.minY + step
        while y <= rect.maxY { pts.append(pt(rect.maxX, y)); y += step }
        x = rect.maxX - step
        while x >= rect.minX { pts.append(pt(x, rect.maxY)); x -= step }
        y = rect.maxY - step
        while y > rect.minY { pts.append(pt(rect.minX, y)); y -= step }
        let phase = Int(t * 6)
        for (i, q) in pts.enumerated() {
            let lit = (i + phase) % 3 == 0
            if lit { ctx.fill(Path(ellipseIn: r(q.x - 4, q.y - 4, 8, 8)), with: .color(on.opacity(0.45))) }
            ctx.fill(Path(ellipseIn: r(q.x - 2, q.y - 2, 4, 4)), with: .color(lit ? on : .white.opacity(0.55)))
        }
    }

    static func ground(_ ctx: G, w: CGFloat = 120) {
        ctx.fill(Path(ellipseIn: r(70 - w / 2, 116, w, 16)), with: .color(.black.opacity(0.12)))
    }

    static func window(_ ctx: G, _ rect: CGRect, _ t: Double, glow: Color = Color(hex: 0xFFE38A), seed: Double = 0) {
        let a = 0.75 + 0.25 * sin(t * 1.5 + seed)
        let p = Path(roundedRect: rect, cornerRadius: 3)
        ctx.fill(p, with: .linearGradient(Gradient(colors: [glow.opacity(a), Color(hex: 0xFFB347).opacity(a)]), startPoint: pt(0, rect.minY), endPoint: pt(0, rect.maxY)))
        ctx.stroke(p, with: .color(.white.opacity(0.8)), lineWidth: 1.5)
    }

    static func candy(_ ctx: G, _ c: Candy, _ at: CGPoint, _ size: CGFloat, rot: Double = 0) {
        var g = ctx
        g.translateBy(x: at.x, y: at.y)
        g.rotate(by: .degrees(rot))
        g.scaleBy(x: size / 100, y: size / 100)
        g.translateBy(x: -50, y: -50)
        CandyArt.draw(c, in: g)
    }

    static func draw(_ style: BuildingStyle?, _ ctx: G, _ t: Double, skin: PiggySkin = PiggySkin.all[0]) {
        switch style {
        case .stand: stand(ctx, t)
        case .club: club(ctx, t)
        case .hall: hall(ctx, t)
        case .factory: factory(ctx, t)
        case .saloon: saloon(ctx, t)
        case .palace: palace(ctx, t)
        case .grand: grand(ctx, t)
        case nil: piggy(ctx, t, skin)
        }
    }

    // MARK: Lollipop Stand

    static func stand(_ ctx: G, _ t: Double) {
        ground(ctx, w: 104)
        // big lollipop sign
        let sway = sin(t * 1.4) * 4
        var c = ctx
        c.translateBy(x: 70, y: 64); c.rotate(by: .degrees(sway)); c.translateBy(x: -70, y: -64)
        c.fill(Path(roundedRect: r(67, 26, 6, 40), cornerRadius: 3), with: .color(.white))
        c.stroke(Path(roundedRect: r(67, 26, 6, 40), cornerRadius: 3), with: .color(Color(hex: 0xC9B2BE)), lineWidth: 1.5)
        var lc = c
        lc.translateBy(x: 70, y: 26); lc.rotate(by: .radians(t * 0.8)); lc.scaleBy(x: 0.48, y: 0.48); lc.translateBy(x: -50, y: -42)
        CandyArt.lolly(lc)
        // counter
        let counter = Path(roundedRect: r(22, 76, 96, 46), cornerRadius: 6)
        box(ctx, counter, C.cream, Color(hex: 0xFFE0C2), C.berry)
        let hole = Path(roundedRect: r(32, 82, 76, 22), cornerRadius: 4)
        ctx.fill(hole, with: .color(C.chocoDark))
        let reelsC: [Candy] = [.heart, .lolly, .heart]
        for i in 0..<3 {
            let rr = r(36 + CGFloat(i) * 24, 84, 20, 18)
            ctx.fill(Path(roundedRect: rr, cornerRadius: 3), with: .color(.white))
            candy(ctx, reelsC[(i + Int(t / 1.5)) % 3], pt(rr.midX, rr.midY), 16)
        }
        for i in 0..<4 {
            ctx.fill(Path(roundedRect: r(28 + CGFloat(i) * 22, 108, 14, 10), cornerRadius: 2), with: .color(i % 2 == 0 ? C.pink.opacity(0.6) : C.mint.opacity(0.6)))
        }
        // striped awning with scallops
        let aw = r(14, 60, 112, 18)
        var stripes = ctx
        var awning = Path(roundedRect: aw, cornerRadius: 4)
        for i in 0..<8 { awning.addEllipse(in: r(14 + CGFloat(i) * 14, 70, 14, 14)) }
        let awn = Path(awning.cgPath.normalized())
        stripes.clip(to: awn)
        for i in 0..<8 { stripes.fill(Path(r(14 + CGFloat(i) * 14, 56, 14, 32)), with: .color(i % 2 == 0 ? C.pink : .white)) }
        ctx.stroke(awn, with: .color(C.berry), lineWidth: 2.5)
        for i in 0..<8 {
            let lit = (i + Int(t * 4)) % 2 == 0
            ctx.fill(Path(ellipseIn: r(19 + CGFloat(i) * 14, 62, 4, 4)), with: .color(lit ? C.lemon : .white.opacity(0.6)))
        }
    }

    // MARK: Gummy Club

    static func club(_ ctx: G, _ t: Double) {
        ground(ctx)
        // neon beams
        for k in 0..<2 {
            let a = sin(t * 0.9 + Double(k) * 2) * 0.5
            var b = ctx
            b.translateBy(x: k == 0 ? 40 : 100, y: 40); b.rotate(by: .radians(a + (k == 0 ? -0.3 : 0.3)))
            var beam = Path(); beam.move(to: .zero); beam.addLine(to: pt(-12, -60)); beam.addLine(to: pt(12, -60)); beam.closeSubpath()
            b.fill(beam, with: .linearGradient(Gradient(colors: [C.pink.opacity(0.5), .clear]), startPoint: .zero, endPoint: pt(0, -60)))
        }
        let body = Path(roundedRect: r(16, 44, 108, 78), cornerRadius: 6)
        box(ctx, body, Color(hex: 0xB78BF0), C.grapeDeep, Color(hex: 0x4B1F8F))
        ctx.fill(Path(roundedRect: r(10, 38, 120, 10), cornerRadius: 5), with: .color(C.pink))
        ctx.stroke(Path(roundedRect: r(10, 38, 120, 10), cornerRadius: 5), with: .color(C.berry), lineWidth: 2)
        // round windows
        for (i, x) in [CGFloat(26), 96].enumerated() {
            let w = Path(ellipseIn: r(x, 56, 18, 18))
            let a = 0.7 + 0.3 * sin(t * 3 + Double(i) * 1.7)
            ctx.fill(w, with: .color(Color(hex: 0x6EF0FF).opacity(a)))
            ctx.stroke(w, with: .color(.white), lineWidth: 2)
        }
        // door
        var door = Path()
        door.move(to: pt(54, 122)); door.addLine(to: pt(54, 98)); door.addArc(center: pt(70, 98), radius: 16, startAngle: .degrees(180), endAngle: .degrees(0), clockwise: false)
        door.addLine(to: pt(86, 122)); door.closeSubpath()
        ctx.fill(door, with: .linearGradient(Gradient(colors: [C.pink, Color(hex: 0x5A1A8F)]), startPoint: pt(0, 82), endPoint: pt(0, 122)))
        ctx.stroke(door, with: .color(.white.opacity(0.9)), lineWidth: 2)
        // disco light under door
        let pulse = 0.5 + 0.5 * sin(t * 6)
        ctx.fill(Path(ellipseIn: r(46, 116, 48, 8)), with: .color(C.pink.opacity(0.3 + 0.3 * pulse)))
        // marquee
        let sign = r(26, 12, 88, 24)
        ctx.fill(Path(roundedRect: sign, cornerRadius: 8), with: .linearGradient(Gradient(colors: [C.pink, C.berry]), startPoint: pt(0, 12), endPoint: pt(0, 36)))
        ctx.stroke(Path(roundedRect: sign, cornerRadius: 8), with: .color(.white), lineWidth: 2)
        bulbs(ctx, sign.insetBy(dx: -3, dy: -3), t)
        text(ctx, "GUMMY", pt(70, 24.5), 15)
        // bears on the roof
        let hop = abs(sin(t * 3)) * 4
        candy(ctx, .bear, pt(20, 30 - hop), 24, rot: -8)
        candy(ctx, .bear, pt(120, 30 - abs(sin(t * 3 + 1.5)) * 4), 24, rot: 8)
    }

    // MARK: Bear Party Hall

    static func hall(_ ctx: G, _ t: Double) {
        ground(ctx, w: 124)
        // spotlights
        for k in 0..<2 {
            let a = sin(t * 1.1 + Double(k) * 2.4) * 0.45
            var b = ctx
            b.translateBy(x: k == 0 ? 30 : 110, y: 52); b.rotate(by: .radians(a + (k == 0 ? -0.35 : 0.35)))
            var beam = Path(); beam.move(to: .zero); beam.addLine(to: pt(-10, -64)); beam.addLine(to: pt(10, -64)); beam.closeSubpath()
            b.fill(beam, with: .linearGradient(Gradient(colors: [C.lemon.opacity(0.55), .clear]), startPoint: .zero, endPoint: pt(0, -64)))
        }
        // body with a rounded roof
        var body = Path()
        body.move(to: pt(14, 122)); body.addLine(to: pt(14, 62))
        body.addQuadCurve(to: pt(126, 62), control: pt(70, 30))
        body.addLine(to: pt(126, 122)); body.closeSubpath()
        box(ctx, body, Color(hex: 0xFFC27A), Color(hex: 0xF08A3C), Color(hex: 0x9A4A14))
        // icing drips along the roof
        var icing = Path()
        icing.move(to: pt(14, 62)); icing.addQuadCurve(to: pt(126, 62), control: pt(70, 30))
        ctx.stroke(icing, with: .color(.white), style: StrokeStyle(lineWidth: 6, lineCap: .round))
        for k in 0..<7 {
            let x = 22 + CGFloat(k) * 16
            let yTop = 62 - (1 - pow((x - 70) / 56, 2)) * 15
            ctx.fill(Path(roundedRect: r(x - 3, yTop, 6, 8 + CGFloat(k % 3) * 3), cornerRadius: 3), with: .color(.white))
        }
        // windows
        for (i, x) in [CGFloat(22), 100].enumerated() {
            window(ctx, r(x, 72, 18, 20), t, glow: Color(hex: 0xFFE38A), seed: Double(i))
        }
        // PARTY sign
        let sign = r(40, 60, 60, 18)
        ctx.fill(Path(roundedRect: sign, cornerRadius: 6), with: .linearGradient(Gradient(colors: [C.grape, C.grapeDeep]), startPoint: pt(0, 60), endPoint: pt(0, 78)))
        ctx.stroke(Path(roundedRect: sign, cornerRadius: 6), with: .color(.white), lineWidth: 2)
        bulbs(ctx, sign.insetBy(dx: -3, dy: -3), t, step: 7)
        text(ctx, "PARTY", pt(70, 69.5), 12, C.lemon)
        // double doors
        for (i, x) in [CGFloat(52), 70].enumerated() {
            let d = Path(roundedRect: r(x, 90, 18, 32), cornerRadius: 3)
            box(ctx, d, Color(hex: 0xFF6FA5), C.berry, Color(hex: 0x7A1240), 2)
            ctx.fill(Path(ellipseIn: r(i == 0 ? x + 13 : x + 2, 104, 3, 3)), with: .color(C.lemon))
        }
        let pulse = 0.5 + 0.5 * sin(t * 5)
        ctx.fill(Path(ellipseIn: r(44, 117, 52, 8)), with: .color(C.lemon.opacity(0.25 + 0.3 * pulse)))
        // big bear on the roof, dancing
        let sway = sin(t * 3) * 8
        candy(ctx, .bear, pt(70, 30 - abs(sin(t * 3)) * 3), 34, rot: sway)
        // disco ball hanging by the door
        var wire = Path(); wire.move(to: pt(112, 50)); wire.addLine(to: pt(112, 40))
        ctx.stroke(wire, with: .color(.white.opacity(0.8)), lineWidth: 1)
        let ball = Path(ellipseIn: r(104, 48, 16, 16))
        ctx.fill(ball, with: .color(Color(hex: 0xD8DDF0)))
        for k in 0..<6 {
            let ph = (t * 2 + Double(k) * 0.4).truncatingRemainder(dividingBy: 1)
            let q = pt(106 + CGFloat(k % 3) * 5, 51 + CGFloat(k / 3) * 6)
            ctx.fill(Path(r(q.x, q.y, 3, 3)), with: .color(ph < 0.5 ? .white : C.sky))
        }
        ctx.stroke(ball, with: .color(Color(hex: 0x6A6F8F)), lineWidth: 1.2)
    }

    // MARK: Chocolate Factory

    static func factory(_ ctx: G, _ t: Double) {
        ground(ctx, w: 126)
        // chimneys and smoke
        for (i, ch) in [r(24, 16, 14, 46), r(100, 24, 14, 38)].enumerated() {
            for k in 0..<4 {
                let ph = (t * 0.45 + Double(k) / 4 + Double(i) * 0.3).truncatingRemainder(dividingBy: 1)
                let rad = 5 + ph * 9
                let y = ch.minY - 4 - ph * 34
                let x = ch.midX + sin(ph * 6 + Double(i)) * 6 + ph * 8
                ctx.fill(Path(ellipseIn: r(x - rad, y - rad, rad * 2, rad * 2)), with: .color((k % 2 == 0 ? Color(hex: 0xFFD1E6) : .white).opacity(0.9 * (1 - ph))))
            }
            box(ctx, Path(roundedRect: ch, cornerRadius: 2), Color(hex: 0xA0603F), C.choco, C.chocoDark)
            for s in 0..<3 { ctx.fill(Path(r(ch.minX, ch.minY + 4 + CGFloat(s) * 6, ch.width, 3)), with: .color(s % 2 == 0 ? C.pink : .white)) }
        }
        // sawtooth roof
        var roof = Path()
        roof.move(to: pt(12, 60))
        for i in 0..<4 { let x = 12 + CGFloat(i) * 29; roof.addLine(to: pt(x + 22, 44)); roof.addLine(to: pt(x + 29, 60)) }
        roof.closeSubpath()
        box(ctx, roof, Color(hex: 0xFF9BC8), C.pink, C.berry)
        let body = Path(roundedRect: r(12, 58, 116, 64), cornerRadius: 4)
        box(ctx, body, Color(hex: 0x9A5A3C), C.choco, C.chocoDark)
        var bricks = ctx
        bricks.clip(to: body)
        for row in 0..<8 {
            let y = 62 + CGFloat(row) * 8
            bricks.stroke(Path { p in p.move(to: pt(12, y)); p.addLine(to: pt(128, y)) }, with: .color(C.chocoDark.opacity(0.25)), lineWidth: 1)
        }
        for (i, x) in [CGFloat(20), 104].enumerated() { window(ctx, r(x, 66, 16, 14), t, seed: Double(i)) }
        // chocolate bar sign
        let bar = r(38, 66, 64, 26)
        ctx.fill(Path(roundedRect: bar, cornerRadius: 4), with: .color(C.chocoDark))
        for i in 0..<4 { for j in 0..<2 {
            ctx.fill(Path(roundedRect: r(41 + CGFloat(i) * 15, 69 + CGFloat(j) * 10.5, 13, 9), cornerRadius: 2), with: .color(Color(hex: 0x6B3423)))
        } }
        ctx.stroke(Path(roundedRect: bar, cornerRadius: 4), with: .color(C.lemon), lineWidth: 2)
        text(ctx, "COCOA", pt(70, 79.5), 12, C.lemon)
        // conveyor with candies
        let belt = r(16, 100, 108, 8)
        ctx.fill(Path(roundedRect: belt, cornerRadius: 4), with: .color(Color(hex: 0x555566)))
        let shift = CGFloat((t * 18).truncatingRemainder(dividingBy: 27))
        let order: [Candy] = [.donut, .heart, .wrap, .bean, .cupcake]
        var cl = ctx
        cl.clip(to: Path(r(16, 80, 108, 30)))
        for i in -1..<5 { candy(cl, order[(i + 5) % 5], pt(18 + CGFloat(i) * 27 + shift, 96), 15) }
        // door
        ctx.fill(Path(roundedRect: r(60, 108, 20, 14), cornerRadius: 2), with: .color(C.chocoDark))
    }

    // MARK: Gingerbread Saloon

    static func saloon(_ ctx: G, _ t: Double) {
        ground(ctx)
        // candy cane posts
        for x in [CGFloat(10), 124] {
            let post = Path(roundedRect: r(x, 62, 6, 60), cornerRadius: 3)
            ctx.fill(post, with: .color(.white))
            var stripes = ctx
            stripes.clip(to: post)
            for k in 0..<8 {
                var s = Path(); let y = 60 + CGFloat(k) * 9
                s.move(to: pt(x, y)); s.addLine(to: pt(x + 6, y - 4)); s.addLine(to: pt(x + 6, y)); s.addLine(to: pt(x, y + 4)); s.closeSubpath()
                stripes.fill(s, with: .color(Color(hex: 0xE8193C)))
            }
            ctx.stroke(post, with: .color(Color(hex: 0xB0102A)), lineWidth: 1.5)
        }
        let walls = Path(roundedRect: r(20, 58, 100, 64), cornerRadius: 4)
        box(ctx, walls, Color(hex: 0xF5B06A), Color(hex: 0xC66A26), Color(hex: 0x8A4310))
        var roof = Path()
        roof.move(to: pt(8, 64)); roof.addLine(to: pt(70, 14)); roof.addLine(to: pt(132, 64)); roof.closeSubpath()
        box(ctx, roof, Color(hex: 0xA65A28), Color(hex: 0x7A3E18), Color(hex: 0x5A2A0C))
        // icing zigzag
        var icing = Path()
        let steps = 12
        for i in 0...steps {
            let f = CGFloat(i) / CGFloat(steps)
            let a = pt(8 + 62 * f, 64 - 50 * f)
            let q = i % 2 == 0 ? a : pt(a.x + 2, a.y + 6)
            if i == 0 { icing.move(to: q) } else { icing.addLine(to: q) }
        }
        for i in 0...steps {
            let f = CGFloat(i) / CGFloat(steps)
            let a = pt(70 + 62 * f, 14 + 50 * f)
            let q = i % 2 == 0 ? a : pt(a.x - 2, a.y + 6)
            icing.addLine(to: q)
        }
        ctx.stroke(icing, with: .color(.white), style: StrokeStyle(lineWidth: 4, lineCap: .round, lineJoin: .round))
        // gum drops on roof
        let drops: [(CGFloat, CGFloat, Color)] = [(42, 40, Color(hex: 0xE8193C)), (70, 26, C.mint), (98, 40, C.lemon)]
        for d in drops {
            var g = Path(); g.addArc(center: pt(d.0, d.1 + 4), radius: 6, startAngle: .degrees(180), endAngle: .degrees(0), clockwise: false); g.closeSubpath()
            ctx.fill(g, with: .color(d.2)); ctx.stroke(g, with: .color(.white.opacity(0.7)), lineWidth: 1)
        }
        // sign
        let sign = r(34, 50, 72, 16)
        ctx.fill(Path(roundedRect: sign, cornerRadius: 3), with: .color(C.cream))
        ctx.stroke(Path(roundedRect: sign, cornerRadius: 3), with: .color(Color(hex: 0x8A4310)), lineWidth: 2)
        text(ctx, "SALOON", pt(70, 58.5), 11, Color(hex: 0xB0102A))
        // windows with icing cross
        for (i, x) in [CGFloat(28), 94].enumerated() {
            window(ctx, r(x, 72, 18, 18), t, seed: Double(i) * 2)
            ctx.stroke(Path { p in p.move(to: pt(x + 9, 72)); p.addLine(to: pt(x + 9, 90)); p.move(to: pt(x, 81)); p.addLine(to: pt(x + 18, 81)) }, with: .color(.white), lineWidth: 2.5)
        }
        // swinging doors
        let swing = sin(t * 2.2) * 0.12
        for (k, x) in [CGFloat(56), 70].enumerated() {
            var d = ctx
            d.translateBy(x: k == 0 ? x : x + 14, y: 98)
            d.scaleBy(x: CGFloat(1 - abs(swing)), y: 1)
            let rr = k == 0 ? r(0, 0, 14, 18) : r(-14, 0, 14, 18)
            d.fill(Path(roundedRect: rr, cornerRadius: 2), with: .color(Color(hex: 0x7A3E18)))
            d.stroke(Path(roundedRect: rr, cornerRadius: 2), with: .color(C.lemon), lineWidth: 1.5)
        }
        ctx.fill(Path(r(54, 116, 32, 6)), with: .color(Color(hex: 0x5A2A0C)))
        // candy buttons on facade
        for (i, x) in [CGFloat(36), 104].enumerated() {
            ctx.fill(Path(ellipseIn: r(x - 3, 100, 6, 6)), with: .color(i == 0 ? C.mint : C.pink))
            ctx.fill(Path(ellipseIn: r(x - 3, 110, 6, 6)), with: .color(i == 0 ? C.lemon : C.grape))
        }
    }

    // MARK: Cotton Candy Palace

    static func palace(_ ctx: G, _ t: Double) {
        ground(ctx, w: 126)
        // towers
        for (i, x) in [CGFloat(12), 106].enumerated() {
            let tower = Path(roundedRect: r(x, 54, 22, 68), cornerRadius: 4)
            box(ctx, tower, .white, Color(hex: 0xD8ECFF), C.skyDeep)
            window(ctx, r(x + 6, 70, 10, 14), t, glow: Color(hex: 0xCFF4FF), seed: Double(i))
            let bob = sin(t * 1.6 + Double(i) * 1.3) * 2
            let cloud = Cloud().path(in: r(x - 10, 26 + bob, 42, 32))
            ctx.fill(cloud, with: .linearGradient(Gradient(colors: [i == 0 ? Color(hex: 0xFFC6E2) : Color(hex: 0xC6E6FF), i == 0 ? C.pink : C.sky]), startPoint: pt(0, 26), endPoint: pt(0, 58)))
            ctx.stroke(cloud, with: .color(.white.opacity(0.9)), lineWidth: 2)
            // stick of cotton candy
            ctx.fill(Path(r(x + 10, 18 + bob, 2, 10)), with: .color(.white))
        }
        // dome
        let dome = Path(ellipseIn: r(38, 34, 64, 58))
        ctx.fill(dome, with: .radialGradient(Gradient(colors: [.white, Color(hex: 0xFFC6E2), C.pink]), center: pt(58, 46), startRadius: 2, endRadius: 50))
        ctx.stroke(dome, with: .color(C.berry), lineWidth: 2.5)
        for k in 0..<5 {
            let x = 46 + CGFloat(k) * 12
            ctx.stroke(Path { p in p.move(to: pt(70, 34)); p.addQuadCurve(to: pt(x, 80), control: pt((x + 70) / 2 - 4, 44)) }, with: .color(.white.opacity(0.6)), lineWidth: 1.5)
        }
        // spire + flag
        ctx.fill(Path { p in p.move(to: pt(66, 36)); p.addLine(to: pt(70, 12)); p.addLine(to: pt(74, 36)); p.closeSubpath() }, with: .color(C.gold))
        let wave = sin(t * 4) * 3
        ctx.fill(Path { p in p.move(to: pt(70, 12)); p.addQuadCurve(to: pt(86, 14 + wave), control: pt(78, 8 - wave)); p.addLine(to: pt(70, 20)); p.closeSubpath() }, with: .color(C.mint))
        // base
        let base = Path(roundedRect: r(30, 78, 80, 44), cornerRadius: 6)
        box(ctx, base, .white, Color(hex: 0xFFE3F0), C.berry)
        var door = Path()
        door.move(to: pt(58, 122)); door.addLine(to: pt(58, 100)); door.addArc(center: pt(70, 100), radius: 12, startAngle: .degrees(180), endAngle: .degrees(0), clockwise: false)
        door.addLine(to: pt(82, 122)); door.closeSubpath()
        ctx.fill(door, with: .linearGradient(Gradient(colors: [C.sky, C.skyDeep]), startPoint: pt(0, 88), endPoint: pt(0, 122)))
        ctx.stroke(door, with: .color(.white), lineWidth: 2)
        for (i, x) in [CGFloat(38), 90].enumerated() { window(ctx, r(x, 90, 12, 14), t, glow: Color(hex: 0xFFE0F0), seed: Double(i) + 3) }
        // sparkles
        for k in 0..<5 {
            let ph = (t * 0.6 + Double(k) * 0.2).truncatingRemainder(dividingBy: 1)
            let a = sin(ph * .pi)
            let q = pt(20 + CGFloat(k) * 25, 20 + CGFloat((k * 37) % 50))
            ctx.fill(CandyArt.star(q, 4 * CGFloat(a) + 1, 1.5 * CGFloat(a) + 0.5, points: 4), with: .color(.white.opacity(a)))
        }
    }

    // MARK: Sugar Crown Grand

    static func grand(_ ctx: G, _ t: Double) {
        // searchlights
        for k in 0..<2 {
            var b = ctx
            b.translateBy(x: k == 0 ? 30 : 110, y: 90)
            b.rotate(by: .radians(sin(t * 0.8 + Double(k) * 2.5) * 0.6 + (k == 0 ? -0.25 : 0.25)))
            var beam = Path(); beam.move(to: .zero); beam.addLine(to: pt(-14, -110)); beam.addLine(to: pt(14, -110)); beam.closeSubpath()
            b.fill(beam, with: .linearGradient(Gradient(colors: [C.lemon.opacity(0.55), .clear]), startPoint: .zero, endPoint: pt(0, -110)))
        }
        ground(ctx, w: 130)
        // base with columns
        let base = Path(roundedRect: r(8, 86, 124, 36), cornerRadius: 4)
        box(ctx, base, C.cream, Color(hex: 0xFFE2B0), C.goldDeep)
        for i in 0..<7 {
            let x = 14 + CGFloat(i) * 18
            ctx.fill(Path(roundedRect: r(x, 92, 8, 30), cornerRadius: 2), with: .linearGradient(Gradient(colors: [.white, Color(hex: 0xF4D38A)]), startPoint: pt(x, 0), endPoint: pt(x + 8, 0)))
        }
        ctx.fill(Path(roundedRect: r(58, 98, 24, 24), cornerRadius: 3), with: .linearGradient(Gradient(colors: [C.berry, Color(hex: 0x7A0F3F)]), startPoint: pt(0, 98), endPoint: pt(0, 122)))
        ctx.stroke(Path(roundedRect: r(58, 98, 24, 24), cornerRadius: 3), with: .color(C.gold), lineWidth: 2)
        // middle tier
        let mid = Path(roundedRect: r(20, 56, 100, 32), cornerRadius: 4)
        box(ctx, mid, Color(hex: 0xFF8CC0), C.berry, Color(hex: 0x8A0F45))
        let sign = r(30, 62, 80, 20)
        ctx.fill(Path(roundedRect: sign, cornerRadius: 5), with: .color(Color(hex: 0x5A0A30)))
        bulbs(ctx, sign.insetBy(dx: -2, dy: -2), t, step: 7)
        let glow = 0.75 + 0.25 * sin(t * 5)
        text(ctx, "GRAND", pt(70, 72.5), 14, C.lemon.opacity(glow))
        // top tier
        let top = Path(roundedRect: r(42, 30, 56, 28), cornerRadius: 4)
        box(ctx, top, Color(hex: 0xFFE38A), C.gold, C.goldDeep)
        for (i, x) in [CGFloat(48), 64, 80].enumerated() { window(ctx, r(x, 36, 12, 16), t, glow: .white, seed: Double(i)) }
        // crown
        var crown = Path()
        crown.move(to: pt(46, 30)); crown.addLine(to: pt(46, 12)); crown.addLine(to: pt(58, 22)); crown.addLine(to: pt(70, 4))
        crown.addLine(to: pt(82, 22)); crown.addLine(to: pt(94, 12)); crown.addLine(to: pt(94, 30)); crown.closeSubpath()
        box(ctx, crown, Color(hex: 0xFFF1B0), C.gold, C.goldDeep)
        let gems: [(CGFloat, CGFloat, Color)] = [(46, 12, C.pink), (70, 4, Color(hex: 0xE8193C)), (94, 12, C.mint), (58, 24, C.sky), (82, 24, C.grape)]
        for g in gems {
            ctx.fill(Path(ellipseIn: r(g.0 - 3.5, g.1 - 3.5, 7, 7)), with: .color(g.2))
            ctx.stroke(Path(ellipseIn: r(g.0 - 3.5, g.1 - 3.5, 7, 7)), with: .color(.white), lineWidth: 1)
        }
        let sh = (t * 0.5).truncatingRemainder(dividingBy: 1)
        ctx.fill(CandyArt.star(pt(70, 4), 7 * CGFloat(sin(sh * .pi)), 2, points: 4), with: .color(.white))
    }

    // MARK: Piggy Bank

    static func piggy(_ ctx: G, _ t: Double, _ k: PiggySkin = PiggySkin.all[0]) {
        ground(ctx, w: 100)
        let ped = Path(roundedRect: r(30, 100, 80, 22), cornerRadius: 5)
        box(ctx, ped, C.cream, Color(hex: 0xFFDDB8), C.caramel)
        text(ctx, "BANK", pt(70, 111.5), 12, C.caramel)
        let breathe = 1 + 0.02 * sin(t * 2)
        var g = ctx
        g.translateBy(x: 70, y: 70); g.scaleBy(x: breathe, y: breathe); g.translateBy(x: -70, y: -70)
        for x in [CGFloat(44), 58, 80, 94] { box(g, Path(roundedRect: r(x - 6, 82, 12, 20), cornerRadius: 4), k.limb.0, k.limb.1, k.line, 2) }
        let earDark = k.pattern == .panda || k.pattern == .zebra
        var ear = Path(); ear.move(to: pt(44, 40)); ear.addLine(to: pt(50, 22)); ear.addLine(to: pt(60, 36)); ear.closeSubpath()
        box(g, ear, earDark ? k.limb.0 : k.light, earDark ? k.limb.1 : k.mid, k.line, 2)
        let body = Path(ellipseIn: r(26, 32, 92, 64))
        g.fill(body, with: .radialGradient(Gradient(colors: [k.light, k.mid, k.dark]), center: pt(56, 48), startRadius: 2, endRadius: 70))
        piggyPattern(g, k, body, t)
        g.stroke(body, with: .color(k.line), lineWidth: 2.5)
        var ear2 = Path(); ear2.move(to: pt(84, 38)); ear2.addLine(to: pt(96, 20)); ear2.addLine(to: pt(100, 42)); ear2.closeSubpath()
        box(g, ear2, earDark ? k.limb.0 : k.light, earDark ? k.limb.1 : k.mid, k.line, 2)
        piggyExtras(g, k, t)
        let snout = Path(ellipseIn: r(104, 54, 22, 20))
        box(g, snout, k.snout.0, k.snout.1, k.line, 2)
        g.fill(Path(ellipseIn: r(110, 60, 4, 7)), with: .color(k.line))
        g.fill(Path(ellipseIn: r(117, 60, 4, 7)), with: .color(k.line))
        if k.pattern == .panda {
            g.fill(Path(ellipseIn: r(87, 45, 15, 15)), with: .color(k.limb.1))
            g.fill(Path(ellipseIn: r(91, 49, 7, 8)), with: .color(.white))
            g.fill(Path(ellipseIn: r(93, 51, 4, 5)), with: .color(C.chocoDark))
        } else {
            g.fill(Path(ellipseIn: r(92, 50, 6, 7)), with: .color(C.chocoDark))
            g.fill(Path(ellipseIn: r(94, 51, 2, 2)), with: .color(.white))
        }
        g.fill(Path(ellipseIn: r(84, 62, 10, 5)), with: .color(Color(hex: 0xFF6FA5).opacity(0.6)))
        g.fill(Path(roundedRect: r(58, 34, 22, 5), cornerRadius: 2.5), with: .color(k.line))
        var tail = Path(); tail.move(to: pt(28, 60)); tail.addCurve(to: pt(18, 56), control1: pt(20, 66), control2: pt(14, 60)); tail.addQuadCurve(to: pt(22, 50), control: pt(24, 50))
        g.stroke(tail, with: .color(k.line), style: StrokeStyle(lineWidth: 2.5, lineCap: .round))
        CandyArt.shine(g, r(42, 42, 20, 10), angle: -25, alpha: 0.6)
        // coin dropping into the slot
        let ph = (t * 0.7).truncatingRemainder(dividingBy: 1)
        if ph < 0.6 {
            let y = 4 + CGFloat(ph / 0.6) * 30
            var c = ctx
            c.translateBy(x: 69, y: y)
            c.scaleBy(x: CGFloat(abs(cos(ph * 12))) * 0.8 + 0.2, y: 1)
            c.fill(Path(ellipseIn: r(-7, -7, 14, 14)), with: .color(C.gold))
            c.stroke(Path(ellipseIn: r(-7, -7, 14, 14)), with: .color(C.goldDeep), lineWidth: 1.5)
        }
    }
}
