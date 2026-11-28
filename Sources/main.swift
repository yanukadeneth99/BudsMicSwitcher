// BudsMicSwitcher: a tiny menu-bar app that keeps Bluetooth earbuds in high-quality stereo mode by using the MacBook microphone, and only switches the input to the earbuds' microphone while a call app (Zoom, Meet, Teams, ...) is actually using the mic.
// WHY: when any app opens a Bluetooth headset's mic, macOS moves the headset from A2DP (stereo music) to HFP (mono 16 kHz voice). Keeping the built-in mic as the input avoids that switch outside of calls.

import AppKit
import CoreAudio

// MARK: - Settings

// WHAT: version and project details shown in the menu. WHY: lets users see which version they run and find the project page.
let appVersion = "1.0.0"
let projectURL = URL(string: "https://github.com/yanukadeneth99/BudsMicSwitcher")!

// WHAT: bundle ID prefixes of apps that count as "a call". WHY: only these apps get the earbuds' mic; anything else (dictation, voice memos, Siri) keeps using the built-in mic so music quality is not touched. Browsers are included because Google Meet and similar run inside them. Use `--status` while in a call to see the exact ID of an app that is missing.
let callAppPrefixes = [
    "us.zoom.xos",                 // Zoom
    "com.microsoft.teams",         // Microsoft Teams (old and new, "teams2")
    "com.hnc.Discord",             // Discord
    "com.tinyspeck.slackmacgap",   // Slack huddles
    "com.apple.FaceTime",          // FaceTime
    "net.whatsapp.WhatsApp",       // WhatsApp
    "ru.keepcoder.Telegram",       // Telegram
    "com.google.Chrome",           // Chrome and its helper processes (Meet)
    "com.apple.WebKit.GPU",        // Safari captures the mic in this helper process
    "com.apple.Safari",            // Safari
    "company.thebrowser",          // Arc / Dia
    "com.brave.Browser",           // Brave
    "com.microsoft.edgemac",       // Edge
    "org.mozilla.firefox",         // Firefox
]

// WHAT: how often the app re-checks who is using the mic. WHY: a simple 1-second poll is easier to understand than CoreAudio change listeners and costs almost nothing.
let checkInterval: TimeInterval = 1.0

// MARK: - CoreAudio helpers

// WHAT: builds the "address" CoreAudio needs to look up a property. WHY: every CoreAudio call needs one, so this removes repetition.
func address(_ selector: AudioObjectPropertySelector, _ scope: AudioObjectPropertyScope = kAudioObjectPropertyScopeGlobal) -> AudioObjectPropertyAddress {
    AudioObjectPropertyAddress(mSelector: selector, mScope: scope, mElement: kAudioObjectPropertyElementMain)
}

let systemObject = AudioObjectID(kAudioObjectSystemObject)

// WHAT: reads a 32-bit number property (device IDs, flags, transport type). Returns nil if CoreAudio refuses.
func readUInt32(_ object: AudioObjectID, _ selector: AudioObjectPropertySelector) -> UInt32? {
    var addr = address(selector)
    var value: UInt32 = 0
    var size = UInt32(MemoryLayout<UInt32>.size)
    let status = AudioObjectGetPropertyData(object, &addr, 0, nil, &size, &value)
    return status == noErr ? value : nil
}

// WHAT: reads a text property (device name, app bundle ID). WHY: CoreAudio hands back a CFString we own, so takeRetainedValue frees it correctly.
func readString(_ object: AudioObjectID, _ selector: AudioObjectPropertySelector) -> String? {
    var addr = address(selector)
    var value: Unmanaged<CFString>?
    var size = UInt32(MemoryLayout<Unmanaged<CFString>?>.size)
    let status = AudioObjectGetPropertyData(object, &addr, 0, nil, &size, &value)
    guard status == noErr, let text = value else { return nil }
    return text.takeRetainedValue() as String
}

// WHAT: reads a list of CoreAudio object IDs (all devices, all audio processes). WHY: first asks for the size, then fills an array of that size.
func readObjectList(_ object: AudioObjectID, _ selector: AudioObjectPropertySelector) -> [AudioObjectID] {
    var addr = address(selector)
    var size: UInt32 = 0
    guard AudioObjectGetPropertyDataSize(object, &addr, 0, nil, &size) == noErr, size > 0 else { return [] }
    var ids = [AudioObjectID](repeating: 0, count: Int(size) / MemoryLayout<AudioObjectID>.size)
    guard AudioObjectGetPropertyData(object, &addr, 0, nil, &size, &ids) == noErr else { return [] }
    return ids
}

