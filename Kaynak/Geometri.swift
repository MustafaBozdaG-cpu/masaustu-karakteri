import AppKit
import SceneKit

typealias D3 = SIMD3<Double>

func V(_ x: Double, _ y: Double, _ z: Double) -> SCNVector3 { SCNVector3(x, y, z) }
func V(_ d: D3) -> SCNVector3 { SCNVector3(d.x, d.y, d.z) }
func birim(_ d: D3) -> D3 { let l = (d * d).sum().squareRoot(); return l > 1e-9 ? d / l : D3(0, 1, 0) }
func capraz(_ a: D3, _ b: D3) -> D3 { D3(a.y * b.z - a.z * b.y, a.z * b.x - a.x * b.z, a.x * b.y - a.y * b.x) }
func kis(_ x: Double, _ a: Double = 0, _ b: Double = 1) -> Double { min(b, max(a, x)) }
func yumusak(_ x: Double) -> Double { let t = kis(x); return t * t * (3 - 2 * t) }
func rastgele(_ a: Double, _ b: Double) -> Double { a >= b ? a : Double.random(in: a...b) }

func renk(_ h: UInt32, _ a: Double = 1) -> NSColor {
    NSColor(srgbRed: CGFloat((h >> 16) & 255) / 255, green: CGFloat((h >> 8) & 255) / 255, blue: CGFloat(h & 255) / 255, alpha: a)
}

func malzeme(_ h: UInt32, puruz: Double = 0.6, cila: Double = 0, isik: UInt32? = nil, isikGucu: Double = 0, saydam: Double = 1) -> SCNMaterial {
    let m = SCNMaterial()
    m.lightingModel = .physicallyBased
    m.diffuse.contents = renk(h)
    m.roughness.contents = puruz
    m.metalness.contents = 0.0
    if cila > 0 { m.clearCoat.contents = cila; m.clearCoatRoughness.contents = 0.35 }
    if let isik { m.emission.contents = renk(isik); m.emission.intensity = isikGucu }
    if saydam < 1 { m.transparency = saydam; m.blendMode = .alpha }
    return m
}

@discardableResult
func ekle(_ g: SCNGeometry, _ m: SCNMaterial?, _ p: SCNNode, _ x: Double = 0, _ y: Double = 0, _ z: Double = 0, golge: Bool = true) -> SCNNode {
    if let m { g.materials = [m] }
    let n = SCNNode(geometry: g)
    n.position = V(x, y, z)
    n.castsShadow = golge
    p.addChildNode(n)
    return n
}

func grup(_ p: SCNNode, _ x: Double = 0, _ y: Double = 0, _ z: Double = 0) -> SCNNode {
    let n = SCNNode(); n.position = V(x, y, z); p.addChildNode(n); return n
}

@discardableResult
func kutu(_ w: Double, _ h: Double, _ d: Double, _ m: SCNMaterial, _ p: SCNNode, _ x: Double, _ y: Double, _ z: Double, r: Double = 0.07) -> SCNNode {
    let b = SCNBox(width: w, height: h, length: d, chamferRadius: min(r, w / 2.01, h / 2.01, d / 2.01))
    b.chamferSegmentCount = 5
    return ekle(b, m, p, x, y, z)
}

@discardableResult
func top(_ r: Double, _ m: SCNMaterial, _ p: SCNNode, _ x: Double, _ y: Double, _ z: Double, dilim: Int = 32) -> SCNNode {
    let s = SCNSphere(radius: r); s.segmentCount = dilim
    return ekle(s, m, p, x, y, z)
}

@discardableResult
func silindir(_ ust: Double, _ alt: Double, _ h: Double, _ m: SCNMaterial, _ p: SCNNode, _ x: Double, _ y: Double, _ z: Double) -> SCNNode {
    ekle(SCNCone(topRadius: ust, bottomRadius: alt, height: h), m, p, x, y, z)
}

func orgu(_ pos: [D3], _ nrm: [D3], _ parcalar: [[Int32]]) -> SCNGeometry {
    SCNGeometry(sources: [SCNGeometrySource(vertices: pos.map { V($0) }), SCNGeometrySource(normals: nrm.map { V($0) })],
                elements: parcalar.map { SCNGeometryElement(indices: $0, primitiveType: .triangles) })
}

