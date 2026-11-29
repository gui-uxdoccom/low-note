// JBL Battery: shows a JBL speaker's battery level in the macOS menu bar.
//
// How one reading works
//   1. Scan for a Bluetooth LE advertisement from a supported speaker.
//   2. Connect for about a second and ask for the battery over JBL's own
//      service, the same way the JBL Portable app does.
//   3. Disconnect.
//
// The advertisement also carries a status byte, but on the Go 4 it did not
// track the real level (it read 48 while the speaker reported 60), so it is
// not used. Protocol details live in BatteryProtocol.swift.

import AppKit
import CoreBluetooth

let serviceID = CBUUID(string: JBLProtocol.serviceUUID)
let notifyID  = CBUUID(string: JBLProtocol.notifyUUID)
let writeID   = CBUUID(string: JBLProtocol.writeUUID)

let pollInterval: TimeInterval = 180   // seconds between readings
let attemptTimeout: TimeInterval = 20  // give up on one reading after this
let staleAfter: TimeInterval = 600     // no reading for this long = speaker off
let speakerKey = "speakerID"

final class App: NSObject, NSApplicationDelegate, CBCentralManagerDelegate, CBPeripheralDelegate {
    var statusItem: NSStatusItem!
    var central: CBCentralManager!
    let infoItem = NSMenuItem(title: "Looking for speaker…", action: nil, keyEquivalent: "")
    let seenItem = NSMenuItem(title: "", action: nil, keyEquivalent: "")
    var peripheral: CBPeripheral?
    var speakerName = "JBL speaker"
    var busy = false
    var attempt = 0
    var lastRead: Date?

