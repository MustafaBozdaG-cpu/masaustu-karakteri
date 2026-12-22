import Foundation

/// İkinci Beyin'den kısa bilgiler çeker. Yalnızca okur, hiçbir şey yazmaz, internete ya da Claude'a gitmez.
/// Core.md ve Journal.md bilerek okunmaz; para, telefon, e-posta geçen satırlar söylenmez.
final class Beyin {
    private let kok = FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent("Ikinci Beyin")
    private var sonlar: [String] = []

    var var_: Bool { FileManager.default.fileExists(atPath: kok.path) }

    func cumle(_ simdi: Date = Date()) -> String? {
        let hepsi = adaylar(simdi).filter { uygun($0) }
        guard !hepsi.isEmpty else { return nil }
        let yeni = hepsi.filter { !sonlar.contains($0) }
        let s = (yeni.isEmpty ? hepsi : yeni).randomElement()!
        sonlar.append(s); if sonlar.count > 12 { sonlar.removeFirst() }
        return s
    }

    func adaylar(_ simdi: Date) -> [String] {
        // Her türden en çok birkaç aday: uzun listeler gerisini bastırmasın.
        gorevler(simdi) + konular() + sonOturum() + kultur(simdi)
    }

    private func oku(_ yol: String) -> String? { try? String(contentsOf: kok.appendingPathComponent(yol), encoding: .utf8) }

    private func gorevler(_ simdi: Date) -> [String] {
        let k = kok.appendingPathComponent("tasks")
        let ds = (try? FileManager.default.contentsOfDirectory(at: k, includingPropertiesForKeys: nil)) ?? []
        return ds.filter { $0.pathExtension == "md" }.compactMap { u in
            guard let m = try? String(contentsOf: u, encoding: .utf8), let a = m.range(of: "{"), let b = m.range(of: "\n}"),
                  let j = try? JSONSerialization.jsonObject(with: Data(m[a.lowerBound..<b.upperBound].utf8)) as? [String: Any],
                  j["status"] as? String == "active", let ad = j["title"] as? String else { return nil }
            if let g = tarih(ad, simdi), g < simdi.addingTimeInterval(-86400) { return "Bunun günü geçmiş ama hâlâ açık duruyor: \(temiz(ad))" }
            return "Hâlâ açık görünen bir iş: \(temiz(ad))"
        }
    }

    private func konular() -> [String] {
        guard let m = oku("🔮 850-Companion/Threads.md") else { return [] }
        let etkin = bolum(m, "## Active Threads", bitis: "\n## ")
        return etkin.components(separatedBy: "\n### ").dropFirst().compactMap { p in
            let ad = p.components(separatedBy: "\n")[0]
            guard let r = p.range(of: "Sonraki adım:") else { return "Bu konu hâlâ açık: \(temiz(ad))" }
            let ilk = p[r.upperBound...].prefix { $0 != ";" && $0 != "\n" }
            return "\(temiz(ad)), sıradaki: \(temiz(String(ilk)))"
        }
    }

    private func sonOturum() -> [String] {
        guard let m = oku("🔮 850-Companion/Last-Session.md"), let r = m.range(of: "\n## ") else { return [] }
        let kart = String(m[r.upperBound...]).components(separatedBy: "\n## ")[0], bas = kart.components(separatedBy: "\n")[0].components(separatedBy: " · ")
        var s: [String] = []
        if bas.count > 1 { s.append("Beyin'de son konumuz: \(temiz(bas[1]))") }
        if let a = kart.range(of: "\nAçık:") {
            let ilk = temiz(String(kart[a.upperBound...].prefix { $0 != ";" && $0 != "\n" }))
            if !ilk.lowercased().hasPrefix("yok") { s.append("Aklında olsun: \(ilk)") }
        }
        return s
    }

    private func kultur(_ simdi: Date) -> [String] {
        let saat = Calendar.current.component(.hour, from: simdi), hs = Calendar.current.isDateInWeekend(simdi)
        var s: [String] = []
        if let m = oku("knowledge/kultur/kultur-kutuphanesi.md") {
            func liste(_ b: String) -> [String] { bolum(m, b, bitis: "\n## ").components(separatedBy: "\n").filter { $0.hasPrefix("- [ ] **") }.compactMap { $0.components(separatedBy: "**").dropFirst().first } }
            if let a = liste("## 🎧").randomElement() { s.append("Çalışırken bunu dinlesene: \(a)") }
            if saat >= 17 || hs, let a = liste("## 🎬").randomElement() { s.append("Belgesel listenden: \(a)") }
        }
        if saat >= 18 || hs, let m = oku("knowledge/kultur/film-zevki.md"), let r = m.range(of: "Kendi listesinden öncelik:") {
            let f = m[r.upperBound...].prefix { $0 != "\n" }.split(separator: ",").map { $0.trimmingCharacters(in: CharacterSet(charactersIn: " .")) }
            if let a = f.randomElement() { s.append("Film listende duruyor: \(a)") }
        }
        return s
    }

    private func bolum(_ m: String, _ b: String, bitis: String) -> String {
        guard let r = m.range(of: b) else { return "" }
        let k = m[r.upperBound...]; return String(k[..<(k.range(of: bitis)?.lowerBound ?? k.endIndex)])
    }
    private func temiz(_ s: String) -> String {
        var x = s.replacingOccurrences(of: #"\s*\(?\[\[[^\]]*\]\]\)?"#, with: "", options: .regularExpression)
        x = x.replacingOccurrences(of: #"[*_`]"#, with: "", options: .regularExpression).trimmingCharacters(in: .whitespacesAndNewlines)
        while let c = x.last, ".,;:".contains(c) { x.removeLast() }
        if x.count > 120 { x = String(x.prefix(118)); if let b = x.lastIndex(of: " ") { x = String(x[..<b]) }; x += "…" }
        return x
    }
    private func uygun(_ s: String) -> Bool {
        s.count > 12 && s.range(of: #"(₺|\bTL\b|@|https?:|\d[\d .()-]{8,}\d|\bIBAN\b|şifre|parola)"#, options: [.regularExpression, .caseInsensitive]) == nil
    }
    private func tarih(_ s: String, _ simdi: Date) -> Date? {
        let aylar = ["Ocak", "Şubat", "Mart", "Nisan", "Mayıs", "Haziran", "Temmuz", "Ağustos", "Eylül", "Ekim", "Kasım", "Aralık"]
        for (i, a) in aylar.enumerated() {
            if let r = s.range(of: #"\d{1,2} "# + a, options: .regularExpression), let g = Int(s[r].split(separator: " ")[0]) {
                return Calendar.current.date(from: DateComponents(year: Calendar.current.component(.year, from: simdi), month: i + 1, day: g))
            }
        }
        return nil
    }
}
