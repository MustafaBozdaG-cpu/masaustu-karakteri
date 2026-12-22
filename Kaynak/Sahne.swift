import AppKit
import SceneKit

enum Gok: String, CaseIterable { case gunes, yagmur, firtina, kar, bulut, gece }
enum Goz { case acik, nese, mutlu, uyku, gozluk, kus, sersem }

/// Karakterin o anki duruşu. Beyin hedefi yazar, sahne yumuşatarak uygular.
struct Durus {
    var y = 0.0, yaw = 0.0, egim = 0.0, yat = 0.0, ez = 0.0, kolL = 0.0, kolR = 0.0
    var otur = 0.0, tekme = 0.0, adim = 0.0, faz = 0.0, kapak = 0.0, bakX = 0.0, bakY = 0.0, gozBoy = 1.0
    var goz = Goz.acik
    var ayakVur = false
}

/// Sahnede görünmesi istenen eşyalar.
struct Esya {
    var gok: Gok? = .bulut
    var semsiye = false, sezlong = false, kardanAdam = false, battaniye = false, kapson = false
    var kislik = false, bilgisayar = false, siperlik = false, sersem = false, gizliGok = false, kalp = false
}

final class Sahne {
    static let olcek = 11.1            // bir birimin ekrandaki boyu (nokta)
    static let en = 260.0, boy = 196.0 // pencere boyutu
    static let zemin = 16.0            // karakterin bastığı çizginin pencere altına uzaklığı

    let scn = SCNScene(), kamera = SCNNode()
    private(set) var d = Durus()
    private var ilk = true, t = 0.0
    private let kok: SCNNode, pet: SCNNode, govde: SCNNode
    private var kollar: [SCNNode] = [], bacaklar: [(SCNNode, Double)] = [], gozler: [Goz: SCNNode] = [:]
    private let yagSemsiye: Semsiye, plajSemsiye: Semsiye
    private let kislik: SCNNode, atki: SCNNode, kapson: SCNNode, sezlong: SCNNode, icecek: SCNNode, battaniye: SCNNode, laptop: SCNNode
    private let gunes: SCNNode, isinlar: SCNNode, yagBulut: SCNNode, karBulut: SCNNode, akBulut: SCNNode, ay: SCNNode, simsek: SCNNode, golcuk: SCNNode
    private var ayYildiz: [SCNNode] = [], sersemYildiz: [SCNNode] = [], zz: [SCNNode] = [], kartop: [SCNNode] = []
    private let kardan: SCNNode
    private var yay: [String: Yay] = [:]
    private var kardanSure = 0.0, simsekSay = 6.0, simsekPar = 0.0, sonPar = -1.0, kalpSay = 0.0
    private(set) var simsekCakti = false

    private struct Damla { var n: SCNNode, x = 0.0, y = 0.0, z = 0.0, v = 12.0 }
    private struct Sicrama { var n: SCNNode, p = D3.zero, v = D3.zero, l = 0.0 }
    private struct Kalp { var n: SCNNode, l = 0.0, x = 0.0, f = 0.0 }
    private var damlalar: [Damla] = [], sicramalar: [Sicrama] = [], halkalar: [Sicrama] = [], taneler: [Damla] = [], kalpler: [Kalp] = []
    private var si = 0, hi = 0

