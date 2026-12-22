import Foundation
import CoreGraphics

enum Huy: String, CaseIterable {
    case zipir = "zıpır", neseli = "neşeli", sakin = "sakin", uykucu = "uykucu"
    /// Kendi kendine hareket aralığı (sn), Dock gezisi aralığı (dk), yürüme hızı (nokta/sn)
    var hareket: (Double, Double) { switch self { case .zipir: (6, 18); case .neseli: (14, 38); case .sakin: (30, 75); case .uykucu: (45, 100) } }
    var gezi: (Double, Double) { switch self { case .zipir: (2, 4); case .neseli: (4, 8); case .sakin: (8, 14); case .uykucu: (15, 25) } }
    /// Dokunulmadan ne kadar ayakta bekler (sn); sonra sıkılıp oturur.
    var sabir: Double { switch self { case .zipir: 150; case .neseli: 110; case .sakin: 80; case .uykucu: 45 } }
    var hiz: Double { switch self { case .zipir: 92; case .neseli: 55; case .sakin: 42; case .uykucu: 28 } }

    /// Her günün kendi huyu var: aynı gün içinde değişmez.
    static func gununHuyu(_ d: Date) -> Huy {
        let c = Calendar.current.dateComponents([.year, .month, .day], from: d)
        var x = UInt64(c.year! * 10000 + c.month! * 100 + c.day!) &* 0x9E3779B97F4A7C15
        x = (x ^ (x >> 30)) &* 0xBF58476D1CE4E5B9; x = (x ^ (x >> 27)) &* 0x94D049BB133111EB; x ^= x >> 31
        switch x % 100 { case 0..<27: return .zipir; case 27..<58: return .neseli; case 58..<80: return .sakin; default: return .uykucu }
    }
}

/// Ekranın karakter için anlamı.
struct Mekan: Equatable {
    var minX = 0.0, maxX = 1680.0, taban = 0.0, dockUst = 83.0, dockSol = 290.0, dockSag = 1390.0, dockVar = true
    var zemin: Double { taban + 10 }
    var dockY: Double { dockUst + 2 }
    /// Yuva: sağ alt köşe. Dock köşeye kadar uzanıyorsa Dock'un üstünün sağ ucu.
    var yuvaDockta: Bool { dockVar && dockSag > maxX - 130 }
    var yuva: CGPoint { yuvaDockta ? CGPoint(x: min(dockSag, maxX) - 92, y: dockY) : CGPoint(x: maxX - 92, y: zemin) }
}

enum Is: Equatable {
    case dur, otur, bakin, zipla, don, dans, salla, esne, gerin, yaz, uzan, kardan, uyu, kestir
    case yuru(Double), atla(Double, Double), gizlice, tut, dus, sersem, kus, irkil, coskulu, birak
}
struct Adim { var i: Is; var sure: Double }

struct Girdi {
    var fare = CGPoint(x: -999, y: -999)
    var klavyeSn = 999.0   // son tuş vuruşundan beri geçen süre
    var bostaSn = 0.0      // kullanıcı ne zamandır bilgisayara dokunmuyor
    var simdi = Date()
}

final class Karakter {
    var mekan = Mekan() { didSet { if !kuruldu { konum = mekan.yuva; kuruldu = true } else if !yolda { eveDon() } } }
    var gok: Gok = .bulut { didSet { if gok != oldValue { havaDegisti() } } }
    var derece: Double?
    var huyDene: Huy?
    var konus: ((String) -> Void)?
    var beyindenSoyle: (() -> String?)?
    private(set) var konum = CGPoint.zero
    private(set) var durus = Durus(), esya = Esya()
    private(set) var dockArkasinda = false
    var mutluluk = 0.6

    private var kuruldu = false, kuyruk: [Adim] = [], is_ = Adim(i: .dur, sure: 3), t = 0.0, T = 0.0
    private var bas = CGPoint.zero, dususHizi = 0.0, dususBoyu = 0.0, faz = 0.0
    private var geziSay = 75.0, konusSay = 150.0, ilgisiz = 0.0
    private var sonFare = CGPoint(x: -999, y: -999), sevgi = 0.0, sevYon = 0.0, sevSay = 0, sevToplam = 0.0
    private var tiklar: [Double] = [], uyandi = 0.0, kirp = 2.0, yagSemsiyeSay = 0.0, tutHiz = 0.0, uzaktaydi = false
    private var simdi = Date()

