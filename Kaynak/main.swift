import AppKit
import SceneKit
import ServiceManagement

final class KarakterPenceresi: NSPanel {
    /// Masaüstü simgelerinin hemen üstü: bütün uygulama pencerelerinin ve Dock'un altında kalır.
    static let seviye = NSWindow.Level(rawValue: Int(CGWindowLevelForKey(.desktopIconWindow)) + 1)
    init(_ v: NSView) {
        super.init(contentRect: NSRect(x: 0, y: 0, width: Sahne.en, height: Sahne.boy), styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: false)
        isOpaque = false; backgroundColor = .clear; hasShadow = false; level = KarakterPenceresi.seviye; hidesOnDeactivate = false; ignoresMouseEvents = true
        collectionBehavior = [.canJoinAllSpaces, .stationary, .ignoresCycle]; contentView = v; animationBehavior = .none
    }
    override func constrainFrameRect(_ f: NSRect, to s: NSScreen?) -> NSRect { f }
}

final class KarakterGorunumu: SCNView {
    var basildi: (() -> Void)?, suruklendi: (() -> Void)?, birakildi: ((Bool) -> Void)?
    private var ilk = NSPoint.zero, surukle = false
    override func acceptsFirstMouse(for e: NSEvent?) -> Bool { true }
    override func mouseDown(with e: NSEvent) { ilk = NSEvent.mouseLocation; surukle = false }
    override func mouseDragged(with e: NSEvent) {
        let p = NSEvent.mouseLocation
        if !surukle, hypot(p.x - ilk.x, p.y - ilk.y) > 5 { surukle = true; basildi?() }
        if surukle { suruklendi?() }
    }
    override func mouseUp(with e: NSEvent) { birakildi?(surukle); surukle = false }
}

final class Uygulama: NSObject, NSApplicationDelegate, NSMenuDelegate {
    private let sahne = Sahne(), karakter = Karakter(), hava = Hava(), beyin = Beyin(), balon = Baloncuk()
    private var pencere: KarakterPenceresi!, gorunum: KarakterGorunumu!, cubuk: NSStatusItem!, sayac: Timer?
    private var son = CACurrentMediaTime(), biriken = 0.0, tutuluyor = false, havaDene: Gok?, ekranUyku = false
    private let ayar = UserDefaults.standard
    private var beyinAcik: Bool { ayar.object(forKey: "beyin") == nil || ayar.bool(forKey: "beyin") }

    func applicationDidFinishLaunching(_ n: Notification) {
        gorunum = KarakterGorunumu(frame: NSRect(x: 0, y: 0, width: Sahne.en, height: Sahne.boy), options: nil)
        gorunum.scene = sahne.scn; gorunum.pointOfView = sahne.kamera; gorunum.backgroundColor = .clear; gorunum.antialiasingMode = .multisampling4X
        gorunum.rendersContinuously = false; gorunum.allowsCameraControl = false; gorunum.preferredFramesPerSecond = 30; gorunum.isJitteringEnabled = false
        pencere = KarakterPenceresi(gorunum)
        gorunum.basildi = { [weak self] in guard let s = self else { return }; s.tutuluyor = true; s.karakter.tut(NSEvent.mouseLocation) }
        gorunum.birakildi = { [weak self] sur in guard let s = self else { return }; s.tutuluyor = false; sur ? s.karakter.birak() : s.karakter.tikla() }

        if ayar.object(forKey: "mutluluk") != nil { karakter.mutluluk = ayar.double(forKey: "mutluluk") }
        karakter.konus = { [weak self] in guard let s = self, s.masaustunde, s.pencere.isVisible else { return }; s.balon.soyle($0) }
        karakter.beyindenSoyle = { [weak self] in guard let s = self, s.beyinAcik else { return nil }; return s.beyin.cumle() }
        mekaniOku()
        hava.degisti = { [weak self] in self?.havayiUygula() }; hava.basla()

        cubuk = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength); cubuk.button?.image = Uygulama.simge(); cubuk.button?.toolTip = "Masaüstü karakteri"
        let m = NSMenu(); m.delegate = self; m.autoenablesItems = false; cubuk.menu = m