// WHAT: true if the device can record. WHY: a Bluetooth headset shows up as a device with input and/or output streams; we only want ones with input.
func hasInputStreams(_ device: AudioObjectID) -> Bool {
    var addr = address(kAudioDevicePropertyStreams, kAudioObjectPropertyScopeInput)
    var size: UInt32 = 0
    return AudioObjectGetPropertyDataSize(device, &addr, 0, nil, &size) == noErr && size > 0
}

// WHAT: the facts we need about one audio device.
struct Device {
    let id: AudioObjectID
    let name: String
    let transport: UInt32
    let canRecord: Bool

    var isBluetooth: Bool { transport == kAudioDeviceTransportTypeBluetooth || transport == kAudioDeviceTransportTypeBluetoothLE }
    var isBuiltIn: Bool { transport == kAudioDeviceTransportTypeBuiltIn }
}

func allDevices() -> [Device] {
    readObjectList(systemObject, kAudioHardwarePropertyDevices).map { id in
        Device(id: id,
               name: readString(id, kAudioObjectPropertyName) ?? "Unknown",
               transport: readUInt32(id, kAudioDevicePropertyTransportType) ?? 0,
               canRecord: hasInputStreams(id))
    }
}

// WHAT: changes the system's default microphone. WHY: call apps set to "Same as System" follow this, so switching it moves them to the right mic.
func setDefaultInput(_ device: AudioObjectID) -> Bool {
    var addr = address(kAudioHardwarePropertyDefaultInputDevice)
    var value = device
    let status = AudioObjectSetPropertyData(systemObject, &addr, 0, nil, UInt32(MemoryLayout<AudioObjectID>.size), &value)
    return status == noErr
}

// WHAT: bundle IDs of every app currently recording from any mic. WHY: macOS 14+ lists audio "process objects" with an is-recording flag, so we can see who is using the mic without needing mic permission ourselves.
func appsUsingMic() -> [String] {
    readObjectList(systemObject, kAudioHardwarePropertyProcessObjectList).compactMap { process in
        guard readUInt32(process, kAudioProcessPropertyIsRunningInput) == 1 else { return nil }
        if let bundleID = readString(process, kAudioProcessPropertyBundleID), !bundleID.isEmpty { return bundleID }
        return "pid \(readUInt32(process, kAudioProcessPropertyPID) ?? 0)"
    }
}

func isCallApp(_ bundleID: String) -> Bool {
    callAppPrefixes.contains { bundleID.hasPrefix($0) }
}

// MARK: - Decision

// WHAT: the result of one check: which mic should be the default, and a short human-readable reason.
struct Decision {
    let target: Device?      // nil means "leave the input alone"
    let reason: String
    let inCall: Bool
}

// WHAT: the whole rule in one place. WHY: keeping it as a plain function makes the behaviour easy to read and to test with `--status`.
// Rule: only act when the sound is going to a Bluetooth headset. In a call, use that headset's mic; otherwise use the built-in mic.
func decide() -> Decision {
    let devices = allDevices()
    let outputID = readUInt32(systemObject, kAudioHardwarePropertyDefaultOutputDevice) ?? 0
    guard let output = devices.first(where: { $0.id == outputID }), output.isBluetooth else {
        return Decision(target: nil, reason: "Output is not Bluetooth, nothing to do", inCall: false)
    }

    // WHY match by name: macOS may list a headset's speaker and mic as separate devices, but they share the same name.
    let headsetMic = devices.first { $0.isBluetooth && $0.canRecord && $0.name == output.name }
    let builtInMic = devices.first { $0.isBuiltIn && $0.canRecord }
    let callApps = appsUsingMic().filter(isCallApp)

    if !callApps.isEmpty {
        guard let headsetMic else { return Decision(target: nil, reason: "In a call, but \(output.name) has no mic", inCall: true) }
        return Decision(target: headsetMic, reason: "Call (\(callApps[0])): using \(headsetMic.name) mic", inCall: true)
    }
    guard let builtInMic else { return Decision(target: nil, reason: "No built-in mic found", inCall: false) }
    return Decision(target: builtInMic, reason: "No call: \(builtInMic.name), \(output.name) stays in stereo", inCall: false)
}