    var huy: Huy { huyDene ?? Huy.gununHuyu(simdi) }
    var evde: Bool { abs(konum.x - mekan.yuva.x) < 3 && abs(konum.y - mekan.yuva.y) < 3 }
    private var yolda: Bool { switch is_.i { case .yuru, .atla, .tut, .dus, .gizlice: true; default: false } }
    var seviliyor: Bool { sevgi > 0 }
    var uyuyor: Bool { is_.i == .uyu || is_.i == .kestir }
    var sakinMi: Bool { [.dur, .otur, .uyu, .kestir, .uzan].contains(is_.i) && !seviliyor }
    var isAdi: String { "\(is_.i)" }

    private var geceUykusu: Bool {
        let c = Calendar.current.dateComponents([.hour, .minute], from: simdi), s = Double(c.hour!) + Double(c.minute!) / 60
        return s < 7.5 || s >= (huy == .uykucu ? 22.5 : 23.75)
    }
    var govdeKutusu: CGRect { CGRect(x: konum.x - 30, y: konum.y - 4, width: 60, height: is_.i == .uzan ? 54 : 50) }

    // MARK: Kullanıcının yaptıkları

    func tikla() {
        ilgisiz = 0; tiklar = tiklar.filter { T - $0 < 5 } + [T]; mutluluk = kis(mutluluk + 0.02)
        if is_.i == .uyu || is_.i == .kestir {
            if tiklar.count >= 3 { uyandi = T + 45; basla([Adim(i: .kus, sure: 4), Adim(i: .esne, sure: 2.5)]); konus?(["Uyuyordum ben…", "Beş dakika daha…"].randomElement()!) }
            else { uyandi = max(uyandi, T + 1.6) }
            return
        }
        if tiklar.count >= 6 { tiklar = []; mutluluk = kis(mutluluk - 0.08); basla([Adim(i: .kus, sure: 7)]); konus?(["Tamam tamam, yeter!", "Gıdıklanıyorum, dur!"].randomElement()!); return }
        var s: [Adim]
        switch huy {
        case .zipir: s = [[Adim(i: .don, sure: 0.9), Adim(i: .zipla, sure: 1.6)], [Adim(i: .coskulu, sure: 1.8)], [Adim(i: .dans, sure: 3)], [Adim(i: .zipla, sure: 2.4)]].randomElement()!
        case .neseli: s = [[Adim(i: .coskulu, sure: 1.8)], [Adim(i: .salla, sure: 2)], [Adim(i: .don, sure: 0.9)], [Adim(i: .irkil, sure: 1), Adim(i: .salla, sure: 1.6)]].randomElement()!
        case .sakin: s = [[Adim(i: .salla, sure: 2)], [Adim(i: .bakin, sure: 2)], [Adim(i: .coskulu, sure: 1.5)]].randomElement()!
        case .uykucu: s = [[Adim(i: .esne, sure: 2.6)], [Adim(i: .irkil, sure: 0.9), Adim(i: .esne, sure: 2.4)], [Adim(i: .salla, sure: 1.6)]].randomElement()!
        }
        if rastgele(0, 1) < 0.22 { konus?(selamlar.randomElement()!) }
        s.append(Adim(i: .dur, sure: 4)); basla(s)
    }
    private var selamlar: [String] {
        switch huy { case .zipir: ["Hadi bir şey yapalım!", "Hop!", "Yakala beni!"]; case .neseli: ["Selam!", "Buradayım!", "İyi ki geldin."]; case .sakin: ["Efendim?", "Buradayım.", "Kolay gelsin."]; case .uykucu: ["Hıı?", "Uykum var…", "Esniyorum, pardon."] }
    }
    func tut(_ f: CGPoint) { ilgisiz = 0; is_ = Adim(i: .tut, sure: 9999); kuyruk = []; t = 0; dockArkasinda = false; suru(f, 0.03) }
    func suru(_ f: CGPoint, _ dt: Double) { tutHiz += ((f.x - konum.x) / max(dt, 0.01) - tutHiz) * 0.35; konum = CGPoint(x: min(max(f.x, mekan.minX + 24), mekan.maxX - 24), y: max(mekan.zemin, f.y - 44)) }
    func birak() { guard is_.i == .tut else { return }; dususHizi = 0; dususBoyu = konum.y - yuzey(konum); basla([Adim(i: .dus, sure: 99)]) }
    func gez() { basla(geziPlani()) }
    /// Masaüstü görünmezken geçen süre: sayaçlar işler, karakter köşesine dönmüş olur.
    func geriGeldin(_ sure: Double) {
        geziSay -= sure; konusSay -= sure; ilgisiz += sure
        guard sure > 45, kuruldu, is_.i != .tut else { return }
        dockArkasinda = false; if !evde { konum = mekan.yuva; basla([]) }
        geziSay = max(geziSay, 25); konusSay = max(konusSay, 8)
        if sure > 1200, !uyuyor, !geceUykusu { uzaktaydi = false; basla([Adim(i: .coskulu, sure: 1.6), Adim(i: .salla, sure: 2)]); konus?(["Hoş geldin!", "Seni bekliyordum.", "Neredeydin?"].randomElement()!) }
    }
    func dene(_ i: Is, _ s: Double) { basla([Adim(i: i, sure: s)]) }

