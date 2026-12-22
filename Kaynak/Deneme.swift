import AppKit
import SceneKit

/// Geliştirme denetimleri: sahneyi resme çizer, bir günü hızlandırıp davranışı ölçer.
enum Deneme {
    static func calistir(_ a: [String]) {
        switch a[0] {
        case "--kare": kareler(a[1], a.count > 2 ? Int(a[2])! : 3)
        case "--simge": simge(a[1])
        case "--gun": gun()
        case "--beyin": let b = Beyin(); for s in b.adaylar(Date()) { print("•", s) }
        case "--mekan": print(Uygulama.mekan(NSScreen.screens[0]), Huy.gununHuyu(Date()).rawValue)
        default: print("bilinmeyen seçenek")
        }
    }
    static func ciz(_ s: Sahne, _ k: Double) -> NSImage {
        let r = SCNRenderer(device: MTLCreateSystemDefaultDevice(), options: nil); r.scene = s.scn; r.pointOfView = s.kamera
        return r.snapshot(atTime: 0, with: CGSize(width: Sahne.en * k, height: Sahne.boy * k), antialiasingMode: .multisampling4X)
    }
    static func yaz(_ i: NSImage, _ yol: String) { try! NSBitmapImageRep(data: i.tiffRepresentation!)!.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: yol)) }

    static func kareler(_ yol: String, _ olcek: Int) {
        let L: [(String, Gok, Is, Double, Huy)] = [("güneş", .gunes, .uzan, 6, .neseli), ("yağmur", .yagmur, .dur, 5, .neseli), ("fırtına", .firtina, .dur, 6.15, .neseli), ("kar", .kar, .kardan, 9, .neseli),
            ("gece", .gece, .uyu, 5, .sakin), ("gece yağmur", .yagmur, .uyu, 5, .sakin), ("yürü", .bulut, .yuru(400), 2.2, .neseli), ("zıpla", .bulut, .zipla, 1.2, .zipir),
            ("mutlu", .gunes, .coskulu, 1.0, .neseli), ("küs", .bulut, .kus, 0.45, .neseli), ("yaz", .bulut, .yaz, 3, .neseli), ("sersem", .bulut, .sersem, 1.5, .neseli),
            ("tut", .gunes, .tut, 1.2, .neseli), ("esne", .gece, .esne, 1.3, .uykucu), ("dans", .bulut, .dans, 1.0, .zipir), ("dur", .gunes, .dur, 3, .uykucu)]
        let sut = 4, k = Double(olcek), w = Sahne.en * k / 2, h = Sahne.boy * k / 2, n = (L.count + sut - 1) / sut
        let im = NSImage(size: NSSize(width: w * Double(sut), height: h * Double(n))); let gun = Calendar.current.date(bySettingHour: 14, minute: 0, second: 0, of: Date())!
        var cizimler: [NSImage] = []
        for (_, g, i, t, huy) in L {
            let s = Sahne(), c = Karakter(); c.huyDene = huy; c.gok = g; c.mekan = Mekan(); c.dene(i, i == .uyu || i == .uzan || i == .dur || i == .kardan ? 500 : (i == .esne ? 2.6 : 8))
            var x = 0.0; while x < t { c.guncelle(1 / 60, Girdi(simdi: gun)); s.guncelle(c.durus, c.esya, 1 / 60); x += 1 / 60 }
            cizimler.append(ciz(s, k))
        }
        im.lockFocus(); NSGradient(starting: renk(0x5B7FA6), ending: renk(0xB9AFA8))!.draw(in: NSRect(origin: .zero, size: im.size), angle: -90)
        for (j, c) in cizimler.enumerated() { let r = NSRect(x: Double(j % sut) * w, y: Double(n - 1 - j / sut) * h, width: w, height: h); c.draw(in: r); (L[j].0 as NSString).draw(at: NSPoint(x: r.minX + 8, y: r.maxY - 22), withAttributes: [.font: NSFont.systemFont(ofSize: 14), .foregroundColor: NSColor.white]) }
        im.unlockFocus(); yaz(im, yol)
    }
    static func simge(_ yol: String) {
        let s = Sahne(); var d = Durus(); d.goz = .nese; d.yaw = -0.3; var e = Esya(); e.gok = nil; for _ in 0..<60 { s.guncelle(d, e, 1 / 60) }
        let k = 16.0, p = ciz(s, k), im = NSImage(size: NSSize(width: 1024, height: 1024)); im.lockFocus()
        let z = NSBezierPath(roundedRect: NSRect(x: 100, y: 100, width: 824, height: 824), xRadius: 185, yRadius: 185); NSGradient(starting: renk(0xFFF4E6), ending: renk(0xF3CFAE))!.draw(in: z, angle: -90); z.addClip()
        let o = 1.0, kes = NSRect(x: (Sahne.en / 2 - 36) * k, y: 2 * k, width: 72 * k, height: 72 * k); _ = o
        p.draw(in: NSRect(x: 100, y: 130, width: 824, height: 824), from: kes, operation: .sourceOver, fraction: 1); im.unlockFocus(); yaz(im, yol)
    }
    /// 9:00–23:59 arasını hızlandırır; nerede ne kadar kaldığını ve sınır dışına çıkıp çıkmadığını yazar.
    static func gun() {
        for h in Huy.allCases { for g in [Gok.bulut, .gunes, .yagmur, .kar] {
            let c = Karakter(); c.huyDene = h; c.gok = g; let m = Mekan(); c.mekan = m; c.beyindenSoyle = { "x" }; var soz = 0; c.konus = { _ in soz += 1 }
            var bas = Calendar.current.date(bySettingHour: 9, minute: 0, second: 0, of: Date())!, ev = 0, top = 0, dis = 0, minX = 9999.0, gezi = 0, evde = true, isler: [String: Int] = [:], x = 0.0
            while x < 14.5 * 3600 { let dt = 1.0 / 20; c.guncelle(dt, Girdi(simdi: bas)); bas += dt; x += dt; top += 1; let e = c.konum.x > m.dockSag; if e { ev += 1 }; if evde, !e { gezi += 1 }; evde = e; minX = min(minX, c.konum.x)
                if c.konum.x < m.minX || c.konum.x > m.maxX || c.konum.y < m.taban || c.konum.y > 400 { dis += 1 }; isler[c.isAdi.components(separatedBy: "(")[0], default: 0] += 1 }
            let en = isler.sorted { $0.value > $1.value }.prefix(6).map { "\($0.key) %\($0.value * 100 / top)" }.joined(separator: ", ")
            print("\(h.rawValue)/\(g.rawValue): köşede %\(ev * 100 / top), \(gezi) gezi, en sol x=\(Int(minX)), \(soz) söz, sınır dışı \(dis) | \(en)")
        } }
    }
}
