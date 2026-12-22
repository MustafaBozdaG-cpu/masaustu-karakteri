import CoreLocation
import Foundation

/// Hava durumu (Open-Meteo, hesapsız ve ücretsiz) ve konum. Servise yalnızca yaklaşık (~1 km) konum gider.
final class Hava: NSObject, CLLocationManagerDelegate {
    enum Kaynak: Equatable { case otomatik, elle }
    var degisti: (() -> Void)?
    private(set) var gok: Gok = .bulut, derece: Double?, aciklama = "Hava bekleniyor", hata = false
    private let ayar = UserDefaults.standard, yonetici = CLLocationManager()
    private var sayac: Timer?
    private var enlem = 40.21, boylam = 28.95   // konum gelene kadar Bursa

    var kaynak: Kaynak { ayar.string(forKey: "yer") != nil ? .elle : .otomatik }
    var yerAdi: String { if let y = ayar.string(forKey: "yer") { return y }; return konumVar ? "Bulunduğun yer" : "Bursa" }
    var izinYok: Bool { [.denied, .restricted].contains(yonetici.authorizationStatus) }
    private var konumVar = false

    func basla() {
        yonetici.delegate = self; yonetici.desiredAccuracy = kCLLocationAccuracyThreeKilometers
        if ayar.object(forKey: "enlem") != nil { enlem = ayar.double(forKey: "enlem"); boylam = ayar.double(forKey: "boylam"); konumVar = kaynak == .otomatik }
        yenile()
        sayac = Timer.scheduledTimer(withTimeInterval: 1200, repeats: true) { [weak self] _ in self?.yenile() }
    }
    func yenile() {
        if kaynak == .otomatik {
            switch yonetici.authorizationStatus { case .notDetermined: yonetici.requestWhenInUseAuthorization(); case .authorizedAlways, .authorized: yonetici.requestLocation(); default: break }
        }
        getir()
    }
    func otomatigeGec() { ayar.removeObject(forKey: "yer"); yenile() }

    func elleGir(_ ad: String, _ bitti: @escaping (String?) -> Void) {
        var c = URLComponents(string: "https://geocoding-api.open-meteo.com/v1/search")!
        c.queryItems = [.init(name: "name", value: ad), .init(name: "count", value: "1"), .init(name: "language", value: "tr")]
        URLSession.shared.dataTask(with: c.url!) { [weak self] d, _, _ in
            let j = d.flatMap { try? JSONSerialization.jsonObject(with: $0) as? [String: Any] }, r = (j?["results"] as? [[String: Any]])?.first
            DispatchQueue.main.async {
                guard let self, let r, let la = r["latitude"] as? Double, let lo = r["longitude"] as? Double, let n = r["name"] as? String else { bitti(nil); return }
                self.ayar.set(n, forKey: "yer"); self.kaydet(la, lo); self.getir(); bitti(n)
            }
        }.resume()
    }
    private func kaydet(_ la: Double, _ lo: Double) { enlem = la; boylam = lo; ayar.set(la, forKey: "enlem"); ayar.set(lo, forKey: "boylam") }

    func locationManagerDidChangeAuthorization(_ m: CLLocationManager) { if kaynak == .otomatik, m.authorizationStatus == .authorizedAlways || m.authorizationStatus == .authorized { m.requestLocation() } }
    func locationManager(_ m: CLLocationManager, didUpdateLocations l: [CLLocation]) {
        guard kaynak == .otomatik, let k = l.last?.coordinate else { return }
        let r = { (x: Double) in (x * 100).rounded() / 100 }; konumVar = true; kaydet(r(k.latitude), r(k.longitude)); getir()
    }
    func locationManager(_ m: CLLocationManager, didFailWithError e: Error) {}

    private func getir() {
        let u = URL(string: String(format: "https://api.open-meteo.com/v1/forecast?latitude=%.2f&longitude=%.2f&current=temperature_2m,weather_code,is_day,cloud_cover", locale: Locale(identifier: "en_US_POSIX"), enlem, boylam))!
        URLSession.shared.dataTask(with: u) { [weak self] d, _, _ in
            let j = d.flatMap { try? JSONSerialization.jsonObject(with: $0) as? [String: Any] }, c = j?["current"] as? [String: Any]
            DispatchQueue.main.async {
                guard let self else { return }
                guard let c, let kod = c["weather_code"] as? Int, let der = c["temperature_2m"] as? Double else { self.hata = true; self.degisti?(); DispatchQueue.main.asyncAfter(deadline: .now() + 120) { [weak self] in if self?.hata == true { self?.getir() } }; return }
                self.hata = false; self.derece = der
                (self.gok, self.aciklama) = Hava.cevir(kod, gunduz: (c["is_day"] as? Int ?? 1) == 1, bulut: c["cloud_cover"] as? Double ?? 0)
                self.degisti?()
            }
        }.resume()
    }

    static func cevir(_ k: Int, gunduz: Bool, bulut: Double) -> (Gok, String) {
        switch k {
        case 0, 1: (gunduz ? .gunes : .gece, gunduz ? "güneşli" : "açık gece")
        case 2: (gunduz ? (bulut < 55 ? .gunes : .bulut) : .gece, "parçalı bulutlu")
        case 3: (.bulut, "kapalı")
        case 45, 48: (.bulut, "sisli")
        case 51...67, 80...82: (.yagmur, "yağmurlu")
        case 71...77, 85, 86: (.kar, "karlı")
        case 95...99: (.firtina, "gök gürültülü")
        default: (.bulut, "bulutlu")
        }
    }
}