    // MARK: Plan

    private func yuzey(_ p: CGPoint) -> Double { mekan.dockVar && p.x > mekan.dockSol - 10 && p.x < mekan.dockSag + 10 && p.y > mekan.dockY - 30 ? mekan.dockY : mekan.zemin }
    private func basla(_ a: [Adim]) { kuyruk = a; sonraki() }
    private func sonraki() {
        if case .gizlice = is_.i { dockArkasinda = false; konum.y = mekan.dockY }
        if kuyruk.isEmpty { kuyruk = karar() }
        is_ = kuyruk.removeFirst(); t = 0; bas = konum
    }
    private func dockta(_ p: CGPoint) -> Bool { mekan.dockVar && abs(p.y - mekan.dockY) < 6 }
    private func eveYol() -> [Adim] {
        let y = mekan.yuva
        if evde { return [] }
        if mekan.yuvaDockta || !mekan.dockVar {
            return dockta(konum) || !mekan.dockVar ? [Adim(i: .yuru(y.x), sure: 99)] : [Adim(i: .atla(min(max(konum.x, mekan.dockSol + 30), mekan.dockSag - 30), mekan.dockY), sure: 0.75), Adim(i: .yuru(y.x), sure: 99)]
        }
        if dockta(konum) { return [Adim(i: .yuru(mekan.dockSag - 26), sure: 99), Adim(i: .atla(mekan.dockSag + 42, mekan.zemin), sure: 0.75), Adim(i: .yuru(y.x), sure: 99)] }
        if konum.x < mekan.dockSag { return [Adim(i: .yuru(max(mekan.minX + 40, mekan.dockSol - 36)), sure: 99), Adim(i: .atla(mekan.dockSol + 30, mekan.dockY), sure: 0.75), Adim(i: .yuru(mekan.dockSag - 26), sure: 99), Adim(i: .atla(mekan.dockSag + 42, mekan.zemin), sure: 0.75), Adim(i: .yuru(y.x), sure: 99)] }
        return [Adim(i: .yuru(y.x), sure: 99)]
    }
    private func eveDon() { basla(eveYol()) }