/// Bir eğri boyunca kalınlığı değişebilen tüp (şemsiye kolu, uyku şapkası).
func tup(_ k: [D3], n: Int = 28, dilim: Int = 18, zOran: Double = 1, yaricap: (Double) -> Double) -> SCNGeometry {
    func egri(_ t: Double) -> D3 {
        let s = kis(t) * Double(k.count - 1), i = min(Int(s), k.count - 2), u = s - Double(i)
        let p0 = k[max(0, i - 1)], p1 = k[i], p2 = k[i + 1], p3 = k[min(k.count - 1, i + 2)]
        let a = p1 * 2.0, b = (p2 - p0) * u
        let c = (p0 * 2.0 - p1 * 5.0 + p2 * 4.0 - p3) * (u * u)
        let d = (p1 * 3.0 - p0 - p2 * 3.0 + p3) * (u * u * u)
        return (a + b + c + d) * 0.5
    }
    var pos: [D3] = [], nrm: [D3] = [], ix: [Int32] = []
    var yan = D3(1, 0, 0)
    for i in 0...n {
        let t = Double(i) / Double(n), m = egri(t)
        let teg = birim(egri(min(1, t + 0.01)) - egri(max(0, t - 0.01)))
        yan = birim(yan - teg * (yan * teg).sum())
        let bi = capraz(teg, yan), r = yaricap(t)
        for j in 0...dilim {
            let a = Double(j) / Double(dilim) * 2 * .pi
            var o = yan * cos(a) + bi * sin(a)
            var q = m + o * r
            q.z = m.z + (q.z - m.z) * zOran
            o.z /= max(0.2, zOran)
            pos.append(q); nrm.append(birim(o))
            if i < n, j < dilim {
                let a = Int32(i * (dilim + 1) + j), b = a + Int32(dilim + 1)
                ix += [a, a + 1, b, a + 1, b + 1, b]
            }
        }
    }
    return orgu(pos, nrm, [ix])
}

func sekil(_ p: NSBezierPath, kalin: Double, pah: Double, _ m: SCNMaterial) -> SCNGeometry {
    p.flatness = 0.01
    let s = SCNShape(path: p, extrusionDepth: kalin)
    s.chamferRadius = pah
    s.materials = [m]
    return s
}

func kalpYolu(_ s: Double) -> NSBezierPath {
    let p = NSBezierPath()
    p.move(to: NSPoint(x: 0, y: -0.9 * s))
    p.curve(to: NSPoint(x: 0, y: 0.45 * s), controlPoint1: NSPoint(x: -1.7 * s, y: 0.25 * s), controlPoint2: NSPoint(x: -0.65 * s, y: 1.25 * s))
    p.curve(to: NSPoint(x: 0, y: -0.9 * s), controlPoint1: NSPoint(x: 0.65 * s, y: 1.25 * s), controlPoint2: NSPoint(x: 1.7 * s, y: 0.25 * s))
    p.close(); return p
}

func yildizYolu(_ r: Double) -> NSBezierPath {
    let p = NSBezierPath()
    for i in 0..<10 {
        let a = Double(i) / 10 * 2 * .pi + .pi / 2, q = i % 2 == 0 ? r : r * 0.48
        let n = NSPoint(x: cos(a) * q, y: sin(a) * q)
        if i == 0 { p.move(to: n) } else { p.line(to: n) }
    }
    p.close(); return p
}

func simsekYolu() -> NSBezierPath {
    let p = NSBezierPath()
    for (i, n) in [(0.15, 1.0), (-0.55, -0.15), (-0.05, -0.15), (-0.3, -1.1), (0.55, 0.2), (0.05, 0.2), (0.5, 1.0)].enumerated() {
        let q = NSPoint(x: n.0, y: n.1); if i == 0 { p.move(to: q) } else { p.line(to: q) }
    }
    p.close(); return p
}