    init() {
        kok = scn.rootNode
        let ten = malzeme(0xE07F50, puruz: 0.55, cila: 0.2), murekkep = malzeme(0x15181D, puruz: 0.4), cam = malzeme(0x0B0D12, puruz: 0.08, cila: 1)
        let ahsap = malzeme(0xA9713F, puruz: 0.65), beyaz = malzeme(0xFFFFFF, puruz: 0.85), kirmizi = malzeme(0xE2483D), mavi = malzeme(0x2F78B7, puruz: 0.9)
        let mor = malzeme(0x6A5FC1, puruz: 0.9), turuncu = malzeme(0xF08A2C), kumas = malzeme(0xF7E9D2, puruz: 0.9), ortu = malzeme(0x5F86CC, puruz: 0.95)
        mor.isDoubleSided = true

        // Karakter
        pet = grup(kok); govde = grup(pet, 0, 0.9, 0)
        kutu(3.7, 2.65, 1.55, ten, govde, 0, 1.32, 0, r: 0.12)
        for s in [-1.0, 1.0] { let g = grup(govde, s * 1.78, 1.45, 0); kutu(0.6, 0.95, 0.72, ten, g, s * 0.28, 0, 0); kollar.append(g) }
        for (i, x) in [-1.5, -0.75, 0.75, 1.5].enumerated() { for (j, z) in [0.5, -0.5].enumerated() {
            let g = grup(pet, x, 0.98, z); kutu(0.48, 1, 0.42, ten, g, 0, -0.48, 0, r: 0.05); bacaklar.append((g, Double((i + j) % 2) * .pi))
        } }
        let yuz = grup(govde, 0, 1.5, 0.79)
        for g in [Goz.acik, .nese, .mutlu, .uyku, .gozluk, .kus, .sersem] { gozler[g] = grup(yuz) }
        for s in [-1.0, 1.0] {
            kutu(0.34, 0.72, 0.14, murekkep, gozler[.acik]!, s * 1.05, 0, 0, r: 0.05)
            let n = grup(gozler[.nese]!, s * 1.1, 0, 0), m = grup(gozler[.mutlu]!, s * 1.05, -0.02, 0), x = grup(gozler[.sersem]!, s * 1.05, 0, 0)
            for u in [1.0, -1.0] {
                kutu(0.68, 0.2, 0.14, murekkep, n, 0, u * 0.14, 0, r: 0.03).eulerAngles.z = s * u * 0.45
                kutu(0.5, 0.19, 0.14, murekkep, m, u * 0.18, 0, 0, r: 0.03).eulerAngles.z = -u * 0.75
                kutu(0.75, 0.17, 0.14, murekkep, x, 0, 0, 0, r: 0.03).eulerAngles.z = u * 0.78
            }
            kutu(0.66, 0.14, 0.14, murekkep, gozler[.uyku]!, s * 1.05, -0.08, 0, r: 0.04)
            kutu(0.34, 0.42, 0.14, murekkep, gozler[.kus]!, s * 1.05, -0.12, 0, r: 0.04)
            kutu(0.85, 0.16, 0.16, murekkep, gozler[.kus]!, s * 1.02, 0.28, 0, r: 0.03).eulerAngles.z = s * 0.35
            kutu(1.2, 0.72, 0.16, cam, gozler[.gozluk]!, s * 0.85, 0.05, 0.06)
            kutu(0.08, 0.12, 1.2, cam, gozler[.gozluk]!, s * 1.88, 0.2, -0.5, r: 0.03)
        }
        kutu(0.6, 0.13, 0.14, cam, gozler[.gozluk]!, 0, 0.24, 0.06, r: 0.04)

        // Bere ve atkı
        kislik = grup(govde)
        kutu(3.95, 0.5, 1.82, mavi, kislik, 0, 0.3, 0, r: 0.2); atki = kutu(0.62, 1.1, 0.22, mavi, kislik, 0.95, -0.1, 0.95, r: 0.09)
        kutu(3.3, 0.46, 1.72, beyaz, kislik, 0, 2.72, 0, r: 0.2)
        top(1, mavi, kislik, 0, 2.8, 0).scale = V(1.48, 1, 0.74); top(0.36, beyaz, kislik, 0, 3.9, 0)
        // Uyku şapkası
        kapson = grup(govde); kutu(3.2, 0.44, 1.7, beyaz, kapson, 0, 2.72, 0, r: 0.2)
        ekle(tup([D3(0, 2.75, 0), D3(0.12, 3.7, 0), D3(0.7, 4.4, 0.05), D3(1.55, 4.4, 0.15), D3(2.2, 3.65, 0.25)], zOran: 0.62) { 1.4 * pow(1 - $0, 1.15) + 0.07 }, mor, kapson)
        top(0.33, beyaz, kapson, 2.22, 3.5, 0.25)

        // Şemsiyeler
        yagSemsiye = Semsiye(boy: 3.6, direk: 4.3, 0xFFB224, 0x2C6FBB, sap: true, ahsap: ahsap)
        yagSemsiye.dugum.position = V(1.98, 1.3, 1); govde.addChildNode(yagSemsiye.dugum)
        plajSemsiye = Semsiye(boy: 3.7, direk: 6.9, 0xE8463C, 0xFFF7EC, sap: false, ahsap: ahsap)
        kok.addChildNode(plajSemsiye.dugum)

        // Şezlong ve içecek
        sezlong = grup(kok, -0.3, 0, 0)
        let ot = grup(sezlong, 0, 0.95, 0.9), sirt = grup(sezlong, 0, 0.95, -0.62); sirt.eulerAngles.x = -0.72
        kutu(3.9, 0.2, 3.1, ahsap, ot, 0, 0, 0, r: 0.08); kutu(3.9, 3.3, 0.2, ahsap, sirt, 0, 1.6, 0, r: 0.08)
        for i in -3...3 { let m = i % 2 != 0 ? kirmizi : kumas; kutu(0.54, 0.1, 3.12, m, ot, Double(i) * 0.55, 0.12, 0, r: 0.04); kutu(0.54, 3.3, 0.1, m, sirt, Double(i) * 0.55, 1.6, 0.12, r: 0.04) }
        for (x, z) in [(-1.7, 2.2), (1.7, 2.2), (-1.7, -0.6), (1.7, -0.6)] { kutu(0.22, 0.95, 0.22, ahsap, sezlong, x, 0.47, z, r: 0.05) }
        icecek = grup(kok, -3.3, 0, 1.5); silindir(0.42, 0.32, 1, malzeme(0xFFB12E, puruz: 0.15, cila: 1), icecek, 0, 0.5, 0)
        silindir(0.05, 0.05, 1.3, kirmizi, icecek, 0.12, 1, 0).eulerAngles.z = -0.25
        sezlong.eulerAngles.y = 0.42; icecek.eulerAngles.y = 0.42

        // Battaniye, dizüstü bilgisayar
        battaniye = grup(kok); kutu(4.5, 1.5, 2.5, ortu, battaniye, 0, 0.72, 0.35, r: 0.5); kutu(4.56, 0.4, 2.56, kumas, battaniye, 0, 1.42, 0.35, r: 0.18)
        laptop = grup(kok, 0, 0, 2.3); let gri = malzeme(0x4B535E, puruz: 0.4)
        kutu(2.5, 0.14, 1.5, gri, laptop, 0, 0.1, 0.1, r: 0.05); let kapak = grup(laptop, 0, 0.15, 0.85); kapak.eulerAngles.x = 0.32
        kutu(2.5, 1.55, 0.12, gri, kapak, 0, 0.78, 0, r: 0.06); top(0.17, malzeme(0xE07F50, isik: 0xE07F50, isikGucu: 0.5), kapak, 0, 0.8, 0.05)

        // Gökyüzü
        gunes = grup(kok); let sari = malzeme(0xFFB21E, puruz: 0.45, isik: 0xFF9500, isikGucu: 0.45)
        gunes.addChildNode({ let g = isilti(0xFFD76A, 8.5); g.position.z = -1.5; return g }())
        top(1.05, sari, gunes, 0, 0, 0, dilim: 48).castsShadow = false; isinlar = grup(gunes)
        for i in 0..<12 { let a = Double(i) / 12 * 2 * .pi, l = i % 2 == 1 ? 0.55 : 0.32
            let n = ekle(SCNCapsule(capRadius: 0.14, height: l + 0.28), sari, isinlar, cos(a) * (1.5 + l / 2), sin(a) * (1.5 + l / 2), 0, golge: false); n.eulerAngles.z = a - .pi / 2 }
        func bulut(_ h: UInt32) -> SCNNode { let n = SCNNode(geometry: bulutGeometrisi(malzeme(h, puruz: 1))); n.castsShadow = false; return n }
        yagBulut = grup(kok); yagBulut.addChildNode(bulut(0x8D9DB3)); yagBulut.childNodes[0].geometry!.firstMaterial!.emission.contents = renk(0xFFF6D0); karBulut = grup(kok); karBulut.addChildNode(bulut(0xEEF3FB)); akBulut = grup(kok); akBulut.addChildNode(bulut(0xFFFFFF))
        ay = grup(kok); let aySari = malzeme(0xFFE39A, puruz: 0.6, isik: 0xFFC94F, isikGucu: 0.35)
        ay.addChildNode({ let g = isilti(0xCDD8FF, 6.5); g.position.z = -1; return g }())
        let yol = NSBezierPath(); yol.appendArc(withCenter: .zero, radius: 1.25, startAngle: 43, endAngle: 317, clockwise: false)
        yol.appendArc(withCenter: NSPoint(x: 0.62, y: 0), radius: 0.902, startAngle: 289.2, endAngle: 70.8, clockwise: true); yol.close()
        ekle(sekil(yol, kalin: 0.45, pah: 0.1, aySari), nil, ay, golge: false).eulerAngles.z = 0.35
        for (x, y) in [(-2.2, 0.7), (2.0, 1.0), (2.5, -0.6), (-1.9, -1.0)] { ayYildiz.append(ekle(sekil(yildizYolu(0.28), kalin: 0.14, pah: 0.03, aySari), nil, ay, x, y, 0, golge: false)) }
        simsek = ekle(sekil(simsekYolu(), kalin: 0.3, pah: 0.06, malzeme(0xFFE04A, isik: 0xFFD000, isikGucu: 0.9)), nil, kok, 0.9, 6.6, 1.3, golge: false)

        // Yağmur, kar, kardan adam
        let su = malzeme(0xA9D6FB, puruz: 0.08, cila: 1, isik: 0x5EA9E6, isikGucu: 0.3, saydam: 0.9)
        golcuk = ekle(SCNCylinder(radius: 1, height: 0.02), malzeme(0x7FA9CC, puruz: 0.05, cila: 1, saydam: 0.5), kok, golge: false)
        let dg = damlaGeometrisi(su), sg = SCNSphere(radius: 0.07); sg.segmentCount = 8; sg.materials = [su]
        let hg = SCNTorus(ringRadius: 1, pipeRadius: 0.05); hg.ringSegmentCount = 28; hg.pipeSegmentCount = 5; hg.materials = [su]
        let kg = SCNSphere(radius: 0.12); kg.segmentCount = 10; kg.materials = [beyaz]
        kardan = grup(kok, 3.9, 0, 0.2)
        kartop = [top(1.05, beyaz, kardan, 0, 0.9, 0), top(0.72, beyaz, kardan, 0, 2.35, 0), grup(kardan, 0, 2.45, 0.66)]
        for x in [-0.24, 0.24] { top(0.09, murekkep, kartop[2], x, 0.12, 0) }
        let havuc = ekle(SCNCone(topRadius: 0.01, bottomRadius: 0.12, height: 0.6), turuncu, kartop[2], 0, -0.05, 0.25); havuc.eulerAngles.x = .pi / 2
        for y in [-1.75, -1.3] { top(0.1, murekkep, kartop[2], 0, y, 0.38) }

        // Kalpler, uyku harfleri, sersemlik yıldızları
        let pembe = malzeme(0xFF4F6E, puruz: 0.35, cila: 0.8, isik: 0xFF2F55, isikGucu: 0.25)
        for _ in 0..<8 { let n = ekle(sekil(kalpYolu(0.5), kalin: 0.3, pah: 0.1, pembe), nil, kok, golge: false); n.isHidden = true; kalpler.append(Kalp(n: n)) }
        for _ in 0..<3 { let g = grup(kok); kutu(0.6, 0.15, 0.15, beyaz, g, 0, 0.3, 0, r: 0.04); kutu(0.6, 0.15, 0.15, beyaz, g, 0, -0.3, 0, r: 0.04); kutu(0.78, 0.15, 0.15, beyaz, g, 0, 0, 0, r: 0.04).eulerAngles.z = 0.8
            g.enumerateChildNodes { n, _ in n.castsShadow = false }; zz.append(g) }
        for _ in 0..<4 { sersemYildiz.append(ekle(sekil(yildizYolu(0.36), kalin: 0.16, pah: 0.04, malzeme(0xFFD23F, isik: 0xFFB000, isikGucu: 0.4)), nil, pet, golge: false)) }

        for _ in 0..<46 { var a = Damla(n: ekle(dg, nil, kok, golge: false)); (a.x, a.z) = Sahne.daire(3.1); a.y = rastgele(0, 8); a.v = rastgele(11, 15); a.n.isHidden = true; damlalar.append(a) }
        for _ in 0..<64 { let n = ekle(sg, nil, kok, golge: false); n.isHidden = true; sicramalar.append(Sicrama(n: n)) }
        for _ in 0..<10 { let n = ekle(hg, nil, kok, golge: false); n.isHidden = true; halkalar.append(Sicrama(n: n)) }
        for _ in 0..<48 { var a = Damla(n: ekle(kg, nil, kok, golge: false)); (a.x, a.z) = Sahne.daire(3.5); a.y = rastgele(0, 8); a.v = rastgele(0, 6); a.n.isHidden = true; taneler.append(a) }

        // Işık, zemin gölgesi, kamera
        let anaIsik = SCNLight(); anaIsik.type = .directional; anaIsik.color = renk(0xFFF1DD); anaIsik.intensity = 1050; anaIsik.castsShadow = true
        anaIsik.shadowMode = .forward; anaIsik.shadowMapSize = CGSize(width: 512, height: 512); anaIsik.shadowSampleCount = 8; anaIsik.shadowRadius = 3; anaIsik.shadowColor = NSColor(white: 0, alpha: 0.32); anaIsik.shadowBias = 2
        let an = grup(kok, -4, 18, 9); an.light = anaIsik; an.look(at: V(0, 0, 0))
        let arka = SCNLight(); arka.type = .directional; arka.color = renk(0x9CC4FF); arka.intensity = 420; let bn = grup(kok, 8, 7, -9); bn.light = arka; bn.look(at: V(0, 1, 0))
        scn.lightingEnvironment.contents = resim(256, 128) { c in
            let g = CGGradient(colorsSpace: CGColorSpace(name: CGColorSpace.sRGB)!, colors: [renk(0x8A7F78).cgColor, renk(0xC9C4C2).cgColor, renk(0xF4F6FA).cgColor] as CFArray, locations: [0, 0.5, 1])!
            c.drawLinearGradient(g, start: .zero, end: CGPoint(x: 0, y: 128), options: [])
            c.setFillColor(.white); c.fill(CGRect(x: 40, y: 82, width: 46, height: 26)); c.fill(CGRect(x: 160, y: 88, width: 60, height: 20))
        }
        scn.lightingEnvironment.intensity = 1.05
        let zm = SCNMaterial(); zm.lightingModel = .shadowOnly; let z = ekle(SCNPlane(width: 44, height: 30), zm, kok, golge: false); z.eulerAngles.x = -.pi / 2; z.renderingOrder = -5

        let mercek = SCNCamera(); mercek.projectionDirection = .vertical; mercek.fieldOfView = 16; mercek.zNear = 5; mercek.zFar = 300; kamera.camera = mercek; kok.addChildNode(kamera)
        let el = 0.2, uz = Sahne.boy / Sahne.olcek / (2 * tan(8 * Double.pi / 180)), yuk = (Sahne.boy / 2 - Sahne.zemin) / Sahne.olcek / cos(el)
        kamera.position = V(0, yuk + sin(el) * uz, cos(el) * uz); kamera.look(at: V(0, yuk, 0))
    }