    private func geziPlani() -> [Adim] {
        var a: [Adim] = []
        let sol = mekan.dockVar ? mekan.dockSol + 30 : mekan.minX + 60, sag = mekan.dockVar ? mekan.dockSag - 30 : mekan.maxX - 60
        if mekan.dockVar && !dockta(konum) { a += [Adim(i: .yuru(mekan.dockSag + 42), sure: 99), Adim(i: .atla(mekan.dockSag - 26, mekan.dockY), sure: 0.75)] }
        let durak = huy == .zipir ? Int.random(in: 3...4) : huy == .uykucu ? 1 : 2
        for n in 0..<durak {
            // İlk duraklardan biri hep Dock'un uzak ucuna yakın: bütün Dock'u gezsin.
            let x = n == 0 ? rastgele(sol, sol + (sag - sol) * 0.3) : rastgele(sol, sag)
            a.append(Adim(i: .yuru(x), sure: 99)); a += oyun(gezide: true)
        }
        kuyruk = []
        return a + donusEkle()
    }
    private func donusEkle() -> [Adim] {
        if mekan.yuvaDockta || !mekan.dockVar { return [Adim(i: .yuru(mekan.yuva.x), sure: 99)] }
        return [Adim(i: .yuru(mekan.dockSag - 26), sure: 99), Adim(i: .atla(mekan.dockSag + 42, mekan.zemin), sure: 0.75), Adim(i: .yuru(mekan.yuva.x), sure: 99)]
    }
    private func oyun(gezide: Bool) -> [Adim] {
        var s: [[Adim]]
        switch huy {
        case .zipir: s = [[Adim(i: .zipla, sure: 2.4)], [Adim(i: .don, sure: 0.9), Adim(i: .don, sure: 0.9)], [Adim(i: .dans, sure: 5)], [Adim(i: .zipla, sure: 1.6), Adim(i: .salla, sure: 1.6)], [Adim(i: .bakin, sure: 2)]]
        case .neseli: s = [[Adim(i: .zipla, sure: 1.6)], [Adim(i: .dans, sure: 4)], [Adim(i: .salla, sure: 2)], [Adim(i: .bakin, sure: 4)], [Adim(i: .gerin, sure: 2.6)], [Adim(i: .yaz, sure: 14)]]
        case .sakin: s = [[Adim(i: .bakin, sure: 5)], [Adim(i: .gerin, sure: 2.8)], [Adim(i: .yaz, sure: 20)], [Adim(i: .salla, sure: 1.8)]]
        case .uykucu: s = [[Adim(i: .esne, sure: 2.8)], [Adim(i: .gerin, sure: 3)], [Adim(i: .bakin, sure: 4)], [Adim(i: .kestir, sure: gezide ? 25 : rastgele(120, 360))]]
        }
        if gezide && mekan.dockVar && huy != .uykucu { s.append([Adim(i: .gizlice, sure: 7)]) }
        return s.randomElement()!
    }
    private func karar() -> [Adim] {
        if !evde { return [Adim(i: .bakin, sure: 2)] + eveYol() }
        if geceUykusu && T > uyandi { return [Adim(i: .esne, sure: 2.4), Adim(i: .uyu, sure: 1800)] }
        let ara = rastgele(huy.hareket.0, huy.hareket.1)
        if ilgisiz >= huy.sabir { return yerles(ara) }
        return [Adim(i: .dur, sure: min(ara, max(4, huy.sabir - ilgisiz)))] + oyun(gezide: false)
    }
    /// Ayakta durmaktan sıkıldı: önce havaya, hava bir şey demiyorsa ruh hâline göre oturur.
    private func yerles(_ ara: Double) -> [Adim] {
        let ayakta = ![.otur, .uzan, .kardan, .yaz].contains(is_.i), sikildi = ayakta ? [Adim(i: huy == .uykucu ? .esne : .bakin, sure: 2.4)] : []
        switch gok {
        case .gunes: return sikildi + [Adim(i: .uzan, sure: rastgele(300, 700))]
        case .kar: return sikildi + [Adim(i: .kardan, sure: rastgele(300, 700))]
        case .yagmur, .firtina: return sikildi + [Adim(i: .otur, sure: rastgele(200, 500))]
        case .bulut, .gece:
            switch huy {
            case .zipir: return sikildi + [Adim(i: .otur, sure: rastgele(25, 60)), [Adim(i: .zipla, sure: 1.6), Adim(i: .dans, sure: 4), Adim(i: .don, sure: 0.9)].randomElement()!]
            case .neseli: return sikildi + [Adim(i: .otur, sure: rastgele(90, 200)), [Adim(i: .salla, sure: 2), Adim(i: .gerin, sure: 2.6)].randomElement()!]
            case .sakin: return sikildi + [Adim(i: .otur, sure: rastgele(80, 200)), Adim(i: .yaz, sure: rastgele(40, 120))]
            case .uykucu: return sikildi + [Adim(i: .otur, sure: rastgele(40, 90)), Adim(i: .kestir, sure: rastgele(180, 480))]
            }
        }
    }
    private func havaDegisti() {
        yagSemsiyeSay = 0
        guard kuruldu, !yolda, !uyuyor else { return }
        switch gok { case .yagmur, .firtina: basla([Adim(i: .irkil, sure: 1.6), Adim(i: .dur, sure: 12)]); case .gunes, .kar: basla([Adim(i: .bakin, sure: 1.5), Adim(i: .zipla, sure: 1.6)]); default: basla([Adim(i: .bakin, sure: 3)]) }
    }

