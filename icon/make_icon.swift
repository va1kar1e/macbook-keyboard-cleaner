import Cocoa

func render(_ px: Int) -> Data {
    let s = CGFloat(px)
    let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: px, pixelsHigh: px, bitsPerSample: 8,
                               samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
                               colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
    let u = s / 1024
    func c(_ r: CGFloat,_ g: CGFloat,_ b: CGFloat,_ a: CGFloat = 1) -> NSColor { NSColor(red: r/255, green: g/255, blue: b/255, alpha: a) }

    // Background squircle (CP AXTRA blue)
    let bg = NSBezierPath(roundedRect: NSRect(x: 100*u, y: 100*u, width: 824*u, height: 824*u), xRadius: 185*u, yRadius: 185*u)
    NSGradient(starting: c(78,148,232), ending: c(36,88,175))!.draw(in: bg, angle: -90)

    // Keyboard body
    let kb = NSBezierPath(roundedRect: NSRect(x: 190*u, y: 270*u, width: 644*u, height: 400*u), xRadius: 50*u, yRadius: 50*u)
    NSGraphicsContext.current?.saveGraphicsState()
    let sh = NSShadow(); sh.shadowColor = c(0,0,0,0.35); sh.shadowBlurRadius = 30*u; sh.shadowOffset = NSSize(width: 0, height: -14*u)
    sh.set()
    c(245,247,251).setFill(); kb.fill()
    NSGraphicsContext.current?.restoreGraphicsState()

    // Keys
    let keyColor = c(206,218,238)
    func key(_ x: CGFloat,_ y: CGFloat,_ w: CGFloat,_ h: CGFloat = 70) {
        let p = NSBezierPath(roundedRect: NSRect(x: x*u, y: y*u, width: w*u, height: h*u), xRadius: 16*u, yRadius: 16*u)
        keyColor.setFill(); p.fill()
    }
    let left: CGFloat = 225, gap: CGFloat = 14, kw: CGFloat = 60
    for row in 0..<3 {
        let y = CGFloat(570 - row*88)
        if row < 2 {
            for i in 0..<8 { key(left + CGFloat(i)*(kw+gap), y, kw) }
        }
    }
    // space bar row
    key(225, 394, 90); key(329, 394, 70)
    key(413, 394, 300)  // space
    key(727, 394, 70); 
    // yellow accent key (CP AXTRA yellow)
    let acc = NSBezierPath(roundedRect: NSRect(x: 727*u, y: 394*u, width: 70*u, height: 70*u), xRadius: 16*u, yRadius: 16*u)
    c(246,194,74).setFill(); acc.fill()

    // Sparkles (clean!)
    func sparkle(_ cx: CGFloat,_ cy: CGFloat,_ r: CGFloat) {
        let p = NSBezierPath()
        let pts = 4
        for i in 0..<(pts*2) {
            let a = CGFloat(i) * .pi / CGFloat(pts) - .pi/2
            let rad = i % 2 == 0 ? r : r*0.28
            let pt = CGPoint(x: (cx + cos(a)*rad)*u, y: (cy + sin(a)*rad)*u)
            i == 0 ? p.move(to: pt) : p.line(to: pt)
        }
        p.close(); c(255,255,255).setFill(); p.fill()
    }
    sparkle(730, 790, 85); sparkle(595, 810, 38); sparkle(855, 700, 34)

    // Brush: handle + bristles
    NSGraphicsContext.current?.saveGraphicsState()
    let t = NSAffineTransform(); t.translateX(by: 330*u, yBy: 330*u); t.rotate(byDegrees: 38); t.concat()
    let handle = NSBezierPath(roundedRect: NSRect(x: -26*u, y: 20*u, width: 52*u, height: 250*u), xRadius: 26*u, yRadius: 26*u)
    c(246,194,74).setFill(); handle.fill()
    let ferrule = NSBezierPath(roundedRect: NSRect(x: -40*u, y: -30*u, width: 80*u, height: 70*u), xRadius: 12*u, yRadius: 12*u)
    c(210,214,222).setFill(); ferrule.fill()
    let bristle = NSBezierPath(roundedRect: NSRect(x: -44*u, y: -130*u, width: 88*u, height: 110*u), xRadius: 30*u, yRadius: 30*u)
    c(255,255,255).setFill(); bristle.fill()
    c(190,200,220).setStroke(); bristle.lineWidth = 4*u; bristle.stroke()
    NSGraphicsContext.current?.restoreGraphicsState()

    NSGraphicsContext.restoreGraphicsState()
    return rep.representation(using: .png, properties: [:])!
}

let dir = CommandLine.arguments[1]
for (name, px) in [("16",16),("16@2x",32),("32",32),("32@2x",64),("128",128),("128@2x",256),("256",256),("256@2x",512),("512",512),("512@2x",1024)] {
    try! render(px).write(to: URL(fileURLWithPath: "\(dir)/icon_\(name.replacingOccurrences(of: "@2x", with: ""))\(name.contains("@2x") ? "@2x" : "").png".replacingOccurrences(of: "icon_\(name.replacingOccurrences(of: "@2x", with: ""))", with: "icon_\(name.replacingOccurrences(of: "@2x", with: ""))x\(name.replacingOccurrences(of: "@2x", with: ""))")))
}
