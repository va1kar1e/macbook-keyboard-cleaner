import Cocoa
import ApplicationServices

// MARK: - Event tap (swallows every keyboard event while cleaning)

private var gTap: CFMachPort?

private func tapCallback(proxy: CGEventTapProxy, type: CGEventType,
                         event: CGEvent, refcon: UnsafeMutableRawPointer?) -> Unmanaged<CGEvent>? {
    if type == .tapDisabledByTimeout || type == .tapDisabledByUserInput {
        if let t = gTap { CGEvent.tapEnable(tap: t, enable: true) }
        return Unmanaged.passUnretained(event)
    }
    // keyDown / keyUp / flagsChanged / system-defined (media + brightness keys) -> drop
    return nil
}

final class AppDelegate: NSObject, NSApplicationDelegate {
    var window: NSWindow!
    var timeLabel: NSTextField!
    var statusLabel: NSTextField!
    var button: NSButton!
    var picker: NSPopUpButton!
    var runSource: CFRunLoopSource?
    var timer: Timer?
    var remaining = 0
    var locked = false

    let durations: [(String, Int)] = [("30 วินาที", 30), ("1 นาที", 60), ("2 นาที", 120), ("5 นาที", 300)]

    func applicationDidFinishLaunching(_ n: Notification) {
        let w = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 420, height: 320),
                         styleMask: [.titled, .closable, .miniaturizable], backing: .buffered, defer: false)
        w.title = "Macbook Keyboard Cleaner"
        w.center()
        window = w

        let v = NSView(frame: w.contentView!.bounds)
        w.contentView = v

        let title = label("🧹 โหมดเช็ดคีย์บอร์ด", size: 22, weight: .semibold)
        title.frame = NSRect(x: 20, y: 262, width: 380, height: 30)
        v.addSubview(title)

        statusLabel = label("กดปุ่มเริ่ม แล้วเช็ดคีย์บอร์ดได้เลย\nทุกปุ่มจะถูกปิดชั่วคราว (เมาส์/แทร็กแพดยังใช้ได้)", size: 13, weight: .regular)
        statusLabel.textColor = .secondaryLabelColor
        statusLabel.maximumNumberOfLines = 3
        statusLabel.frame = NSRect(x: 20, y: 205, width: 380, height: 50)
        v.addSubview(statusLabel)

        timeLabel = label("01:00", size: 64, weight: .thin)
        timeLabel.font = NSFont.monospacedDigitSystemFont(ofSize: 64, weight: .thin)
        timeLabel.frame = NSRect(x: 20, y: 120, width: 380, height: 80)
        v.addSubview(timeLabel)

        picker = NSPopUpButton(frame: NSRect(x: 40, y: 70, width: 130, height: 28))
        picker.addItems(withTitles: durations.map { $0.0 })
        picker.selectItem(at: 1)
        picker.target = self; picker.action = #selector(pickerChanged)
        v.addSubview(picker)

        button = NSButton(title: "เริ่มเช็ด", target: self, action: #selector(toggle))
        button.bezelStyle = .rounded
        button.controlSize = .large
        button.keyEquivalent = ""          // never trigger via keyboard
        button.frame = NSRect(x: 190, y: 66, width: 190, height: 36)
        v.addSubview(button)

        let hint = label("หยุดก่อนเวลา: คลิกปุ่ม “หยุด” ด้วยเมาส์", size: 11, weight: .regular)
        hint.textColor = .tertiaryLabelColor
        hint.frame = NSRect(x: 20, y: 20, width: 380, height: 18)
        v.addSubview(hint)

        w.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
        pickerChanged()
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ app: NSApplication) -> Bool { true }
    func applicationWillTerminate(_ n: Notification) { unlock() }

    func label(_ s: String, size: CGFloat, weight: NSFont.Weight) -> NSTextField {
        let l = NSTextField(wrappingLabelWithString: s)
        l.font = NSFont.systemFont(ofSize: size, weight: weight)
        l.alignment = .center
        return l
    }

    func fmt(_ s: Int) -> String { String(format: "%02d:%02d", s / 60, s % 60) }

    @objc func pickerChanged() {
        if !locked { timeLabel.stringValue = fmt(durations[picker.indexOfSelectedItem].1) }
    }

    @objc func toggle() { locked ? unlock() : lock() }

    func lock() {
        let opts = [kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: true] as CFDictionary
        guard AXIsProcessTrustedWithOptions(opts) else {
            statusLabel.stringValue = "ต้องอนุญาตสิทธิ์ก่อน: System Settings → Privacy & Security → Accessibility → เปิด Keyboard Cleaner แล้วกดเริ่มอีกครั้ง"
            return
        }
        let mask: CGEventMask =
            (1 << CGEventType.keyDown.rawValue) | (1 << CGEventType.keyUp.rawValue) |
            (1 << CGEventType.flagsChanged.rawValue) | (1 << 14) // NX_SYSDEFINED
        guard let tap = CGEvent.tapCreate(tap: .cgSessionEventTap, place: .headInsertEventTap,
                                          options: .defaultTap, eventsOfInterest: mask,
                                          callback: tapCallback, userInfo: nil) else {
            statusLabel.stringValue = "สร้างตัวบล็อกคีย์บอร์ดไม่ได้ — ตรวจสิทธิ์ Accessibility / Input Monitoring"
            return
        }
        gTap = tap
        runSource = CFMachPortCreateRunLoopSource(kCFAllocatorDefault, tap, 0)
        CFRunLoopAddSource(CFRunLoopGetMain(), runSource, .commonModes)
        CGEvent.tapEnable(tap: tap, enable: true)

        locked = true
        remaining = durations[picker.indexOfSelectedItem].1
        picker.isEnabled = false
        button.title = "หยุด"
        statusLabel.stringValue = "🔒 คีย์บอร์ดถูกล็อกอยู่ เช็ดได้เลย!"
        timeLabel.stringValue = fmt(remaining)
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
            guard let s = self else { return }
            s.remaining -= 1
            s.timeLabel.stringValue = s.fmt(max(s.remaining, 0))
            if s.remaining <= 0 { s.unlock(done: true) }
        }
        NSApp.activate(ignoringOtherApps: true)
    }

    func unlock(done: Bool = false) {
        timer?.invalidate(); timer = nil
        if let t = gTap { CGEvent.tapEnable(tap: t, enable: false) }
        if let s = runSource { CFRunLoopRemoveSource(CFRunLoopGetMain(), s, .commonModes) }
        runSource = nil; gTap = nil
        guard locked else { return }
        locked = false
        picker.isEnabled = true
        button.title = "เริ่มเช็ด"
        statusLabel.stringValue = done ? "✅ เสร็จแล้ว คีย์บอร์ดใช้งานได้ปกติ" : "🔓 ปลดล็อกแล้ว"
        pickerChanged()
        if done { NSSound.beep() }
    }
}

let app = NSApplication.shared
app.setActivationPolicy(.regular)
let delegate = AppDelegate()
app.delegate = delegate
app.run()