    // MARK: Her karede

    func guncelle(_ dt: Double, _ g: Girdi) {
        T += dt; t += dt; simdi = g.simdi
        if !yolda { geziSay -= dt }; konusSay -= dt; ilgisiz += dt; mutluluk = kis(mutluluk - dt / 60000, 0.15, 1)
        sevilme(dt, g)

        // Kullanıcı uzun süre yoksa kestirir, dönünce karşılar.
        if g.bostaSn > 600, !uyuyor, !yolda { uzaktaydi = true; if evde { basla([Adim(i: .esne, sure: 2.4), Adim(i: .kestir, sure: 3600)]) } }
        if uzaktaydi, g.bostaSn < 3 { uzaktaydi = false; if is_.i == .kestir { basla([Adim(i: .gerin, sure: 1.6), Adim(i: .coskulu, sure: 1.8), Adim(i: .salla, sure: 2)]); konus?(["Hoş geldin!", "Seni bekliyordum.", "Neredeydin?"].randomElement()!) } }
        if is_.i == .uyu, !geceUykusu { basla([Adim(i: .esne, sure: 2.4), Adim(i: .gerin, sure: 2.8), Adim(i: .salla, sure: 2)]); konus?("Günaydın!") }

        let calisiyor = g.klavyeSn < 8
        if geziSay < 0, evde, !uyuyor, !seviliyor, !calisiyor, g.bostaSn < 300 { geziSay = rastgele(huy.gezi.0, huy.gezi.1) * 60; basla(geziPlani()) }
        if konusSay < 0, !uyuyor, !yolda, !calisiyor, g.bostaSn < 120 { konusSay = rastgele(35, 70) * 60; konusBir() }

        var p = Durus(), e = Esya(); let s = is_.sure, nefes = sin(T * 2) * 0.012
        p.ez = nefes; p.yaw = evde ? -0.28 : 0; if huy == .uykucu { p.kapak = 0.45 }
        e.gok = gok
        func ziplama(_ c: Double, _ boy: Double) { let q = c.truncatingRemainder(dividingBy: 1), h = kis((q - 0.2) / 0.6), j = sin(h * .pi); p.y = j * boy
            p.ez = q < 0.2 ? -0.16 * sin(q / 0.2 * .pi / 2) : j * 0.1 - (q > 0.8 ? 0.14 * sin((q - 0.8) / 0.2 * .pi) : 0); p.kolL = j * 1.2; p.kolR = j * 1.2 }

        switch is_.i {
        case .dur: if g.klavyeSn > 2 || huy == .zipir { p.yaw += sin(T * 0.23) * 0.15 }
        case .otur:
            // Bacaklarını öne uzatıp yere oturur; oturuşu ruh hâline göre değişir.
            p.otur = 1; p.y = -0.77; p.yaw = -0.15
            switch huy {
            case .zipir: p.tekme = sin(T * 5) * 0.28; p.yat = sin(T * 2.5) * 0.05
            case .neseli: p.tekme = sin(T * 2.4) * 0.16; p.yat = sin(T * 1.2) * 0.05; if T.truncatingRemainder(dividingBy: 16) > 12 { p.goz = .nese }
            case .sakin: p.egim = -0.1; p.tekme = sin(T * 0.9) * 0.05
            case .uykucu: let b = T.truncatingRemainder(dividingBy: 9) / 9; p.egim = 0.2 * yumusak(b * 1.3 - 0.2) * (b < 0.93 ? 1 : 0); p.kapak = 0.45 + 0.4 * b
            }
        case .bakin: p.bakX = sin(t * 2.2); p.yaw += sin(t * 2.2) * 0.4; p.gozBoy = 1.1
        case .zipla: ziplama(t / 0.8, 1.9); p.goz = .nese
        case .don: ziplama(t / 0.9, 2.1); p.yaw += yumusak(t / 0.9 * 1.3 - 0.15) * 2 * .pi; p.goz = .nese
        case .dans: p.yat = sin(t * 7) * 0.14; p.kolL = 0.6 + sin(t * 7) * 0.6; p.kolR = 0.6 - sin(t * 7) * 0.6; faz += dt * 8; p.adim = 0.3; p.yaw += sin(t * 3.5) * 0.4; p.goz = .nese
        case .salla: p.kolR = 1.1 + sin(t * 13) * 0.35; p.yat = -0.06; p.goz = .nese; p.yaw = 0
        case .esne: let k = sin(kis(t / s) * .pi); p.ez = 0.12 * k; p.egim = -0.2 * k; p.kolL = k * 0.9; p.kolR = k * 0.9; p.goz = k > 0.35 ? .uyku : .acik
        case .gerin: let k = sin(kis(t / s) * .pi); p.ez = 0.2 * k; p.kolL = 1.3 * k; p.kolR = 1.3 * k; p.goz = k > 0.4 ? .nese : .acik; p.yat = sin(t * 3) * 0.05 * k
        case .yaz: e.bilgisayar = true; p.otur = 1; p.y = -0.77; p.yaw = 0; p.egim = 0.04; p.bakY = -0.8; p.kolL = 0.15 + abs(sin(t * 11)) * 0.25; p.kolR = 0.15 + abs(cos(t * 9)) * 0.25; if t.truncatingRemainder(dividingBy: 7) > 5.8 { p.kolL = 0; p.kolR = 0; p.bakY = 0.6; p.bakX = 0.5 }
        case .uzan:
            e.sezlong = true; let h = kis((t - 1.5) / 0.7), k = yumusak(h); p.yaw = 0.42 * k + p.yaw * (1 - k); p.y = 0.17 * k + sin(h * .pi) * 2.2; p.egim = -0.72 * k; p.otur = k
            p.goz = t > 2.4 ? .gozluk : .nese; if t > 2.6 { p.tekme = sin(T * 3.2) * 0.13; p.kolL = 0.5 + sin(T * 1.6) * 0.1; p.kolR = 0.25 }
        case .kardan:
            e.kardanAdam = true; if t < 5.4 { p.yaw = 0.75; p.kolL = 0.5 + sin(t * 9) * 0.4; p.kolR = 0.5 - sin(t * 9) * 0.4; p.ez = sin(t * 9) * 0.03; p.goz = .nese } else if t < 8 { ziplama(t / 0.8, 1); p.goz = .nese } else { p.otur = 1; p.y = -0.77; p.yaw = 0.25; p.tekme = sin(T * 2) * 0.1; p.yat = sin(T * 22) * 0.012 }
        case .uyu, .kestir: e.kapson = true; e.battaniye = is_.i == .uyu; p.goz = T < uyandi ? .kus : .uyku; p.y = e.battaniye ? -0.15 : -0.25; p.ez = sin(T * 1.7) * 0.03; p.yat = 0.05; p.yaw = 0
            if gok == .yagmur || gok == .firtina { e.siperlik = true }
        case .yuru(let x):
            var hiz = huy.hiz; if gok == .yagmur || gok == .firtina { hiz *= 1.15 }
            let fark = x - konum.x, yon = fark >= 0 ? 1.0 : -1.0
            if !seviliyor { let v = hiz * yumusak(t * 3 + 0.2), adim = min(abs(fark), v * dt); konum.x += adim * yon; faz += adim / 6.4 * (huy == .uykucu ? 1.1 : 1); p.adim = 0.62 }
            p.yaw = yon * 1.05; p.yat = sin(faz) * 0.03; if huy == .zipir { p.goz = .nese }
            if abs(fark) < 1 { sonraki() }
        case .atla(let x, let y):
            let k = kis((t - 0.1) / (s - 0.2)); konum.x = bas.x + (x - bas.x) * k; konum.y = bas.y + (y - bas.y) * k + sin(k * .pi) * 40; p.yaw = x > bas.x ? 0.8 : -0.8; p.kolL = sin(k * .pi) * 1.2; p.kolR = p.kolL; p.ez = t < 0.1 ? -0.15 : (k > 0.95 ? -0.12 : 0.08); p.goz = .nese
            if t >= s { konum = CGPoint(x: x, y: y) }
        case .gizlice:
            // Dock'un arkasına iner, usulca başını çıkarıp bakar.
            e.gizliGok = true; p.yaw = 0; let ust = mekan.dockY
            if t < 0.35 { konum.y = ust + sin(t / 0.35 * .pi / 2) * 34 } else if t < 0.8 { dockArkasinda = true; konum.y = ust + 34 - yumusak((t - 0.35) / 0.45) * 90 }
            else if t < s - 0.6 { let k = yumusak((t - 1.6) / 0.9) * (1 - yumusak((t - s + 1.6) / 0.5)); konum.y = ust - 56 + k * 34; p.bakX = sin(t * 2.4); p.gozBoy = 1.2 } else { let k = kis((t - s + 0.6) / 0.6); konum.y = ust - 56 * (1 - k) + sin(k * .pi) * 44; if k > 0.55 { dockArkasinda = false }; p.goz = .nese; p.kolL = 1; p.kolR = 1 }
        case .tut: p.yat = kis(-tutHiz * 0.0011, -0.5, 0.5) + sin(T * 5) * 0.06; tutHiz *= exp(-dt * 6); p.kolL = 1.1; p.kolR = 1.1; faz += dt * 11; p.adim = 0.55; p.gozBoy = 1.3; p.goz = t > 6 ? .nese : .acik; p.yaw = 0; p.ez = 0.07
        case .dus:
            let y = yuzey(CGPoint(x: konum.x, y: konum.y + 40)); dususHizi += 1900 * dt; konum.y -= dususHizi * dt; p.gozBoy = 1.35; p.kolL = 1.3; p.kolR = 1.3; p.ez = 0.1; p.yaw = 0
            if konum.y <= y { konum.y = y; let sert = dususBoyu > 260; basla((sert ? [Adim(i: .sersem, sure: 3.4)] : [Adim(i: .birak, sure: 0.5), Adim(i: .coskulu, sure: 1.6)]) + [Adim(i: .bakin, sure: rastgele(3, 6)), Adim(i: .dur, sure: rastgele(3, 8))]) }
        case .birak: p.ez = -0.24 * (1 - kis(t / 0.4)); p.goz = .nese
        case .sersem: e.sersem = true; p.goz = .sersem; p.yat = sin(t * 4) * 0.12; p.ez = -0.2 * (1 - kis(t / 0.4)); p.yaw = sin(t * 2) * 0.2
        case .kus: p.yaw = t > 0.5 && s > 5 ? 2.7 : 0.35; p.goz = .kus; p.egim = 0.06
        case .irkil: p.y = sin(kis(t / 0.35) * .pi) * 0.9; p.gozBoy = 1.4; p.kolL = t < 0.5 ? 1 : 0.2; p.kolR = p.kolL; p.bakY = 1; p.yaw = 0
        case .coskulu: ziplama(t / 0.6, 0.9); p.goz = .mutlu; p.yaw = 0; if t < 1.2 { e.kalp = true }
        }

        // Hava kıyafeti
        let islak = evde && !yolda && (gok == .yagmur || gok == .firtina)
        if !evde || yolda { e.gizliGok = true } // Gezerken peşinden güneş ya da bulut gelmez.
        if islak { yagSemsiyeSay += dt }
        if islak, !e.siperlik, ![.tut, .dus, .gizlice, .sersem].contains(is_.i), yagSemsiyeSay > 1.3 { e.semsiye = true; p.kolR = max(0.3, min(p.kolR, 0.5)); if is_.i == .dur, evde { p.bakY = sin(T * 0.7) > 0.2 ? 0.8 : 0; p.ayakVur = sin(T * 0.31) > 0.6 } }
        if (gok == .kar || (derece ?? 20) <= 2), !e.kapson, !e.sezlong { e.kislik = true }

        // Sevilirken: gözler kapanır, fareye doğru yaslanır, kalpler çıkar.
        if seviliyor, is_.i != .tut, is_.i != .dus {
            e.kalp = true; if p.goz != .gozluk { p.goz = .mutlu }; p.yat += kis((g.fare.x - konum.x) / 30, -1, 1) * -0.12; p.ez += sin(T * 16) * 0.02; p.kolL = max(p.kolL, 0.3); if is_.i == .dur { p.yaw = 0; p.ayakVur = sevToplam > 3 }
        } else if p.goz == .acik, [.dur, .otur, .bakin].contains(is_.i) {
            // Yakındaki fareyi gözüyle izler.
            let dx = g.fare.x - konum.x, dy = g.fare.y - konum.y - 25, u = (dx * dx + dy * dy).squareRoot()
            if u < 260, g.bostaSn < 4 { p.bakX = kis(dx / 90, -1, 1); p.bakY = kis(dy / 90, -1, 1); p.yaw += (kis(dx / 200, -1, 1) * 0.5 - p.yaw) * 0.6 }
        }
        kirp -= dt; if kirp < 0 { if kirp < -0.13 { kirp = rastgele(1.8, 5.5) }; p.kapak = 1 }
        p.faz = faz; durus = p; esya = e
        if t >= is_.sure { sonraki() }
    }