    func applicationDidFinishLaunching(_ n: Notification) {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        statusItem.button?.image = NSImage(systemSymbolName: "hifispeaker.fill", accessibilityDescription: nil)
        statusItem.button?.imagePosition = .imageLeading

        let menu = NSMenu()
        menu.addItem(infoItem)
        menu.addItem(seenItem)
        menu.addItem(.separator())
        menu.addItem(item("Refresh Now", #selector(poll), key: "r"))
        menu.addItem(item("Forget This Speaker", #selector(forgetSpeaker), key: ""))
        menu.addItem(.separator())
        menu.addItem(NSMenuItem(title: "Quit JBL Battery", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q"))
        statusItem.menu = menu
        show(title: " –", info: "Looking for speaker…")

        central = CBCentralManager(delegate: self, queue: nil)
        Timer.scheduledTimer(withTimeInterval: pollInterval, repeats: true) { [weak self] _ in self?.poll() }
    }

    func item(_ title: String, _ action: Selector, key: String) -> NSMenuItem {
        let i = NSMenuItem(title: title, action: action, keyEquivalent: key)
        i.target = self
        return i
    }

    func centralManagerDidUpdateState(_ c: CBCentralManager) {
        switch c.state {
        case .poweredOn: poll()
        case .unauthorized:
            show(title: " !", info: "Bluetooth access is off. Allow it in System Settings > Privacy & Security > Bluetooth.")
        case .poweredOff: show(title: " –", info: "Bluetooth is off")
        case .unsupported: show(title: " !", info: "This Mac does not support Bluetooth LE")
        default: break
        }
    }

    // One reading: scan -> connect -> ask -> disconnect.
    @objc func poll() {
        guard central.state == .poweredOn, !busy else { return }
        busy = true
        attempt += 1
        let thisAttempt = attempt
        central.scanForPeripherals(withServices: nil, options: nil)
        DispatchQueue.main.asyncAfter(deadline: .now() + attemptTimeout) { [weak self] in
            guard let self, self.busy, self.attempt == thisAttempt else { return }
            log("no answer within \(Int(attemptTimeout))s")
            self.finish()
            self.markStaleIfNeeded()
        }
    }

    /// Lets the user switch to a different speaker: the next one found is kept.
    @objc func forgetSpeaker() {
        UserDefaults.standard.removeObject(forKey: speakerKey)
        finish()
        lastRead = nil
        seenItem.title = ""
        show(title: " –", info: "Looking for speaker…")
        poll()
    }

    func finish() {
        central.stopScan()
        if let p = peripheral, p.state != .disconnected { central.cancelPeripheralConnection(p) }
        busy = false
    }

    func centralManager(_ c: CBCentralManager, didDiscover p: CBPeripheral,
                        advertisementData adv: [String: Any], rssi: NSNumber) {
        guard busy, peripheral?.state != .connecting, peripheral?.state != .connected,
              let data = adv[CBAdvertisementDataManufacturerDataKey] as? Data,
              let model = JBLProtocol.product(fromManufacturerData: data) else { return }

        // Stick to the first speaker seen so a neighbour's is ignored.
        let id = p.identifier.uuidString
        if let saved = UserDefaults.standard.string(forKey: speakerKey) {
            if saved != id { return }
        } else {
            UserDefaults.standard.set(id, forKey: speakerKey)
        }

        speakerName = model
        peripheral = p
        p.delegate = self
        c.stopScan()
        c.connect(p, options: nil)
    }

    func centralManager(_ c: CBCentralManager, didConnect p: CBPeripheral) {
        p.discoverServices([serviceID])
    }

    func centralManager(_ c: CBCentralManager, didFailToConnect p: CBPeripheral, error: Error?) {
        log("connect failed: \(error?.localizedDescription ?? "unknown")")
        finish()
        markStaleIfNeeded()
    }

    func peripheral(_ p: CBPeripheral, didDiscoverServices error: Error?) {
        guard let s = p.services?.first(where: { $0.uuid == serviceID }) else { finish(); return }
        p.discoverCharacteristics([notifyID, writeID], for: s)
    }

    func peripheral(_ p: CBPeripheral, didDiscoverCharacteristicsFor s: CBService, error: Error?) {
        guard let n = s.characteristics?.first(where: { $0.uuid == notifyID }),
              let w = s.characteristics?.first(where: { $0.uuid == writeID }) else { finish(); return }
        p.setNotifyValue(true, for: n)
        // Give the subscription a moment to take effect before asking.
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) { [weak self] in
            guard let self, self.busy, p.state == .connected else { return }
            p.writeValue(Data(JBLProtocol.batteryRequest), for: w, type: .withResponse)
        }
    }

    func peripheral(_ p: CBPeripheral, didUpdateValueFor ch: CBCharacteristic, error: Error?) {
        guard let value = ch.value, let reading = JBLProtocol.batteryReading(fromNotification: value) else { return }
        lastRead = Date()
        log("battery \(reading.percent)%\(reading.charging ? " charging" : "")")
        show(title: " \(reading.percent)%" + (reading.charging ? "⚡" : ""),
             info: "\(speakerName): \(reading.percent)%" + (reading.charging ? ", charging" : ""))
        finish()
    }

    func markStaleIfNeeded() {
        guard let t = lastRead else { show(title: " –", info: "Speaker not found. Is it on and nearby?"); return }
        if Date().timeIntervalSince(t) > staleAfter { show(title: " –", info: "Speaker off or out of range") }
    }

    func show(title: String, info: String) {
        statusItem.button?.title = title
        statusItem.button?.toolTip = info
        // VoiceOver reads this instead of the icon plus "⚡".
        statusItem.button?.setAccessibilityLabel("JBL Battery. \(info)")
        infoItem.title = info
        if let t = lastRead {
            let f = DateFormatter(); f.timeStyle = .short
            seenItem.title = "Last read \(f.string(from: t))"
        }
    }
}

func log(_ s: String) { print(s); fflush(stdout) }

let app = NSApplication.shared
let delegate = App()
app.delegate = delegate
app.setActivationPolicy(.accessory)
app.run()