        let nc = NotificationCenter.default, wc = NSWorkspace.shared.notificationCenter
        nc.addObserver(forName: NSApplication.didChangeScreenParametersNotification, object: nil, queue: .main) { [weak self] _ in self?.mekaniOku() }
        wc.addObserver(forName: NSWorkspace.didWakeNotification, object: nil, queue: .main) { [weak self] _ in DispatchQueue.main.asyncAfter(deadline: .now() + 5) { self?.hava.yenile() } }
        wc.addObserver(forName: NSWorkspace.screensDidSleepNotification, object: nil, queue: .main) { [weak self] _ in self?.ekranUyku = true }
        wc.addObserver(forName: NSWorkspace.screensDidWakeNotification, object: nil, queue: .main) { [weak self] _ in self?.ekranUyku = false }
        pencere.orderFrontRegardless()
        let z = Timer(timeInterval: 1.0 / 30, repeats: true) { [weak self] _ in self?.kare() }; z.tolerance = 0.004; RunLoop.main.add(z, forMode: .common); sayac = z
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) { [weak self] in guard let s = self, s.masaustunde else { return }; s.karakter.dene(.salla, 2.5); s.balon.soyle("Selam! Ben artık buradayım.") }
        Timer.scheduledTimer(withTimeInterval: 60, repeats: true) { [weak self] _ in guard let s = self else { return }; s.mekaniOku(); s.ayar.set(s.karakter.mutluluk, forKey: "mutluluk") }
    }

    private func havayiUygula() { karakter.derece = hava.derece; karakter.gok = havaDene ?? hava.gok }

    /// Dock'un yerini ekran boşluğundan, genişliğini simge sayısından bulur (ek izin gerektirmez).
    private func mekaniOku() {
        guard let e = NSScreen.screens.first else { return }
        let m = Uygulama.mekan(e); if m != sonMekan { sonMekan = m; karakter.mekan = m }
    }
    private var sonMekan: Mekan?, masaustunde = true, sonBakis = 0.0, gidis = 0.0

    private func masaustuneBak(_ s: Double) {
        let a = Uygulama.masaustuAcik(); guard a != masaustunde, !tutuluyor else { return }
        masaustunde = a
        if a { karakter.geriGeldin(s - gidis) } else { gidis = s; balon.kapat() }
        NSAnimationContext.runAnimationGroup { $0.duration = a ? 0.35 : 0.15; pencere.animator().alphaValue = a ? 1 : 0 }
    }
    /// Kullanıcı masaüstünde mi? Pencereler ekranın yarısından azını kaplıyorsa ya da masaüstüne tıklanmışsa evet.
    static func masaustuAcik() -> Bool {
        guard let e = NSScreen.screens.first else { return true }
        let l = CGWindowListCopyWindowInfo([.optionOnScreenOnly, .excludeDesktopElements], kCGNullWindowID) as? [[String: Any]] ?? []
        var k: [CGRect] = [], finderPenceresi = false; let finder = NSRunningApplication.runningApplications(withBundleIdentifier: "com.apple.finder").first?.processIdentifier
        for w in l where w[kCGWindowLayer as String] as? Int == 0 && (w[kCGWindowAlpha as String] as? Double ?? 1) > 0.05 {
            guard let b = w[kCGWindowBounds as String], let r = CGRect(dictionaryRepresentation: b as! CFDictionary), r.width > 60, r.height > 60 else { continue }
            k.append(r); if w[kCGWindowOwnerPID as String] as? pid_t == finder { finderPenceresi = true }
        }
        if !finderPenceresi, NSWorkspace.shared.frontmostApplication?.processIdentifier == finder { return true }
        var ortulu = 0; for i in 0..<24 { for j in 0..<15 { let p = CGPoint(x: (Double(i) + 0.5) / 24 * e.frame.width, y: (Double(j) + 0.5) / 15 * e.frame.height); if k.contains(where: { $0.contains(p) }) { ortulu += 1 } } }
        return ortulu < 180
    }
    static func mekan(_ e: NSScreen) -> Mekan {
        var m = Mekan(); m.minX = e.frame.minX; m.maxX = e.frame.maxX; m.taban = e.frame.minY; let y = e.visibleFrame.minY - e.frame.minY
        m.dockVar = y > 20; m.dockUst = e.frame.minY + y
        let d = UserDefaults(suiteName: "com.apple.dock"), kare = d?.object(forKey: "tilesize") as? Double ?? 64
        let sabit = (d?.array(forKey: "persistent-apps") as? [[String: Any]]) ?? [], klasor = (d?.array(forKey: "persistent-others"))?.count ?? 0
        let kimlik = Set(sabit.compactMap { ($0["tile-data"] as? [String: Any])?["bundle-identifier"] as? String })
        let acik = NSWorkspace.shared.runningApplications.filter { $0.activationPolicy == .regular && $0.bundleIdentifier != "com.apple.finder" && !kimlik.contains($0.bundleIdentifier ?? "") }.count
        let n = Double(sabit.count + klasor + acik + 2), en = min(n * kare * 1.07 + 43, e.frame.width - 16)
        m.dockSol = e.frame.midX - en / 2; m.dockSag = e.frame.midX + en / 2
        return m
    }

    private func kare() {
        let s = CACurrentMediaTime(); var dt = s - son; son = s
        if s - sonBakis > 0.4 { sonBakis = s; masaustuneBak(s) }
        guard pencere.isVisible, masaustunde, !ekranUyku, pencere.occlusionState.contains(.visible) else { if !pencere.ignoresMouseEvents { pencere.ignoresMouseEvents = true }; return }
        dt = min(dt, 0.1); biriken += dt
        let f = NSEvent.mouseLocation, icte = karakter.govdeKutusu.contains(f)
        if !tutuluyor, pencere.ignoresMouseEvents == icte { pencere.ignoresMouseEvents = !icte }
        // Uyurken ve dururken daha az çizer: pil dostu.
        let islak = karakter.gok != .gunes && karakter.gok != .bulut && karakter.gok != .gece
        let hedef = tutuluyor || !karakter.sakinMi || islak ? 1.0 / 30 : (karakter.uyuyor ? 1.0 / 8 : 1.0 / 15)
        let yakin = abs(f.x - karakter.konum.x) < 70 && abs(f.y - karakter.konum.y) < 80
        guard yakin || biriken >= hedef * 0.9 else { return }
        let d = biriken; biriken = 0
        if tutuluyor { karakter.suru(f, d) }
        let bos = { (t: CGEventType) in CGEventSource.secondsSinceLastEventType(.combinedSessionState, eventType: t) }
        karakter.guncelle(d, Girdi(fare: f, klavyeSn: bos(.keyDown), bostaSn: min(bos(.keyDown), bos(.mouseMoved), bos(.leftMouseDown), bos(.scrollWheel)), simdi: Date()))
        sahne.guncelle(karakter.durus, karakter.esya, d)
        if sahne.simsekCakti, karakter.sakinMi, !karakter.uyuyor { karakter.dene(.irkil, 1.2) }
        let k = karakter.konum, o = NSPoint(x: (k.x - Sahne.en / 2).rounded(), y: (k.y - Sahne.zemin).rounded()); if pencere.frame.origin != o { pencere.setFrameOrigin(o) }
        balon.yerlestir(k, genis: karakter.esya.sezlong, solSinir: karakter.mekan.minX + 10)
    }

    // MARK: Menü

    func menuNeedsUpdate(_ m: NSMenu) {
        m.removeAllItems()
        func satir(_ s: String, _ a: Selector? = nil, _ acik: Bool = false, _ o: Any? = nil, _ h: NSMenu? = nil) { let i = NSMenuItem(title: s, action: a, keyEquivalent: ""); i.target = self; i.isEnabled = a != nil; i.state = acik ? .on : .off; i.representedObject = o; (h ?? m).addItem(i) }
        func alt(_ s: String) -> NSMenu { let i = NSMenuItem(title: s, action: nil, keyEquivalent: ""), a = NSMenu(); a.autoenablesItems = false; i.submenu = a; m.addItem(i); return a }
        satir(hava.derece.map { "\(hava.yerAdi): \(Int($0.rounded()))°, \(hava.aciklama)" } ?? (hava.hata ? "Hava alınamadı, yeniden denenecek" : hava.aciklama))
        satir("Bugün \(karakter.huy.rawValue)"); m.addItem(.separator())
        satir("Bir şey söyle", #selector(soyle)); satir("Gezmeye çıkar", #selector(gez)); satir(pencere.isVisible ? "Gizle" : "Göster", #selector(gizle)); m.addItem(.separator())
        let h = alt("Havayı dene"); satir("Gerçek hava", #selector(havaSec), havaDene == nil, nil, h); h.addItem(.separator())
        for (g, a) in [(Gok.gunes, "Güneşli"), (.yagmur, "Yağmurlu"), (.firtina, "Fırtına"), (.kar, "Karlı"), (.bulut, "Bulutlu"), (.gece, "Gece")] { satir(a, #selector(havaSec), havaDene == g, g.rawValue, h) }
        let r = alt("Ruh hâlini dene"); satir("Günün ruh hâli", #selector(huySec), karakter.huyDene == nil, nil, r); r.addItem(.separator())
        for x in Huy.allCases { satir(x.rawValue.prefix(1).uppercased() + x.rawValue.dropFirst(), #selector(huySec), karakter.huyDene == x, x.rawValue, r) }
        let k = alt("Konum"); satir("Bulunduğum yer", #selector(otomatik), hava.kaynak == .otomatik, nil, k); satir(hava.kaynak == .elle ? "Elle: \(hava.yerAdi)…" : "Elle gir…", #selector(elle), hava.kaynak == .elle, nil, k)
        if hava.kaynak == .otomatik, hava.izinYok { satir("Konum izni kapalı, \(hava.yerAdi) kullanılıyor", nil, false, nil, k) }
        m.addItem(.separator()); satir("İkinci Beyin'den bilgi söylesin", #selector(beyinAc), beyinAcik); satir("Mac açılınca başlasın", #selector(acilis), SMAppService.mainApp.status == .enabled)
        m.addItem(.separator()); satir("Kapat", #selector(kapat))
    }
    @objc private func soyle() { karakter.konusBir(zorla: true) }
    @objc private func gez() { karakter.gez() }
    @objc private func gizle() { if pencere.isVisible { pencere.orderOut(nil); balon.kapat() } else { pencere.orderFrontRegardless() } }
    @objc private func havaSec(_ i: NSMenuItem) { havaDene = (i.representedObject as? String).flatMap(Gok.init); havayiUygula() }
    @objc private func huySec(_ i: NSMenuItem) { karakter.huyDene = (i.representedObject as? String).flatMap(Huy.init) }
    @objc private func otomatik() { hava.otomatigeGec() }
    @objc private func beyinAc() { ayar.set(!beyinAcik, forKey: "beyin") }
    @objc private func acilis() { do { if SMAppService.mainApp.status == .enabled { try SMAppService.mainApp.unregister() } else { try SMAppService.mainApp.register() } } catch { uyar("Açılış ayarı değiştirilemedi", error.localizedDescription) } }
    @objc private func kapat() { NSApp.terminate(nil) }
    @objc private func elle() {
        let a = NSAlert(); a.messageText = "Hangi şehrin havasına baksın?"; a.addButton(withTitle: "Kaydet"); a.addButton(withTitle: "Vazgeç")
        let t = NSTextField(frame: NSRect(x: 0, y: 0, width: 230, height: 24)); t.placeholderString = "Bursa"; a.accessoryView = t; a.window.initialFirstResponder = t; NSApp.activate(ignoringOtherApps: true)
        guard a.runModal() == .alertFirstButtonReturn, !t.stringValue.trimmingCharacters(in: .whitespaces).isEmpty else { return }
        let y = t.stringValue; hava.elleGir(y) { [weak self] n in if n == nil { self?.uyar("“\(y)” bulunamadı", "Yazımı ve internet bağlantını kontrol edip yeniden dene.") } }
    }
    private func uyar(_ b: String, _ s: String) { let a = NSAlert(); a.messageText = b; a.informativeText = s; NSApp.activate(ignoringOtherApps: true); a.runModal() }

    static func simge() -> NSImage {
        let i = NSImage(size: NSSize(width: 18, height: 18), flipped: false) { _ in
            NSColor.black.setFill(); let p = NSBezierPath(); p.windingRule = .evenOdd
            p.appendRoundedRect(NSRect(x: 3, y: 5.5, width: 12, height: 9), xRadius: 1, yRadius: 1); p.appendRect(NSRect(x: 5.5, y: 9, width: 1.5, height: 3)); p.appendRect(NSRect(x: 11, y: 9, width: 1.5, height: 3)); p.fill()
            for r in [NSRect(x: 1, y: 8.5, width: 2, height: 3), NSRect(x: 15, y: 8.5, width: 2, height: 3), NSRect(x: 4, y: 2.5, width: 1.6, height: 3), NSRect(x: 6.6, y: 2.5, width: 1.6, height: 3), NSRect(x: 9.8, y: 2.5, width: 1.6, height: 3), NSRect(x: 12.4, y: 2.5, width: 1.6, height: 3)] { r.fill() }
            return true
        }
        i.isTemplate = true; return i
    }
}

let args = CommandLine.arguments
if args.count > 1, args[1].hasPrefix("--") { Deneme.calistir(Array(args.dropFirst())); exit(0) }
let app = NSApplication.shared, vekil = Uygulama()
app.setActivationPolicy(.accessory); app.delegate = vekil; app.run()