    private func sevilme(_ dt: Double, _ g: Girdi) {
        let icte = govdeKutusu.insetBy(dx: -5, dy: -5).contains(g.fare), dx = g.fare.x - sonFare.x, dy = g.fare.y - sonFare.y
        sonFare = g.fare; sevgi = max(0, sevgi - dt)
        guard icte, is_.i != .tut else { sevYon *= exp(-dt * 3); if sevgi == 0 { sevSay = 0; sevToplam = 0 }; return }
        let yol = abs(dx) + abs(dy)
        if yol > 1.5 {
            let b = abs(dx) > abs(dy) ? dx : dy
            if b * sevYon < 0 { sevSay += 1 }
            sevYon = b
            if sevSay >= 2 {
                if sevgi == 0 { ilgisiz = 0; if is_.i == .kus { basla([Adim(i: .dur, sure: 5)]) } }
                sevgi = 1.1; sevToplam += dt; mutluluk = kis(mutluluk + dt * 0.03)
                if huy == .uykucu, sevToplam > 7, is_.i == .dur { sevToplam = 0; basla([Adim(i: .esne, sure: 2.4), Adim(i: .kestir, sure: 60)]) }
            }
        }
    }

    // MARK: Konuşma

    func konusBir(zorla: Bool = false) {
        if ilgisiz > 4 * 3600, !zorla { ilgisiz = 0; konus?(["Bugün beni hiç sevmedin.", "Fareyle azıcık sevsen?"].randomElement()!); return }
        if zorla || rastgele(0, 1) < 0.65, let s = beyindenSoyle?() { konus?(s) } else { konus?(havadan()) }
        if is_.i == .dur { basla([Adim(i: .salla, sure: 1.8), Adim(i: .dur, sure: 8)]) }
    }
    private func havadan() -> String {
        let d = derece.map { "\(Int($0.rounded()))°" } ?? ""
        var s: [String]
        switch gok {
        case .gunes: s = ["Hava \(d), tam güneşlenmelik.", "Dışarısı güneşli. Biraz çıksan?"]
        case .yagmur: s = ["Yağmur yağıyor, şemsiyeni unutma.", "Dışarısı ıslak, ben şemsiyenin altındayım."]
        case .firtina: s = ["Gök gürlüyor, içeride kalalım.", "Fırtına var, dikkat et."]
        case .kar: s = ["Kar yağıyor! Kardan adama bak.", "Hava \(d), sıkı giyin."]
        case .bulut: s = ["Hava kapalı, \(d).", "Bulutlar geçsin, güneşleneceğim."]
        case .gece: s = ["Ay çıktı.", "Akşam oldu, biraz dinlen."]
        }
        s += huy == .zipir ? ["Bugün yerimde duramıyorum!"] : huy == .uykucu ? ["Bugün çok uykum var."] : ["Kolay gelsin.", "Su içtin mi?"]
        return s.randomElement()!.replacingOccurrences(of: ", .", with: ".").replacingOccurrences(of: "Hava , ", with: "Hava ")
    }
}