/// Açılıp kapanan sekiz dilimli şemsiye.
final class Semsiye {
    let dugum = SCNNode()
    let direk: Double
    private let boy: Double, ort = SCNNode(), m1: SCNMaterial, m2: SCNMaterial
    private var son = -9.0
    init(boy: Double, direk: Double, _ c1: UInt32, _ c2: UInt32, sap: Bool, ahsap: SCNMaterial) {
        self.boy = boy; self.direk = direk
        m1 = malzeme(c1, puruz: 0.5, cila: 0.35); m2 = malzeme(c2, puruz: 0.5, cila: 0.35)
        m1.isDoubleSided = true; m2.isDoubleSided = true
        ort.position = V(0, direk, 0); dugum.addChildNode(ort)
        silindir(0.075, 0.075, direk + 0.35, ahsap, dugum, 0, direk / 2 + 0.1, 0)
        top(0.13, ahsap, dugum, 0, direk + 0.3, 0)
        if sap {
            let g = tup([D3(0, 0.05, 0), D3(0, -0.4, 0), D3(0.12, -0.68, 0), D3(0.38, -0.68, 0), D3(0.5, -0.42, 0)]) { _ in 0.11 }
            ekle(g, ahsap, dugum)
        }
        ac(1)
    }
    func ac(_ k: Double) {
        guard abs(k - son) > 0.004 else { return }
        son = k
        let G = 8, A = 8, U = 14
        var pos: [D3] = [], nrm: [D3] = [], e1: [Int32] = [], e2: [Int32] = []
        for q in 0..<G {
            var iz = [[D3]](repeating: [], count: A + 1)
            for i in 0...A {
                let e = abs(Double(i) / Double(A) * 2 - 1), orta = 1 - e * e
                let an = (Double(q) + Double(i) / Double(A)) / Double(G) * 2 * .pi
                var r = 0.0, y = 0.0
                for j in 0...U {
                    let v = Double(j) / Double(U), rr = r * (1 - 0.055 * orta * v * k)
                    iz[i].append(D3(cos(an) * rr, y + orta * v * v * 0.2 * k, sin(an) * rr))
                    let t = 0.07 + (1.5 - 0.85 * v - 0.07) * k
                    r += sin(t) * boy / Double(U); y -= cos(t) * boy / Double(U)
                }
            }
            let taban = Int32(pos.count)
            for i in 0...A { for j in 0...U {
                let du = iz[min(A, i + 1)][max(1, j)] - iz[max(0, i - 1)][max(1, j)]
                let dv = iz[i][min(U, j + 1)] - iz[i][max(0, j - 1)]
                var n = birim(capraz(du, dv)); if n.y < 0 { n = -n }
                pos.append(iz[i][j]); nrm.append(n)
                if i < A, j < U {
                    let a = taban + Int32(i * (U + 1) + j), b = a + Int32(U + 1)
                    let f: [Int32] = [a, b, a + 1, a + 1, b, b + 1]
                    if q % 2 == 0 { e1 += f } else { e2 += f }
                }
            } }
        }
        let g = orgu(pos, nrm, [e1, e2]); g.materials = [m1, m2]
        ort.geometry = g
    }
}