    static func daire(_ r: Double) -> (Double, Double) { let a = rastgele(0, 2 * .pi), q = rastgele(0, 1).squareRoot() * r; return (cos(a) * q, sin(a) * q * 0.62) }

    private func yayla(_ ad: String, _ hedef: Double, _ dt: Double, sert: Double = 130, sonum: Double = 13) -> Double {
        var y = yay[ad] ?? Yay(); y.hedef = hedef; y.ilerle(dt, sert: sert, sonum: sonum); yay[ad] = y; return y.x
    }
    private func goster(_ n: SCNNode, _ s: Double) { n.isHidden = s < 0.02; if s >= 0.02 { n.scale = V(s, s, s) } }

    func kalpSac() {
        guard let i = kalpler.firstIndex(where: { $0.l <= 0 }) else { return }
        kalpler[i].l = 1; kalpler[i].x = rastgele(-1.5, 1.5); kalpler[i].f = rastgele(0, 6)
    }
    private func sicrat(_ p: D3, _ n: Int, _ g: Double) {
        for _ in 0..<n { let a = rastgele(0, 2 * .pi), h = rastgele(0.5, 1.5) * g
            sicramalar[si].p = p; sicramalar[si].v = D3(cos(a) * h, rastgele(1.6, 3.4) * g, sin(a) * h); sicramalar[si].l = 0.55; si = (si + 1) % sicramalar.count }
    }

