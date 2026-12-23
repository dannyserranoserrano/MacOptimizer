import SwiftUI

let macRoot = NSHomeDirectory() + "/MacOptimizer"
import Carbon
import CoreGraphics

func runCmd(_ c: String) -> String {
    let t = Process(); t.launchPath = "/bin/bash"; t.arguments = ["-c", c]
    let p = Pipe(); t.standardOutput = p; t.standardError = p
    try? t.run(); let d = p.fileHandleForReading.readDataToEndOfFile(); t.waitUntilExit()
    return String(data: d, encoding: .utf8)?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
}
func notify(_ m: String) {
    let t = Process(); t.launchPath = "/usr/bin/osascript"
    t.arguments = ["-e", "display notification \"\(m)\" with title \"MacOptimizer\""]; try? t.run()
}
func freeRAMAction() { _ = runCmd("\(macRoot)/scripts/mac-free-ram.sh"); notify("Memoria optimizada") }
func freeSpaceAction() { _ = runCmd("\(macRoot)/scripts/mac-clean-all.sh"); notify("Espacio liberado") }

class HotKeyManager {
    static let shared = HotKeyManager()
    var ref1: EventHotKeyRef?
    var ref2: EventHotKeyRef?
    func register() {
        var type = EventTypeSpec(eventClass: OSType(kEventClassKeyboard), eventKind: UInt32(kEventHotKeyPressed))
        InstallEventHandler(GetApplicationEventTarget(), { (_, ev, _) -> OSStatus in
            var id = EventHotKeyID()
            GetEventParameter(ev, UInt32(kEventParamDirectObject), UInt32(typeEventHotKeyID), nil,
                              MemoryLayout<EventHotKeyID>.size, nil, &id)
            if id.id == 1 { freeRAMAction() }
            if id.id == 2 { freeSpaceAction() }
            return noErr
        }, 1, &type, nil, nil)
        let mods = UInt32(optionKey | cmdKey)
        RegisterEventHotKey(37, mods, EventHotKeyID(signature: OSType(0x4D4F5054), id: 1), GetApplicationEventTarget(), 0, &ref1)
        RegisterEventHotKey(14, mods, EventHotKeyID(signature: OSType(0x4D4F5054), id: 2), GetApplicationEventTarget(), 0, &ref2)
    }
}

class WidgetWindow: ObservableObject {
    weak var panel: NSPanel?
    weak var hosting: NSView?
}
class ThemeState: ObservableObject { @Published var theme = "system" }

struct DiskInfo: Identifiable { let id = UUID(); let name: String; let pct: Int; let free: String }

@main
struct MacOptimizerDesktopApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    var body: some Scene { Settings { EmptyView() } }
}

class AppDelegate: NSObject, NSApplicationDelegate {
    var panel: NSPanel!
    var statusItem: NSStatusItem!
    let windowState = WidgetWindow()
    let themeState = ThemeState()

