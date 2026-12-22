import AppKit

/// Karakterin yanında beliren, tıklamayı engellemeyen konuşma baloncuğu.
final class Baloncuk: NSPanel {
    private final class Gorunum: NSView {
        var yazi = "", sagda = true
        static let bicim: [NSAttributedString.Key: Any] = { let p = NSMutableParagraphStyle(); p.lineSpacing = 2; return [.font: NSFont.systemFont(ofSize: 13, weight: .medium), .paragraphStyle: p] }()
        override func draw(_ r: NSRect) {
            let k = bounds.insetBy(dx: 12, dy: 10), yol = NSBezierPath(roundedRect: k, xRadius: 13, yRadius: 13), uc = NSBezierPath()
            let x = sagda ? k.maxX : k.minX, y = sagda ? 1.0 : -1.0
            uc.move(to: NSPoint(x: x - y * 2, y: k.minY + 24)); uc.line(to: NSPoint(x: x + y * 9, y: k.minY + 11)); uc.line(to: NSPoint(x: x - y * 2, y: k.minY + 12)); uc.close()
            NSGraphicsContext.saveGraphicsState()
            let g = NSShadow(); g.shadowColor = NSColor.black.withAlphaComponent(0.28); g.shadowBlurRadius = 8; g.shadowOffset = NSSize(width: 0, height: -2); g.set()
            let c = NSGraphicsContext.current!.cgContext; c.beginTransparencyLayer(auxiliaryInfo: nil)
            NSColor.windowBackgroundColor.setFill(); yol.fill(); uc.fill(); c.endTransparencyLayer(); NSGraphicsContext.restoreGraphicsState()
            var b = Gorunum.bicim; b[.foregroundColor] = NSColor.labelColor
            (yazi as NSString).draw(with: k.insetBy(dx: 13, dy: 9), options: .usesLineFragmentOrigin, attributes: b)
        }
    }
    private let g = Gorunum(), sayac = NSObject()
    private(set) var acik = false
    private var kapanis: DispatchWorkItem?

    init() {
        super.init(contentRect: .zero, styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: true)
        isOpaque = false; backgroundColor = .clear; hasShadow = false; ignoresMouseEvents = true; level = NSWindow.Level(rawValue: KarakterPenceresi.seviye.rawValue + 1); hidesOnDeactivate = false
        collectionBehavior = [.canJoinAllSpaces, .stationary, .ignoresCycle]; contentView = g; alphaValue = 0; animationBehavior = .none
    }
    override func constrainFrameRect(_ f: NSRect, to s: NSScreen?) -> NSRect { f }

    static func boyut(_ s: String) -> NSSize {
        let r = (s as NSString).boundingRect(with: NSSize(width: 230, height: 400), options: .usesLineFragmentOrigin, attributes: Gorunum.bicim)
        return NSSize(width: ceil(r.width) + 52, height: ceil(r.height) + 40)
    }
    func soyle(_ s: String) {
        g.yazi = s; setContentSize(Baloncuk.boyut(s)); acik = true; orderFrontRegardless(); g.needsDisplay = true
        NSAnimationContext.runAnimationGroup { $0.duration = 0.25; animator().alphaValue = 1 }
        kapanis?.cancel(); let w = DispatchWorkItem { [weak self] in self?.kapat() }; kapanis = w
        DispatchQueue.main.asyncAfter(deadline: .now() + min(12, 3.5 + Double(s.count) * 0.07), execute: w)
    }
    func kapat() { acik = false; NSAnimationContext.runAnimationGroup({ $0.duration = 0.3; animator().alphaValue = 0 }, completionHandler: { [weak self] in if self?.acik == false { self?.orderOut(nil) } }) }
    func yerlestir(_ k: CGPoint, genis: Bool, solSinir: Double) {
        guard acik else { return }
        let ara = genis ? 58.0 : 30.0, sagda = k.x - ara - frame.width > solSinir
        if g.sagda != sagda { g.sagda = sagda; g.needsDisplay = true }
        setFrameOrigin(NSPoint(x: sagda ? k.x - ara - frame.width : k.x + ara, y: k.y + 14))
    }
    /// Kontrol için baloncuğu resme çizer.
    static func ciz(_ s: String) -> NSImage { let v = Gorunum(frame: NSRect(origin: .zero, size: boyut(s))); v.yazi = s; let i = NSImage(size: v.frame.size); i.lockFocus(); v.draw(v.bounds); i.unlockFocus(); return i }
}