    func guncelle(_ hedef: Durus, _ e: Esya, _ dt: Double) {
        SCNTransaction.begin(); SCNTransaction.disableActions = true; defer { SCNTransaction.commit() }
        t += dt
        // Duruşu yumuşat
        let k = ilk ? 1 : 1 - exp(-dt * 13), hz = ilk ? 1 : 1 - exp(-dt * 32); ilk = false
        func y(_ a: inout Double, _ b: Double, _ k: Double) { a += (b - a) * k }
        y(&d.y, hedef.y, hz); y(&d.yaw, hedef.yaw, k); y(&d.egim, hedef.egim, k); y(&d.yat, hedef.yat, k); y(&d.ez, hedef.ez, hz)
        y(&d.kolL, hedef.kolL, hz); y(&d.kolR, hedef.kolR, hz); y(&d.otur, hedef.otur, k); y(&d.tekme, hedef.tekme, k); y(&d.adim, hedef.adim, k)
        y(&d.kapak, hedef.kapak, hz); y(&d.bakX, hedef.bakX, k); y(&d.bakY, hedef.bakY, k); y(&d.gozBoy, hedef.gozBoy, hz); d.faz = hedef.faz; d.goz = hedef.goz
        pet.position = V(0, d.y + abs(sin(d.faz)) * 0.16 * d.adim, 0); pet.eulerAngles = V(0, d.yaw, 0); pet.scale = V(1 - d.ez * 0.5, 1 + d.ez, 1 - d.ez * 0.5)
        govde.eulerAngles = V(d.egim, 0, d.yat); kollar[0].eulerAngles.z = -d.kolL; kollar[1].eulerAngles.z = d.kolR
        for (i, (g, ph)) in bacaklar.enumerated() {
            var a = -1.5 * d.otur + d.tekme * (i % 4 < 2 ? 1 : -1) + sin(d.faz + ph) * d.adim
            if hedef.ayakVur, i == 6 { a -= abs(sin(t * 8)) * 0.3 }
            g.eulerAngles.x = a
        }
        for (g, n) in gozler { n.isHidden = g != d.goz }
        for g in [Goz.acik, .kus] { gozler[g]!.scale = V(1, max(0.1, d.gozBoy * (1 - d.kapak)), 1); gozler[g]!.position = V(d.bakX * 0.3, d.bakY * 0.22, 0) }

        // Eşyalar
        let gok = e.gizliGok ? nil : e.gok, islak = gok == .yagmur || gok == .firtina
        goster(kislik, yayla("kislik", e.kislik ? 1 : 0, dt)); atki.eulerAngles.z = sin(t * 3) * 0.1
        goster(kapson, yayla("kapson", e.kapson ? 1 : 0, dt)); goster(battaniye, yayla("batt", e.battaniye ? 1 : 0, dt)); goster(laptop, yayla("lap", e.bilgisayar ? 1 : 0, dt))
        if e.battaniye { let b = sin(t * 1.7); battaniye.scale = V(battaniye.scale.x * (1 + b * 0.012), battaniye.scale.y * (1 + b * 0.04), battaniye.scale.z) }
        let ys = yayla("ysem", e.semsiye ? 1 : 0, dt, sert: 90, sonum: 11); yagSemsiye.dugum.isHidden = ys < 0.03
        if ys >= 0.03 { yagSemsiye.ac(kis(ys, 0, 1.12)); let s = kis(ys * 4); yagSemsiye.dugum.scale = V(s, s, s); yagSemsiye.dugum.eulerAngles.z = 0.29 + sin(t * 2.1) * 0.02 }
        let plaj = e.sezlong || e.siperlik, pd = yayla("pdik", plaj ? 1 : 0, dt), pa = yayla("pac", plaj && pd > 0.8 ? 1 : 0, dt, sert: 90, sonum: 11)
        goster(plajSemsiye.dugum, pd); if pd > 0.02 { plajSemsiye.ac(kis(pa, 0, 1.12)); plajSemsiye.dugum.position = V(e.siperlik ? 2.7 : 3.7, 0, e.siperlik ? -1.1 : -1.6); plajSemsiye.dugum.eulerAngles = V(0.1, 0, (e.siperlik ? 0.2 : 0.26) + sin(t * 1.1) * 0.012) }
        goster(sezlong, yayla("sez", e.sezlong ? 1 : 0, dt)); goster(icecek, yayla("ice", e.sezlong ? 1 : 0, dt, sert: 70, sonum: 10))
        for (i, n) in sersemYildiz.enumerated() { let s = yayla("ser", e.sersem ? 1 : 0, dt / 4), a = t * 4 + Double(i) * .pi / 2; n.position = V(cos(a) * 1.7, 4.5 + sin(a) * 0.3, sin(a) * 0.9); goster(n, s) }

        // Gökyüzü: her zaman hemen tepesinde
        let yuk = yayla("yuk", e.sezlong || e.siperlik ? 9.7 : (e.semsiye ? 8.9 : (e.kislik || e.kapson ? 7.9 : 7.1)), dt, sert: 40, sonum: 12)
        let sal = sin(t * 1.3) * 0.13 + (e.sezlong ? 0 : d.y * 0.85)
        goster(gunes, yayla("gunes", gok == .gunes ? 0.95 : 0, dt)); gunes.position = V(e.sezlong ? -0.9 : 0, yuk + sal, -0.6); isinlar.eulerAngles.z = t * 0.35
        goster(yagBulut, yayla("yb", islak ? 1.12 : 0, dt)); yagBulut.position = V(0, yuk + sal, 0)
        goster(karBulut, yayla("kb", gok == .kar ? 1 : 0, dt)); karBulut.position = V(0, yuk + sal, 0)
        goster(akBulut, yayla("ak", gok == .bulut ? 0.8 : 0, dt)); akBulut.position = V(sin(t * 0.4) * 0.5, yuk - 0.6 + sal, 0)
        goster(ay, yayla("ay", gok == .gece ? 0.92 : 0, dt)); ay.position = V(0, yuk + 0.2 + sal, 0)
        if gok == .gece { for (i, n) in ayYildiz.enumerated() { let s = 0.75 + 0.45 * sin(t * 2.3 + Double(i) * 1.7); n.scale = V(s, s, s) } }
        simsekCakti = false
        if gok == .firtina { simsekSay -= dt; if simsekSay < 0 { simsekSay = rastgele(7, 16); simsekCakti = true } }
        if simsekCakti { simsekPar = 1.25 }
        simsekPar = max(0, simsekPar - dt * 1.6)
        simsek.isHidden = simsekPar < 0.45 || gok != .firtina; simsek.position = V(1.0, yuk - 2.0, 1.3)
        let par = gok == .firtina ? kis(simsekPar) * 0.55 : 0; if par != sonPar { sonPar = par; yagBulut.childNodes[0].geometry!.firstMaterial!.emission.intensity = par }

        // Yağmur yalnızca üstüne yağar; şemsiye açıksa damlalar seker
        let gl = yayla("gol", islak ? 1 : 0, dt, sert: 8, sonum: 6); golcuk.isHidden = gl < 0.03; golcuk.scale = V(3.5 * max(0.01, gl), 1, 1.7 * max(0.01, gl)); golcuk.position.y = 0.02
        let sem: (SCNVector3, Double, Double)? = pa > 0.3 ? (plajSemsiye.dugum.convertPosition(V(0, plajSemsiye.direk, 0), to: nil), 3.1 * kis(pa), 0.2) : (ys > 0.3 ? (yagSemsiye.dugum.convertPosition(V(0, yagSemsiye.direk, 0), to: nil), 3 * kis(ys), 0.28) : nil)
        for i in damlalar.indices {
            if !islak && damlalar[i].n.isHidden { continue }
            damlalar[i].y -= damlalar[i].v * dt; let a = damlalar[i]
            var carp = abs(a.x) < 1.9 && abs(a.z) < 0.8 ? 3.6 + d.y : 0.03, tur = carp > 1 ? 1 : 0
            if let (p, r, eg) = sem { let dx = a.x - Double(p.x), dz = a.z - Double(p.z), q = (dx * dx + dz * dz).squareRoot(); if q < r { carp = Double(p.y) - 0.05 - 1.4 * (q / 3) * (q / 3) + dx * eg; tur = 1 } }
            if a.y < carp {
                if a.y > carp - 2 { sicrat(D3(a.x, carp + 0.05, a.z), 2, tur == 1 ? 0.8 : 0.6); if tur == 0 { halkalar[hi].p = D3(a.x, 0.04, a.z); halkalar[hi].l = 0.7; hi = (hi + 1) % halkalar.count } }
                (damlalar[i].x, damlalar[i].z) = Sahne.daire(3.1); damlalar[i].y = yuk - 0.7 + rastgele(-0.2, 0.3); damlalar[i].n.isHidden = !islak
            }
            damlalar[i].n.position = V(damlalar[i].x, damlalar[i].y, damlalar[i].z)
        }
        for i in sicramalar.indices where sicramalar[i].l > 0 {
            sicramalar[i].l -= dt; sicramalar[i].v.y -= 11 * dt; sicramalar[i].p += sicramalar[i].v * dt
            let a = sicramalar[i], q = max(0, a.l * 2); a.n.isHidden = q < 0.05; a.n.position = V(a.p); a.n.scale = V(q, q, q)
        }
        for i in halkalar.indices where halkalar[i].l > 0 {
            halkalar[i].l -= dt; let a = halkalar[i], q = 0.1 + (1 - kis(a.l / 0.7)) * 0.55; a.n.isHidden = a.l <= 0; a.n.position = V(a.p); a.n.scale = V(q, 0.3, q)
        }
        for i in taneler.indices {
            if gok != .kar && taneler[i].n.isHidden { continue }
            taneler[i].y -= dt * 1.5; if taneler[i].y < 0 { (taneler[i].x, taneler[i].z) = Sahne.daire(3.5); taneler[i].y = yuk - 0.7; taneler[i].n.isHidden = gok != .kar }
            let a = taneler[i], q = kis(a.y * 2) * (0.7 + a.v * 0.09); a.n.position = V(a.x + sin(t + a.v) * 0.3, a.y, a.z); a.n.scale = V(q, q, q)
        }
        // Kardan adam sırayla büyür
        kardanSure = e.kardanAdam ? kardanSure + dt : 0
        goster(kartop[0], yayla("k1", kardanSure > 1 ? 1 : 0, dt, sert: 30, sonum: 9)); goster(kartop[1], yayla("k2", kardanSure > 3.2 ? 1 : 0, dt, sert: 40, sonum: 9)); goster(kartop[2], yayla("k3", kardanSure > 5 ? 1 : 0, dt))

        for (i, n) in zz.enumerated() { let q = (t * 0.28 + Double(i) / 3).truncatingRemainder(dividingBy: 1), s = d.goz == .uyku && e.kapson ? sin(q * .pi) * (0.6 + q * 0.7) : 0
            n.position = V(2.5 + q * 1.7 + sin(q * 7) * 0.2, 3.8 + q * 3, 0.4); n.eulerAngles.z = sin(q * 6) * 0.25; goster(n, s) }
        if e.kalp { kalpSay -= dt; if kalpSay < 0 { kalpSay = 0.32; kalpSac() } }
        for i in kalpler.indices { if kalpler[i].l > 0 { kalpler[i].l -= dt / 1.5; let a = kalpler[i], q = 1 - a.l; a.n.position = V(a.x + sin(q * 6 + a.f) * 0.35, 3.9 + q * 3.2, 1.3); a.n.eulerAngles.y = sin(q * 5 + a.f) * 0.5
            goster(a.n, sin(kis(q) * .pi) * 1.25) } else { kalpler[i].n.isHidden = true } }
    }
}