/// Yumuşak hatlı tek parça bulut: kürelerin pürüzsüz birleşimi.
func bulutGeometrisi(_ m: SCNMaterial) -> SCNGeometry {
    let B: [(D3, Double)] = [(D3(0, 0, 0), 1.15), (D3(-1.2, -0.2, 0.1), 0.88), (D3(1.25, -0.18, 0), 0.92), (D3(-0.6, 0.55, -0.1), 0.9), (D3(0.65, 0.6, -0.1), 0.98),
        (D3(-2.05, -0.42, 0), 0.56), (D3(2.1, -0.42, 0.05), 0.58), (D3(0, -0.3, 0.55), 0.85), (D3(-0.85, -0.35, 0.5), 0.66), (D3(0.9, -0.35, 0.5), 0.68)]
    func f(_ p: D3) -> Double {
        var e = 0.0
        for (c, r) in B { let d = p - c; e += exp(-9 * ((d * d).sum().squareRoot() - r)) }
        return -log(max(e, 1e-300)) / 9
    }
    let E = 96, Y = 56
    var pos: [D3] = [], nrm: [D3] = [], ix: [Int32] = []
    for j in 0...Y { for i in 0...E {
        let th = Double(j) / Double(Y) * .pi, ph = Double(i) / Double(E) * 2 * .pi
        let d = D3(sin(th) * cos(ph), cos(th), sin(th) * sin(ph))
        var t = 3.4
        for _ in 0..<50 { let s = f(d * t); t -= s * 0.7; if abs(s) < 0.002 { break } }
        let p = d * t, h = 0.01
        pos.append(p)
        nrm.append(birim(D3(f(p + D3(h, 0, 0)) - f(p - D3(h, 0, 0)), f(p + D3(0, h, 0)) - f(p - D3(0, h, 0)), f(p + D3(0, 0, h)) - f(p - D3(0, 0, h)))))
        if i < E, j < Y { let a = Int32(j * (E + 1) + i), b = a + Int32(E + 1); ix += [a, a + 1, b, a + 1, b + 1, b] }
    } }
    let g = orgu(pos, nrm, [ix]); m.isDoubleSided = true; g.materials = [m]; return g
}

/// Ucu sivri, altı yuvarlak yağmur damlası.
func damlaGeometrisi(_ m: SCNMaterial) -> SCNGeometry {
    let E = 10, Y = 10, r = 0.085
    var pos: [D3] = [], nrm: [D3] = [], ix: [Int32] = []
    for j in 0...Y { for i in 0...E {
        let th = Double(j) / Double(Y) * .pi, ph = Double(i) / Double(E) * 2 * .pi
        let c = cos(th), k = c > 0 ? 1 - c * 0.85 : 1
        pos.append(D3(sin(th) * cos(ph) * r * k, c * r * (c > 0 ? 4.2 : 1), sin(th) * sin(ph) * r * k))
        nrm.append(birim(D3(sin(th) * cos(ph), c * 0.4, sin(th) * sin(ph))))
        if i < E, j < Y { let a = Int32(j * (E + 1) + i), b = a + Int32(E + 1); ix += [a, a + 1, b, a + 1, b + 1, b] }
    } }
    let g = orgu(pos, nrm, [ix]); g.materials = [m]; return g
}

func resim(_ w: Int, _ h: Int, _ ciz: (CGContext) -> Void) -> CGImage {
    let c = CGContext(data: nil, width: w, height: h, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    ciz(c); return c.makeImage()!
}

func isilti(_ h: UInt32, _ boy: Double) -> SCNNode {
    let img = resim(256, 256) { c in
        let g = CGGradient(colorsSpace: CGColorSpace(name: CGColorSpace.sRGB)!, colors: (0...16).map { let r = Double($0) / 16; return renk(h, 0.5 * exp(-pow(r * 2.6, 2)) * pow(1 - r, 1.5)).cgColor } as CFArray, locations: (0...16).map { CGFloat($0) / 16 })!
        c.drawRadialGradient(g, startCenter: CGPoint(x: 128, y: 128), startRadius: 0, endCenter: CGPoint(x: 128, y: 128), endRadius: 128, options: [])
    }
    let m = SCNMaterial(); m.lightingModel = .constant; m.diffuse.contents = img; m.blendMode = .alpha; m.writesToDepthBuffer = false
    let n = SCNNode(geometry: SCNPlane(width: boy, height: boy)); n.geometry!.materials = [m]; n.castsShadow = false; n.renderingOrder = -10
    return n
}

/// Zıplayarak yerine oturan değerler için yay.
struct Yay {
    var x = 0.0, hiz = 0.0, hedef = 0.0
    mutating func ilerle(_ dt: Double, sert: Double = 130, sonum: Double = 13) {
        let n = max(1, Int((dt / 0.008).rounded(.up))), h = dt / Double(n)
        for _ in 0..<n { hiz += ((hedef - x) * sert - hiz * sonum) * h; x += hiz * h }
        if abs(hedef - x) < 0.0005, abs(hiz) < 0.001 { x = hedef; hiz = 0 }
    }
}