// MARK: - Command-line check

// WHAT: `BudsMicSwitcher --status` prints what the app sees and would do, without changing anything. WHY: lets you find a missing call app's bundle ID and check the logic safely.
if CommandLine.arguments.contains("--status") {
    let currentInput = readUInt32(systemObject, kAudioHardwarePropertyDefaultInputDevice) ?? 0
    print("Devices:")
    for device in allDevices() {
        let marks = [device.isBluetooth ? "bluetooth" : nil, device.isBuiltIn ? "built-in" : nil, device.canRecord ? "can record" : nil, device.id == currentInput ? "CURRENT INPUT" : nil].compactMap { $0 }
        print("  [\(device.id)] \(device.name)  (\(marks.joined(separator: ", ")))")
    }
    print("Apps using a mic now: \(appsUsingMic())")
    let decision = decide()
    print("Decision: \(decision.reason)")
    exit(0)
}

// MARK: - Menu-bar app

// WHY: when started in the background, output goes to a log file, which is normally written in big delayed chunks; line buffering writes each switch to the log right away.
setvbuf(stdout, nil, _IOLBF, 0)

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    let statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
    let statusLine = NSMenuItem(title: "Starting…", action: nil, keyEquivalent: "")
    let pauseItem = NSMenuItem(title: "Pause switching", action: #selector(togglePause), keyEquivalent: "p")
    var paused = false
    var timer: Timer?

    func applicationDidFinishLaunching(_ notification: Notification) {
        let menu = NSMenu()
        statusLine.isEnabled = false
        pauseItem.target = self
        menu.addItem(statusLine)
        menu.addItem(.separator())
        menu.addItem(pauseItem)
        menu.addItem(.separator())
        // WHAT: a greyed-out "about" line plus a link to the project page.
        let aboutItem = NSMenuItem(title: "BudsMicSwitcher \(appVersion) by YASHURA", action: nil, keyEquivalent: "")
        aboutItem.isEnabled = false
        menu.addItem(aboutItem)
        let projectItem = NSMenuItem(title: "Project page…", action: #selector(openProjectPage), keyEquivalent: "")
        projectItem.target = self
        menu.addItem(projectItem)
        menu.addItem(NSMenuItem(title: "Quit", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q"))
        statusItem.menu = menu

        // WHY assumeIsolated: the timer fires on the main thread, so it is safe to call main-thread UI code from it.
        timer = Timer.scheduledTimer(withTimeInterval: checkInterval, repeats: true) { [weak self] _ in
            MainActor.assumeIsolated { self?.check() }
        }
        check()
    }

    // WHAT: runs the rule once and applies it. WHY: only writes the setting when it differs, so it never fights you more than once per second and logs each real change.
    func check() {
        guard !paused else { return show(icon: "pause.circle", text: "Paused: not changing the mic") }
        let decision = decide()
        if let target = decision.target,
           readUInt32(systemObject, kAudioHardwarePropertyDefaultInputDevice) != target.id {
            let ok = setDefaultInput(target.id)
            print("\(Date()) switch input -> \(target.name): \(ok ? "ok" : "FAILED") (\(decision.reason))")
        }
        show(icon: decision.inCall ? "mic.fill" : "headphones", text: decision.reason)
    }

    func show(icon: String, text: String) {
        statusItem.button?.image = NSImage(systemSymbolName: icon, accessibilityDescription: "Buds Mic Switcher")
        statusLine.title = text
    }

    @objc func openProjectPage() {
        NSWorkspace.shared.open(projectURL)
    }

    @objc func togglePause() {
        paused.toggle()
        pauseItem.state = paused ? .on : .off
        check()
    }
}

// WHY assumeIsolated: the program starts on the main thread, which is where AppKit objects must be created.
MainActor.assumeIsolated {
    let app = NSApplication.shared
    let delegate = AppDelegate()
    app.delegate = delegate
    app.setActivationPolicy(.accessory)   // WHY: menu-bar only, no Dock icon
    app.run()
}