    func applicationDidFinishLaunching(_ n: Notification) {
        HotKeyManager.shared.register()
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        if let b = statusItem.button { b.title = "⚙️" }
        let m = NSMenu()
        let show = NSMenuItem(title: "Mostrar / Ocultar widget", action: #selector(togglePanel), keyEquivalent: "w")
        show.target = self; m.addItem(show)
        let pro = NSMenuItem(title: "Abrir MacOptimizer Pro", action: #selector(openPro), keyEquivalent: "p")
        pro.target = self; m.addItem(pro)
        let k1 = NSMenuItem(title: "⌥⌘L  Liberar RAM", action: #selector(freeRAM), keyEquivalent: "")
        k1.target = self; m.addItem(k1)
        let k2 = NSMenuItem(title: "⌥⌘E  Liberar espacio", action: #selector(freeSpace), keyEquivalent: "")
        k2.target = self; m.addItem(k2)
        m.addItem(NSMenuItem.separator())
        let q = NSMenuItem(title: "Salir", action: #selector(quitApp), keyEquivalent: "q")
        q.target = self; m.addItem(q)
        statusItem.menu = m

        // Borderless: sin botones de tráfico ni "fantasmas".
        // Nivel normal: queda detrás de las ventanas de las apps, pero sigue recibiendo clics.
        panel = NSPanel(contentRect: NSRect(x: 0, y: 0, width: 340, height: 196),
                        styleMask: [.borderless, .nonactivatingPanel],
                        backing: .buffered, defer: false)
        panel.level = .normal
        panel.isFloatingPanel = false
        panel.backgroundColor = .clear
        panel.isOpaque = false
        panel.hasShadow = true
        panel.acceptsMouseMovedEvents = true
        windowState.panel = panel
        let hosting = NSHostingView(rootView: WidgetView().environmentObject(windowState).environmentObject(themeState))
        panel.contentView = hosting
        windowState.hosting = hosting
        panel.setFrameOrigin(NSPoint(x: 90, y: 520))
        panel.orderFrontRegardless()
    }
    @objc func togglePanel() { if panel.isVisible { panel.orderOut(nil) } else { panel.orderFrontRegardless() } }
    @objc func openPro() { NSWorkspace.shared.open(URL(fileURLWithPath: "\(NSHomeDirectory())/Desktop/MacOptimizerPro.app")) }
    @objc func freeRAM() { freeRAMAction() }
    @objc func freeSpace() { freeSpaceAction() }
    @objc func quitApp() { NSApplication.shared.terminate(nil) }
}

struct WidgetView: View {
    @EnvironmentObject var win: WidgetWindow
    @EnvironmentObject var themeState: ThemeState
    @State private var disks: [DiskInfo] = []
    @State private var memAvail = "0"; @State private var memUsed = "0"
    @State private var timer: Timer?
    @State private var busy = false
    @State private var showSettings = false
    @State private var dragStart: NSPoint?

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 6) {
                Image(systemName: "gauge.high").font(.system(size: 15, weight: .bold)).foregroundColor(.accentColor)
                Text("MacOptimizer").font(.system(size: 12, weight: .semibold))
                Spacer()
                Button(action: { showSettings = true }) { Image(systemName: "gearshape").font(.system(size: 13)) }
                    .buttonStyle(.plain).help("Configurar")
            }
            .padding(.leading, 8)
            .gesture(
                DragGesture()
                    .onChanged { g in
                        if dragStart == nil { dragStart = win.panel?.frame.origin }
                        if let s = dragStart {
                            win.panel?.setFrameOrigin(NSPoint(x: s.x + g.translation.width,
                                                              y: s.y - g.translation.height))
                        }
                    }
                    .onEnded { _ in dragStart = nil }
            )
            Divider().opacity(0.4)
            HStack(spacing: 12) {
                ZStack {
                    Circle().stroke(Color.secondary.opacity(0.18), lineWidth: 8)
                    Circle().trim(from: 0, to: CGFloat(min(max((Double(memUsed) ?? 0)/8.0,0),1)))
                        .stroke(LinearGradient(colors: [.blue, .teal], startPoint: .top, endPoint: .bottom), style: StrokeStyle(lineWidth: 8, lineCap: .round))
                        .rotationEffect(.degrees(-90))
                    VStack(spacing: 0) {
                        Text("\(memAvail)").font(.system(size: 20, weight: .bold))
                        Text("GB libres").font(.system(size: 8)).foregroundColor(.secondary)
                    }
                }.frame(width: 66, height: 66)
                VStack(alignment: .leading, spacing: 6) {
                    ForEach(disks) { d in
                        HStack(spacing: 6) {
                            Image(systemName: d.name == "Disco Externo" ? "externaldrive" : "internaldrive")
                                .font(.system(size: 10)).foregroundColor(.secondary)
                            Text(d.name).font(.system(size: 10, weight: .medium)).frame(width: 78, alignment: .leading)
                            GeometryReader { g in
                                ZStack(alignment: .leading) {
                                    Capsule().fill(Color.secondary.opacity(0.15))
                                    Capsule().fill(d.pct >= 80 ? Color.orange : Color.accentColor)
                                        .frame(width: g.size.width * CGFloat(min(max(d.pct,0),100))/100)
                                }
                            }.frame(height: 7)
                            Text("\(d.pct)%").font(.system(size: 9, design: .monospaced)).frame(width: 26, alignment: .trailing)
                        }
                    }
                    if disks.isEmpty { Text("Sin discos configurados").font(.caption).foregroundColor(.secondary) }
                }
            }
            HStack(spacing: 6) {
                Button(action: { busy = true; DispatchQueue.global(qos: .userInitiated).async { freeSpaceAction(); DispatchQueue.main.async { busy = false; refresh() } } }) {
                    Label("Liberar espacio", systemImage: "sparkles").font(.system(size: 10))
                }.buttonStyle(.borderedProminent).controlSize(.small).disabled(busy)
                Button(action: { busy = true; DispatchQueue.global(qos: .userInitiated).async { freeRAMAction(); DispatchQueue.main.async { busy = false; refresh() } } }) {
                    Label("Liberar RAM", systemImage: "bolt.fill").font(.system(size: 10))
                }.buttonStyle(.bordered).controlSize(.small).disabled(busy)
                if busy { ProgressView().controlSize(.small) }
            }
        }
        .padding(12)
        .background(themeState.theme == "dark"
            ? AnyShapeStyle(Color(red: 0.045, green: 0.055, blue: 0.075).opacity(0.97))
            : AnyShapeStyle(.regularMaterial),
            in: RoundedRectangle(cornerRadius: 18))
        .overlay(RoundedRectangle(cornerRadius: 18)
            .stroke(themeState.theme == "dark" ? Color.white.opacity(0.10) : Color.white.opacity(0.18), lineWidth: 1))
        .frame(width: 340, height: 196)
        .preferredColorScheme(themeState.theme == "dark" ? .dark : themeState.theme == "light" ? .light : nil)
        .onChange(of: themeState.theme) { _ in applyTheme() }
        .sheet(isPresented: $showSettings) { DiskSettingsView() }
        .onAppear { refresh(); restartTimer() }
        .onDisappear { timer?.invalidate() }
    }

    func restartTimer() {
        themeState.theme = (try? String(contentsOfFile: "\(macRoot)/config/widget-theme.txt", encoding: .utf8))?.trimmingCharacters(in: .whitespacesAndNewlines) ?? "system"
        DispatchQueue.main.async { self.applyTheme() }
        timer?.invalidate()
        let raw = (try? String(contentsOfFile: "\(macRoot)/config/widget-interval.txt", encoding: .utf8)) ?? "10"
        let sec = Double(raw.trimmingCharacters(in: .whitespacesAndNewlines)) ?? 10
        timer = Timer.scheduledTimer(withTimeInterval: sec, repeats: true) { _ in refresh() }
    }
    func applyTheme() {
        let a: NSAppearance? = themeState.theme == "dark" ? NSAppearance(named: .darkAqua)
                              : themeState.theme == "light" ? NSAppearance(named: .aqua) : nil
        NSApp.appearance = a
        win.panel?.appearance = a
        win.hosting?.appearance = a
    }
    func refresh() {
        let raw = runCmd("\(macRoot)/scripts/mac-widget-data.sh")
        disks = []
        for line in raw.split(separator: "\n") {
            let p = String(line).split(separator: "|")
            if p.count >= 4 && p[0] == "DISK" { disks.append(DiskInfo(name: String(p[1]), pct: Int(p[2]) ?? 0, free: String(p[3]))) }
            if p.count >= 3 && p[0] == "MEM" { memAvail = String(p[1]); memUsed = String(p[2]) }
        }
    }
}

struct DiskSettingsView: View {
    @EnvironmentObject var themeState: ThemeState
    @Environment(\.presentationMode) var pm
    @State private var paths: [String] = []
    @State private var selected: Set<String> = []
    @State private var available: [String] = []
    @State private var newPath = ""
    @State private var interval = "10"
    @State private var theme = "system"
    @State private var soundOn = true
    @State private var autostart = true

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Configurar widget").font(.headline)
            Text("Discos, intervalo, tema y preferencias.").font(.caption).foregroundColor(.secondary)
            ScrollView {
                VStack(alignment: .leading, spacing: 6) {
                    ForEach(available, id: \.self) { p in
                        HStack {
                            Image(systemName: selected.contains(p) ? "checkmark.circle.fill" : "circle").foregroundColor(selected.contains(p) ? .accentColor : .secondary)
                            Text(p).font(.system(.caption, design: .monospaced))
                            Spacer()
                        }
                        .contentShape(Rectangle())
                        .onTapGesture { if selected.contains(p) { selected.remove(p) } else { selected.insert(p) } }
                    }
                }
            }.frame(height: 120)
            HStack {
                TextField("/ruta/personalizada", text: $newPath).textFieldStyle(.roundedBorder)
                Button("Añadir") {
                    let p = newPath.trimmingCharacters(in: .whitespaces)
                    if !p.isEmpty, FileManager.default.fileExists(atPath: p) {
                        if !available.contains(p) { available.append(p) }
                        selected.insert(p); newPath = ""
                    }
                }
            }
            HStack {
                Text("Intervalo").font(.caption)
                Picker("", selection: $interval) { Text("5 s").tag("5"); Text("10 s").tag("10"); Text("30 s").tag("30") }
                    .pickerStyle(.segmented).frame(width: 170)
            }
            HStack {
                Text("Tema").font(.caption)
                Picker("", selection: $theme) { Text("Sistema").tag("system"); Text("Claro").tag("light"); Text("Oscuro").tag("dark") }
                    .pickerStyle(.segmented).frame(width: 200)
            }
            HStack {
                Toggle("Sonido alertas", isOn: $soundOn).font(.caption)
                Toggle("Iniciar con sesión", isOn: $autostart).font(.caption)
            }
            HStack {
                Button("Cancelar") { pm.wrappedValue.dismiss() }
                Spacer()
                Button("Guardar") {
                    try? (selected.sorted().joined(separator: "\n") + "\n").write(toFile: "\(macRoot)/config/widget-disks.txt", atomically: true, encoding: .utf8)
                    try? interval.write(toFile: "\(macRoot)/config/widget-interval.txt", atomically: true, encoding: .utf8)
                    try? theme.write(toFile: "\(macRoot)/config/widget-theme.txt", atomically: true, encoding: .utf8)
                    themeState.theme = theme
                    try? (soundOn ? "on" : "off").write(toFile: "\(macRoot)/config/alert-sound.txt", atomically: true, encoding: .utf8)
                    let plist = "\(NSHomeDirectory())/Library/LaunchAgents/com.danielserrano.macoptimizer.desktop.plist"
                    if autostart { _ = runCmd("launchctl load \(plist) 2>/dev/null") }
                    else { _ = runCmd("launchctl unload \(plist) 2>/dev/null") }
                    pm.wrappedValue.dismiss()
                }.buttonStyle(.borderedProminent)
            }
        }
        .padding(20).frame(width: 380, height: 400)
        .onAppear {
            paths = (try? String(contentsOfFile: "\(macRoot)/config/widget-disks.txt", encoding: .utf8))?.split(separator: "\n").map(String.init) ?? []
            selected = Set(paths)
            available = Array(Set(paths + allVolumes())).sorted()
            interval = (try? String(contentsOfFile: "\(macRoot)/config/widget-interval.txt", encoding: .utf8))?.trimmingCharacters(in: .whitespacesAndNewlines) ?? "10"
            theme = (try? String(contentsOfFile: "\(macRoot)/config/widget-theme.txt", encoding: .utf8))?.trimmingCharacters(in: .whitespacesAndNewlines) ?? "system"
            soundOn = (try? String(contentsOfFile: "\(macRoot)/config/alert-sound.txt", encoding: .utf8))?.trimmingCharacters(in: .whitespacesAndNewlines) != "off"
            autostart = runCmd("launchctl list | grep -c com.danielserrano.macoptimizer.desktop") != "0"
        }
    }
    func allVolumes() -> [String] {
        runCmd("df -H | grep '^/dev/' | awk '{print $9}'").split(separator: "\n").map(String.init)
    }
}