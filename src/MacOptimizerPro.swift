import SwiftUI

let macRoot = NSHomeDirectory() + "/MacOptimizer"

// MARK: - Shell helpers
func runCmd(_ command: String) -> String {
    let task = Process(); task.launchPath = "/bin/bash"; task.arguments = ["-c", command]
    let pipe = Pipe(); task.standardOutput = pipe; task.standardError = pipe
    do { try task.run() } catch { return "Error: \(error)" }
    let data = pipe.fileHandleForReading.readDataToEndOfFile()
    task.waitUntilExit()
    return String(data: data, encoding: .utf8) ?? "(sin salida)"
}

func openTerminal(_ command: String) {
    let s = "tell application \"Terminal\" to do script \"\(command)\""
    let t = Process(); t.launchPath = "/usr/bin/osascript"; t.arguments = ["-e", s]; try? t.run()
    let a = Process(); a.launchPath = "/usr/bin/osascript"; a.arguments = ["-e", "tell application \"Terminal\" to activate"]; try? a.run()
}

struct DiskStat { let name: String; let pct: String; let free: String }
func diskStats() -> [DiskStat] {
    let raw = runCmd("\(macRoot)/scripts/mac-widget-data.sh")
    var out: [DiskStat] = []
    for line in raw.split(separator: "\n") {
        let p = String(line).split(separator: "|")
        if p.count >= 4, p[0] == "DISK" { out.append(DiskStat(name: String(p[1]), pct: String(p[2]), free: fmtGB(String(p[3])))) }
    }
    return out
}

func memInfo() -> (String, String) {
    let raw = runCmd("\(macRoot)/scripts/mac-widget-data.sh")
    for line in raw.split(separator: "\n") {
        let p = String(line).split(separator: "|")
        if p.count >= 3, p[0] == "MEM" { return (String(p[1]), String(p[2])) }
    }
    return ("0", "0")
}

func extPath() -> String {
    runCmd("\(macRoot)/scripts/mac-ext-path.sh 2>/dev/null")
}

func fmtGB(_ s: String) -> String {
    // df -H on macOS prints "G"/"M"/"K" without B; convert to GB/MB/KB
    let t = s.trimmingCharacters(in: .whitespacesAndNewlines)
    return t.replacingOccurrences(of: "G", with: "GB").replacingOccurrences(of: "M", with: "MB").replacingOccurrences(of: "K", with: "KB")
}

func notify(_ msg: String) {
    let t = Process(); t.launchPath = "/usr/bin/osascript"
    t.arguments = ["-e", "display notification \"\(msg)\" with title \"MacOptimizer Pro\""]; try? t.run()
}

class AppState: ObservableObject { @Published var selection = "Dashboard" }

@main
struct MacOptimizerProApp: App {
    @StateObject var appState = AppState()
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(appState)
                .frame(minWidth: 980, minHeight: 680)
        }
        .commands {
            // Usamos los menús estándar del sistema (Localized) en lugar de crear duplicados.
            CommandGroup(after: .newItem) {
                Button("Panel de control") { appState.selection = "Dashboard" }
                Button("Configuración...") { appState.selection = "Configuración" }
            }
            CommandMenu("MacOptimizer") {
                Button("Estado del equipo") { appState.selection = "Estado" }
                Button("Auditoría completa") { appState.selection = "Auditoría" }
                Divider()
                Button(action: { appState.selection = "Limpieza cachés" }) { Label("Limpieza de cachés", systemImage: "sparkles") }
                Button("Monitor de salud") { appState.selection = "Salud" }
                Button("Verificar integridad") { appState.selection = "Integridad" }
                Divider()
                Button("Liberar espacio") { appState.selection = "Optimizar" }
                Button("Exportar informe PDF") { appState.selection = "Exportar PDF" }
            }
            CommandGroup(replacing: .help) {
                Button("Índice de documentación") { appState.selection = "Documentos" }
            }
        }
    }
}

struct ContentView: View {
    @EnvironmentObject var appState: AppState
    @State private var output: String = ""
    @State private var apps: [String] = []
    @State private var selectedApp: String = ""

    var body: some View {
        NavigationSplitView {
            ScrollView {
                VStack(alignment: .leading, spacing: 2) {
                    SidebarHeader(text: "Panel")
                    SidebarButton(title: "Dashboard", icon: "gauge.high")
                    SidebarButton(title: "Mi equipo", icon: "laptopcomputer")
                    SidebarButton(title: "Configuración", icon: "gearshape")
                    SidebarButton(title: "Desinstalador", icon: "trash")
                    SidebarButton(title: "Monitor de Red", icon: "network")
                    SidebarButton(title: "Monitor WiFi", icon: "wifi")
                    SidebarHeader(text: "Mantenimiento")
                    SidebarButton(title: "Estado", icon: "waveform.path.ecg")
                    SidebarButton(title: "Auditoría", icon: "doc.text.magnifyingglass")
                    SidebarButton(title: "Limpieza cachés", icon: "broom")
                    SidebarButton(title: "Salud", icon: "heart.text.square")
                    SidebarButton(title: "Integridad", icon: "checkmark.shield")
                    SidebarHeader(text: "Almacenamiento")
                    SidebarButton(title: "Archivos grandes", icon: "externaldrive")
                    SidebarButton(title: "Sugerencias", icon: "lightbulb")
                    SidebarButton(title: "Árbol de disco", icon: "folder")
                    SidebarButton(title: "Buscador de duplicados", icon: "doc.on.doc.fill")
                    SidebarButton(title: "Archivos temporales", icon: "doc.badge.clock")
                    SidebarButton(title: "Historial de espacio", icon: "chart.xyaxis.line")
                    SidebarButton(title: "Historial de RAM", icon: "chart.line.uptrend.xyaxis")
                    SidebarButton(title: "Exportar históricos", icon: "square.and.arrow.up")
                    SidebarButton(title: "Optimizar", icon: "arrow.down.circle")
                    SidebarHeader(text: "Sistema")
                    SidebarButton(title: "Gestor de Login", icon: "person.crop.circle.badge.checkmark")
                    SidebarButton(title: "Apps sin usar", icon: "app.dashed")
                    SidebarButton(title: "Limpiar idiomas", icon: "globe.badge.chevron.backward")
                    SidebarButton(title: "Exportar PDF", icon: "doc.text.fill")
                    SidebarButton(title: "Gestor de discos", icon: "externaldrive.connected.to.line.below")
                    SidebarButton(title: "Visor de logs", icon: "terminal")
                    SidebarButton(title: "Perfil de rendimiento", icon: "bolt.shield")
                    SidebarButton(title: "Batería", icon: "battery.100.bolt")
                    SidebarButton(title: "Programador de tareas", icon: "calendar.badge.clock")
                    SidebarButton(title: "Térmico", icon: "thermometer")
                    SidebarButton(title: "Procesos / Apps pesadas", icon: "cpu")
                    SidebarButton(title: "Extensiones navegador", icon: "puzzlepiece.extension")
                    SidebarButton(title: "Visor de Reportes", icon: "chart.bar.doc.horizontal")
                    SidebarButton(title: "Documentos", icon: "doc.on.doc")
                }
                .padding(10)
            }
            .frame(minWidth: 250)
        } detail: { detailView.frame(maxWidth: .infinity, maxHeight: .infinity) }
    }

    @ViewBuilder
    var detailView: some View {
        Group {
            switch appState.selection {
            case "Dashboard": dashboardView
            case "Mi equipo": HardwarePanel()
            case "Configuración": configView
            case "Desinstalador": uninstallerView
            case "Monitor de Red": networkMonitorView
            case "Monitor WiFi": simpleView(title: "Monitor WiFi", cmd: "\(macRoot)/scripts/mac-wifi.sh")
            case "Gestor de Login": loginManagerView
            case "Apps sin usar": unusedAppsView
            case "Limpiar idiomas": LanguagePanel()
            case "Exportar PDF": exportPdfView
            case "Visor de Reportes": reportsView
            case "Estado": simpleView(title: "Estado del equipo", cmd: "\(macRoot)/scripts/mac-optimizer-agent.sh status")
            case "Auditoría": fileView(title: "Auditoría", cmd: "\(macRoot)/scripts/mac-optimizer-agent.sh audit", path: "\(macRoot)/reports")
            case "Limpieza cachés": simpleView(title: "Limpieza de cachés", cmd: "\(macRoot)/scripts/mac-cache-clean.sh")
            case "Salud": simpleView(title: "Monitor de salud", cmd: "\(macRoot)/scripts/mac-storage-health.sh")
            case "Integridad": simpleView(title: "Verificar integridad", cmd: "\(macRoot)/scripts/mac-integrity-check.sh")
            case "Archivos grandes": simpleView(title: "Archivos grandes", cmd: "\(macRoot)/scripts/mac-large-files.sh 500M")
            case "Sugerencias": simpleView(title: "Sugerencias inteligentes", cmd: "\(macRoot)/scripts/mac-suggest.sh 90 100")
            case "Árbol de disco": simpleView(title: "Árbol de uso de disco", cmd: "\(macRoot)/scripts/mac-disk-tree.sh \(NSHomeDirectory()) 2")
            case "Buscador de duplicados": DuplicatePanel()
            case "Archivos temporales": tempFilesView
            case "Historial de espacio": historyView
            case "Historial de RAM": ramHistoryView
            case "Exportar históricos": simpleView(title: "Exportar históricos", cmd: "\(macRoot)/scripts/mac-export-history.sh")
            case "Extensiones navegador": browserExtManagerView
            case "Gestor de discos": disksView
            case "Visor de logs": logsView
            case "Perfil de rendimiento": performanceView
            case "Batería": batteryView
            case "Programador de tareas": schedulerView
            case "Procesos / Apps pesadas": heavyAppsView
            case "Optimizar": optimizeView
            case "Térmico": simpleView(title: "Monitor térmico", cmd: "\(macRoot)/scripts/mac-thermal.sh")
            case "Procesos": simpleView(title: "Procesos por memoria", cmd: "ps aux -m | head -15")
            case "Documentos": simpleView(title: "Índice de documentos", cmd: "cat \(macRoot)/docs/INDEX.md")
            default: dashboardView
            }
        }
    }

    // MARK: Configuración
    @State private var cfgPaths: [String] = []
    @State private var cfgSelected: Set<String> = []
    @State private var cfgAvailable: [String] = []
    @State private var cfgTheme = "system"
    @State private var cfgInterval = "10"
    @State private var cfgSound = true
    @State private var cfgNewPath = ""
    var configView: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Configuración").font(.largeTitle.bold())
            Text("Discos mostrados, tema, intervalo y alertas. Afecta al widget y a Pro.").font(.subheadline).foregroundColor(.secondary)
            HStack {
                Picker("Tema", selection: $cfgTheme) { Text("Sistema").tag("system"); Text("Claro").tag("light"); Text("Oscuro").tag("dark") }.frame(width: 230)
                Picker("Intervalo", selection: $cfgInterval) { Text("5 s").tag("5"); Text("10 s").tag("10"); Text("30 s").tag("30") }.frame(width: 180)
                Toggle("Sonido", isOn: $cfgSound)
            }
            Text("Discos a mostrar").font(.headline)
            ScrollView {
                VStack(alignment: .leading, spacing: 6) {
                    ForEach(cfgAvailable, id: \.self) { p in
                        HStack {
                            Image(systemName: cfgSelected.contains(p) ? "checkmark.circle.fill" : "circle").foregroundColor(cfgSelected.contains(p) ? .accentColor : .secondary)
                            Text(p).font(.system(.caption, design: .monospaced))
                            Spacer()
                        }.contentShape(Rectangle()).onTapGesture {
                            if cfgSelected.contains(p) { cfgSelected.remove(p) } else { cfgSelected.insert(p) }
                        }
                    }
                }
            }.frame(height: 150)
            HStack {
                TextField("/ruta/personalizada", text: $cfgNewPath).textFieldStyle(.roundedBorder)
                Button("Añadir") {
                    let p = cfgNewPath.trimmingCharacters(in: .whitespaces)
                    if !p.isEmpty, FileManager.default.fileExists(atPath: p) {
                        if !cfgAvailable.contains(p) { cfgAvailable.append(p) }
                        cfgSelected.insert(p); cfgNewPath = ""
                    }
                }
                Spacer()
                Button("Guardar") { saveConfig() }.buttonStyle(.borderedProminent)
                Button("Abrir carpeta config") { NSWorkspace.shared.open(URL(fileURLWithPath: "\(macRoot)/config")) }
            }
            Text(output).font(.system(.caption, design: .monospaced)).frame(maxHeight: 80)
        }.padding(24).onAppear { loadConfig() }
    }
    func loadConfig() {
        let root = "\(macRoot)/config/"
        cfgPaths = (try? String(contentsOfFile: root + "widget-disks.txt", encoding: .utf8))?.split(separator: "\n").map(String.init) ?? []
        cfgSelected = Set(cfgPaths)
        let vols = runCmd("df -H | grep '^/dev/' | awk '{print $9}'").split(separator: "\n").map(String.init)
        cfgAvailable = Array(Set(cfgPaths + vols)).sorted()
        cfgTheme = (try? String(contentsOfFile: root + "widget-theme.txt", encoding: .utf8))?.trimmingCharacters(in: .whitespacesAndNewlines) ?? "system"
        cfgInterval = (try? String(contentsOfFile: root + "widget-interval.txt", encoding: .utf8))?.trimmingCharacters(in: .whitespacesAndNewlines) ?? "10"
        cfgSound = (try? String(contentsOfFile: root + "alert-sound.txt", encoding: .utf8))?.trimmingCharacters(in: .whitespacesAndNewlines) != "off"
    }
    func saveConfig() {
        let root = "\(macRoot)/config/"
        try? (cfgSelected.sorted().joined(separator: "\n") + "\n").write(toFile: root + "widget-disks.txt", atomically: true, encoding: .utf8)
        try? cfgTheme.write(toFile: root + "widget-theme.txt", atomically: true, encoding: .utf8)
        try? cfgInterval.write(toFile: root + "widget-interval.txt", atomically: true, encoding: .utf8)
        try? (cfgSound ? "on" : "off").write(toFile: root + "alert-sound.txt", atomically: true, encoding: .utf8)
        output = "Configuración guardada. Reinicia el widget para aplicar el tema."
        notify("Configuración guardada")
    }

    // MARK: Dashboard
    var dashboardView: some View { DashboardPanel() }

    // MARK: Uninstaller
    var uninstallerView: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Desinstalador completo").font(.largeTitle.bold())
            Text("Elimina la app y todos sus restos en ~/Library.").font(.subheadline).foregroundColor(.secondary)
            HStack {
                Picker("Aplicación", selection: $selectedApp) {
                    ForEach(apps.isEmpty ? ["(cargando…)"] : apps, id: \.self) { Text($0) }
                }.frame(maxWidth: 420)
                Button("Cargar") { apps = listApps() }
                Button("Desinstalar") {
                    guard !selectedApp.isEmpty, !selectedApp.hasPrefix("(") else { return }
                    notify("Desinstalando \(selectedApp)…")
                    output = runCmd("\(macRoot)/scripts/mac-app-uninstaller.sh \(quote(selectedApp)) --yes")
                    apps = listApps()
                }.buttonStyle(.borderedProminent).tint(.red)
            }
            ScrollView {
                Text(output.isEmpty ? "Selecciona una app y pulsa Desinstalar." : output)
                    .font(.system(.body, design: .monospaced)).frame(maxWidth: .infinity, alignment: .topLeading).padding()
                    .background(Color(nsColor: .textBackgroundColor)).cornerRadius(8)
            }
        }.padding(24).onAppear { if apps.isEmpty { apps = listApps() } }
    }
    func listApps() -> [String] {
        runCmd("ls /Applications | grep '\\.app$' | sed 's/\\.app$//'").split(separator: "\n").map(String.init).sorted()
    }
    func quote(_ s: String) -> String { "'" + s.replacingOccurrences(of: "'", with: "'\\''") + "'" }

    // MARK: Realtime network monitor
    struct NetSample { let time: String; let latency: String; let ip: String; let conns: String }
    @State private var netSamples: [NetSample] = []
    @State private var netTimer: Timer?
    var networkMonitorView: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Monitor de red en tiempo real").font(.largeTitle.bold())
            HStack {
                Button("Iniciar") { startNet() }.buttonStyle(.borderedProminent)
                Button("Parar") { netTimer?.invalidate(); netTimer = nil }
                Button("Análisis completo") { output = runCmd("\(macRoot)/scripts/mac-network.sh") }
                Button("Abrir Terminal") { openTerminal("\(macRoot)/scripts/mac-network.sh") }
            }
            if netSamples.isEmpty {
                Text("Pulsa 'Iniciar' para muestrear latencia, IP y conexiones cada 5 s.").foregroundColor(.secondary)
            } else {
                ScrollView {
                    VStack(alignment: .leading, spacing: 6) {
                        ForEach(netSamples.suffix(20), id: \.time) { s in
                            HStack {
                                Text(s.time).frame(width: 70, alignment: .leading)
                                Text("Ping: \(s.latency)").frame(width: 110)
                                Text("IP: \(s.ip)").frame(width: 140)
                                Text("Conexiones: \(s.conns)")
                            }.font(.system(.body, design: .monospaced))
                        }
                    }
                }
            }
            ScrollView {
                Text(output.isEmpty ? "" : output).font(.system(.caption, design: .monospaced))
                    .frame(maxWidth: .infinity, alignment: .topLeading).padding()
                    .background(Color(nsColor: .textBackgroundColor)).cornerRadius(8)
            }.frame(maxHeight: 260)
        }.padding(24)
        .onDisappear { netTimer?.invalidate(); netTimer = nil }
    }
    func startNet() {
        sampleNet()
        netTimer = Timer.scheduledTimer(withTimeInterval: 5, repeats: true) { _ in sampleNet() }
    }
    func sampleNet() {
        let t = DateFormatter(); t.dateFormat = "HH:mm:ss"
        let ping = runCmd("ping -c 1 -t 2 1.1.1.1 2>/dev/null | awk -F'time=' '/time=/{print $2}' | awk '{print $1}'").trimmingCharacters(in: .whitespacesAndNewlines)
        let ip = runCmd("ipconfig getifaddr en0 2>/dev/null").trimmingCharacters(in: .whitespacesAndNewlines)
        let conns = runCmd("netstat -an -p tcp 2>/dev/null | grep -c ESTABLISHED").trimmingCharacters(in: .whitespacesAndNewlines)
        netSamples.append(NetSample(time: t.string(from: Date()), latency: ping.isEmpty ? "—" : ping, ip: ip.isEmpty ? "—" : ip, conns: conns))
        if netSamples.count > 60 { netSamples.removeFirst(netSamples.count - 60) }
    }

    // MARK: Login manager (visual toggles)
    struct Agent: Identifiable { let id = UUID(); let name: String; let path: String; let system: Bool; var enabled: Bool }
    @State private var agents: [Agent] = []
    var loginManagerView: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Gestor de ítems de inicio").font(.largeTitle.bold())
            Text("Activa/desactiva agents de terceros. Los de sistema requieren contraseña.").font(.subheadline).foregroundColor(.secondary)
            HStack {
                Button("Cargar agents") { loadAgents() }.buttonStyle(.borderedProminent)
                Button("Ver todos") { output = runCmd("\(macRoot)/scripts/mac-login-items.sh") }
            }
            ScrollView {
                VStack(spacing: 8) {
                    ForEach(Array(agents.enumerated()), id: \.element.id) { idx, a in
                        HStack {
                            Image(systemName: a.enabled ? "checkmark.circle.fill" : "xmark.circle.fill")
                                .foregroundColor(a.enabled ? .green : .red)
                            VStack(alignment: .leading) {
                                Text(a.name).font(.system(.body, design: .monospaced))
                                Text(a.system ? "Sistema" : "Usuario").font(.caption).foregroundColor(.secondary)
                            }
                            Spacer()
                            Toggle("", isOn: Binding(
                                get: { agents[idx].enabled },
                                set: { new in toggleAgent(agent: agents[idx], enable: new); agents[idx].enabled = new }
                            )).labelsHidden()
                        }.padding(8).background(Color(nsColor: .controlBackgroundColor)).cornerRadius(8)
                    }
                }
            }
            Text(output).font(.system(.caption, design: .monospaced)).frame(maxHeight: 120)
        }.padding(24).onAppear { if agents.isEmpty { loadAgents() } }
    }
    func loadAgents() {
        agents = []
        let userDir = "\(NSHomeDirectory())/Library/LaunchAgents"
        let sysDir = "/Library/LaunchAgents"
        let names = runCmd("ls \(userDir) \(sysDir) 2>/dev/null | grep -v '^com.apple' | grep '\\.plist$'").split(separator: "\n").map(String.init)
        for n in names {
            let up = userDir + "/" + n
            let sp = sysDir + "/" + n
            let path = FileManager.default.fileExists(atPath: up) ? up : sp
            let loaded = runCmd("launchctl list | grep -c \"$(basename \(path) .plist)\"").trimmingCharacters(in: .whitespacesAndNewlines) != "0"
            agents.append(Agent(name: n, path: path, system: path == sp, enabled: loaded))
        }
    }
    func toggleAgent(agent: Agent, enable: Bool) {
        if agent.system {
            let cmd = "\(enable ? "sudo launchctl load" : "sudo launchctl unload") \(quote(agent.path))"
            output = runCmd(cmd)
        } else {
            let cmd = "launchctl \(enable ? "load" : "unload") \(quote(agent.path))"
            output = runCmd(cmd)
        }
        notify("\(agent.name) \(enable ? "activado" : "desactivado")")
    }

    // MARK: Reports viewer with chart
    @State private var reportFiles: [String] = []
    @State private var reportContent: String = ""
    @State private var selectedReport: String = ""
    var reportsView: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Visor de reportes").font(.largeTitle.bold())
            HStack {
                Picker("Reporte", selection: $selectedReport) {
                    ForEach(reportFiles.isEmpty ? ["(ninguno)"] : reportFiles, id: \.self) { Text($0) }
                }.frame(maxWidth: 420)
                Button("Cargar") { loadReports() }
                Button("Generar nuevo") { output = runCmd("\(macRoot)/scripts/mac-optimizer-agent.sh audit"); loadReports() }.buttonStyle(.borderedProminent)
            }
            if !reportFiles.isEmpty {
                let data = diskChartData(from: reportContent)
                VStack(alignment: .leading) {
                    Text("Uso de disco (top carpetas)").font(.headline)
                    ForEach(data, id: \.name) { row in
                        HStack {
                            Text(row.name).frame(width: 190, alignment: .leading).font(.system(.caption, design: .monospaced))
                            GeometryReader { g in
                                Rectangle().fill(Color.blue.opacity(0.7))
                                    .frame(width: g.size.width * CGFloat(row.pct / 100), height: 18).cornerRadius(4)
                            }
                            Text("\(Int(row.pct))%").frame(width: 44)
                        }
                    }
                }
            }
            ScrollView {
                Text(reportContent.isEmpty ? "Selecciona un reporte para verlo." : reportContent)
                    .font(.system(.caption, design: .monospaced)).frame(maxWidth: .infinity, alignment: .topLeading).padding()
                    .background(Color(nsColor: .textBackgroundColor)).cornerRadius(8)
            }
        }.padding(24).onAppear { if reportFiles.isEmpty { loadReports() } }
    }
    struct ChartRow { let name: String; let pct: Double }
    func loadReports() {
        let raw = runCmd("ls -t \(macRoot)/reports/*.md 2>/dev/null")
        reportFiles = raw.split(separator: "\n").map(String.init)
        if let first = reportFiles.first { selectedReport = first; reportContent = runCmd("cat \(quote(first))") }
    }
    func diskChartData(from text: String) -> [ChartRow] {
        var rows: [ChartRow] = []
        for line in text.split(separator: "\n") {
            let s = String(line)
            if s.contains("\(NSHomeDirectory())/") && s.hasSuffix("G") {
                let parts = s.split(separator: "\t")
                if parts.count >= 2, let val = Double(parts[0].replacingOccurrences(of: ",", with: ".").replacingOccurrences(of: "G", with: "")) {
                    let name = (parts[1] as NSString).lastPathComponent
                    rows.append(ChartRow(name: name, pct: val * 8))
                    if rows.count >= 6 { break }
                }
            }
        }
        return rows
    }

    // MARK: Generic views
    func simpleView(title: String, cmd: String) -> some View {
        OutputPanel(title: title, cmd: cmd, icon: "play.circle")
    }
    func fileView(title: String, cmd: String, path: String) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title).font(.largeTitle.bold())
            HStack {
                Button("Generar auditoría") { output = runCmd(cmd) }.buttonStyle(.borderedProminent)
                Button("Abrir carpeta") { NSWorkspace.shared.open(URL(fileURLWithPath: path)) }
            }
            ScrollView {
                Text(output.isEmpty ? "Se generará un reporte en \(path)." : output)
                    .font(.system(.body, design: .monospaced)).frame(maxWidth: .infinity, alignment: .topLeading).padding()
                    .background(Color(nsColor: .textBackgroundColor)).cornerRadius(8)
            }
        }.padding(24)
    }
    struct ExtRow: Identifiable { let id = UUID(); let extID: String; let name: String; let browser: String; var active: Bool }
    @State private var extRows: [ExtRow] = []
    @State private var extBrowser = "chrome"
    var browserExtManagerView: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Gestor de extensiones").font(.largeTitle.bold())
            HStack {
                Picker("Navegador", selection: $extBrowser) { Text("Chrome").tag("chrome"); Text("Brave").tag("brave") }.frame(width: 180)
                Button("Cargar") { loadExts() }.buttonStyle(.borderedProminent)
                Button("Ver Firefox/Safari") { output = runCmd("\(macRoot)/scripts/mac-browser-extensions.sh") }
            }
            ScrollView {
                VStack(spacing: 6) {
                    ForEach(Array(extRows.enumerated()), id: \.element.id) { idx, e in
                        HStack {
                            Image(systemName: e.active ? "checkmark.circle.fill" : "xmark.circle.fill")
                                .foregroundColor(e.active ? .green : .red)
                            VStack(alignment: .leading) { Text(e.name).font(.system(.caption, weight: .medium)).lineLimit(1); Text(e.extID).font(.system(.caption2, design: .monospaced)).foregroundColor(.secondary).lineLimit(1) }
                            Spacer()
                            Button(e.active ? "Desactivar" : "Activar") {
                                let a = e.active ? "disable" : "enable"
                                output = runCmd("\(macRoot)/scripts/mac-browser-ext-toggle.sh \(a) \(extBrowser) \(quote(e.extID))")
                                extRows[idx].active.toggle()
                            }.buttonStyle(.bordered).tint(e.active ? .red : .green)
                        }.padding(6).background(Color(nsColor: .controlBackgroundColor)).cornerRadius(6)
                    }
                }
            }
            ScrollView { Text(output).font(.system(.caption, design: .monospaced)) }.frame(maxHeight: 100)
        }.padding(24).onAppear { loadExts() }
    }
    func loadExts() {
        let raw = runCmd("\(macRoot)/scripts/mac-browser-ext-toggle.sh list \(extBrowser)")
        extRows = raw.split(separator: "\n").compactMap { l in
            let p = String(l).split(separator: "|")
            if p.count >= 3 { return ExtRow(extID: String(p[2]), name: String(p[1]), browser: extBrowser, active: p[0] == "ACTIVA") }
            return nil
        }
    }

    var disksView: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Gestor de discos").font(.largeTitle.bold())
            HStack {
                Button("Listar") { output = runCmd("\(macRoot)/scripts/mac-disks.sh list") }.buttonStyle(.borderedProminent)
                Button("Montar") { output = runCmd("\(macRoot)/scripts/mac-disks.sh mount") }
                Button("Desmontar") { output = runCmd("\(macRoot)/scripts/mac-disks.sh unmount") }
                Button("Expulsar") { output = runCmd("\(macRoot)/scripts/mac-disks.sh eject") }
            }
            ScrollView {
                Text(output.isEmpty ? "Pulsa 'Listar' para ver los volúmenes." : output)
                    .font(.system(.body, design: .monospaced)).frame(maxWidth: .infinity, alignment: .topLeading).padding()
                    .background(Color(nsColor: .textBackgroundColor)).cornerRadius(8)
            }
        }.padding(24).onAppear { output = runCmd("\(macRoot)/scripts/mac-disks.sh list") }
    }

    var logsView: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Visor de logs").font(.largeTitle.bold())
            HStack {
                Button("Actualizar") { output = runCmd("\(macRoot)/scripts/mac-logs.sh 40") }
                    .buttonStyle(.borderedProminent)
                Button("Abrir carpeta logs") { NSWorkspace.shared.open(URL(fileURLWithPath: "\(macRoot)/logs")) }
            }
            ScrollView {
                Text(output.isEmpty ? "Últimas entradas de todos los logs de MacOptimizer." : output)
                    .font(.system(.caption, design: .monospaced)).frame(maxWidth: .infinity, alignment: .topLeading).padding()
                    .background(Color(nsColor: .textBackgroundColor)).cornerRadius(8)
            }
        }.padding(24).onAppear { output = runCmd("\(macRoot)/scripts/mac-logs.sh 40") }
    }

    var performanceView: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Perfil de rendimiento").font(.largeTitle.bold())
            Text("Ahorro reduce el consumo; Máximo desactiva el modo de bajo consumo.").font(.subheadline).foregroundColor(.secondary)
            HStack {
                Button("Estado") { output = runCmd("\(macRoot)/scripts/mac-performance-profile.sh status") }
                Button("Modo ahorro") { output = runCmd("\(macRoot)/scripts/mac-performance-profile.sh ahorro"); notify("Modo ahorro activado") }.tint(.orange)
                Button("Modo máximo") { output = runCmd("\(macRoot)/scripts/mac-performance-profile.sh maximo"); notify("Modo máximo activado") }
                    .buttonStyle(.borderedProminent).tint(.green)
            }
            ScrollView {
                Text(output.isEmpty ? "Pulsa 'Estado' para ver el perfil actual." : output)
                    .font(.system(.body, design: .monospaced)).frame(maxWidth: .infinity, alignment: .topLeading).padding()
                    .background(Color(nsColor: .textBackgroundColor)).cornerRadius(8)
            }
        }.padding(24).onAppear { output = runCmd("\(macRoot)/scripts/mac-performance-profile.sh status") }
    }

    var batteryView: some View { BatteryPanel() }

    struct TaskRow: Identifiable { let id = UUID(); let name: String; var active: Bool; let freq: String }
    @State private var tasks: [TaskRow] = []
    var schedulerView: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Programador de tareas").font(.largeTitle.bold())
            Text("Activa o desactiva las automatizaciones de MacOptimizer (launchd).").font(.subheadline).foregroundColor(.secondary)
            HStack { Button("Actualizar") { loadTasks() }.buttonStyle(.borderedProminent) }
            ScrollView {
                VStack(spacing: 8) {
                    ForEach(Array(tasks.enumerated()), id: \.element.id) { idx, t in
                        HStack {
                            Image(systemName: t.active ? "checkmark.circle.fill" : "xmark.circle.fill").foregroundColor(t.active ? .green : .red)
                            VStack(alignment: .leading) { Text(t.name).font(.headline); Text(t.freq).font(.caption).foregroundColor(.secondary) }
                            Spacer()
                            Button("Ejecutar ahora") { output = runCmd("\(macRoot)/scripts/mac-schedule.sh run \(t.name)") }
                            Toggle("", isOn: Binding(get: { tasks[idx].active }, set: { v in
                                output = runCmd("\(macRoot)/scripts/mac-schedule.sh \(v ? "enable" : "disable") \(t.name)")
                                tasks[idx].active = v
                            })).labelsHidden()
                        }.padding(8).background(Color(nsColor: .controlBackgroundColor)).cornerRadius(8)
                    }
                }
            }
            ScrollView { Text(output).font(.system(.caption, design: .monospaced)) }.frame(maxHeight: 100)
        }.padding(24).onAppear { loadTasks() }
    }
    func loadTasks() {
        let raw = runCmd("\(macRoot)/scripts/mac-schedule.sh list")
        let freqs = ["health": "Cada 24 horas", "audit": "Cada 7 días", "monthly": "Día 1, 10:00 (limpieza total)"]
        tasks = raw.split(separator: "\n").compactMap { l in
            let p = String(l).split(separator: " ", maxSplits: 1, omittingEmptySubsequences: true)
            if p.count >= 2, freqs[String(p[1])] != nil {
                let name = String(p[1])
                return TaskRow(name: name, active: p[0] == "ACTIVA", freq: freqs[name]!)
            }
            return nil
        }
    }

    var tempFilesView: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Archivos temporales y basura").font(.largeTitle.bold())
            Text("Detecta .tmp, .temp, .swp, .DS_Store, Thumbs.db y muestra xattr de cuarentena.").font(.subheadline).foregroundColor(.secondary)
            HStack {
                Button("Listar") { output = runCmd("\(macRoot)/scripts/mac-temp-files.sh list") }
                    .buttonStyle(.borderedProminent)
                Button("Limpiar") { output = runCmd("\(macRoot)/scripts/mac-temp-files.sh clean"); notify("Temporales limpiados") }
                    .tint(.red)
            }
            ScrollView {
                Text(output.isEmpty ? "Pulsa 'Listar' para ver los archivos temporales." : output)
                    .font(.system(.body, design: .monospaced)).frame(maxWidth: .infinity, alignment: .topLeading).padding()
                    .background(Color(nsColor: .textBackgroundColor)).cornerRadius(8)
            }
        }.padding(24)
    }

    struct HeavyProc: Identifiable { let id = UUID(); let pid: String; let mem: String; let name: String }
    @State private var heavyProcs: [HeavyProc] = []
    var heavyAppsView: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Apps y procesos pesados").font(.largeTitle.bold())
            Text("Los 12 procesos que más RAM usan. Pulsa 'Cerrar' para terminar un proceso ( cuidado con apps en uso).").font(.subheadline).foregroundColor(.secondary)
            HStack {
                Button("Actualizar") { loadHeavy() }.buttonStyle(.borderedProminent)
                Button("Abrir Monitor de Actividad") { NSWorkspace.shared.open(URL(fileURLWithPath: "/System/Applications/Utilities/Activity Monitor.app")) }
            }
            ScrollView {
                VStack(spacing: 6) {
                    ForEach(heavyProcs) { p in
                        HStack {
                            Text(p.pid).frame(width: 60, alignment: .leading).font(.system(.caption, design: .monospaced))
                            Text(p.mem).frame(width: 60).font(.system(.caption, design: .monospaced))
                            Text(p.name).font(.system(.caption, design: .monospaced)).lineLimit(1)
                            Spacer()
                            Button("Cerrar") {
                                output = runCmd("kill \(p.pid) 2>&1 || sudo kill \(p.pid) 2>&1")
                                loadHeavy()
                            }.buttonStyle(.bordered).tint(.red)
                        }.padding(6).background(Color(nsColor: .controlBackgroundColor)).cornerRadius(6)
                    }
                }
            }
            ScrollView { Text(output).font(.system(.caption, design: .monospaced)) }.frame(maxHeight: 100)
        }.padding(24).onAppear { loadHeavy() }
    }
    func loadHeavy() {
        let raw = runCmd("\(macRoot)/scripts/mac-heavy.sh")
        heavyProcs = raw.split(separator: "\n").compactMap { line in
            let p = String(line).split(separator: "|")
            if p.count >= 3 { return HeavyProc(pid: String(p[0]), mem: String(p[1]), name: String(p[2])) }
            return nil
        }
    }

    @State private var unusedApps: [String] = []
    @State private var selectedUnused: String = ""
    var unusedAppsView: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Apps sin usar").font(.largeTitle.bold())
            Text("Según última apertura registrada por Spotlight. Puedes desinstalarlas desde aquí (borra también sus restos).").font(.subheadline).foregroundColor(.secondary)
            HStack {
                Picker("App", selection: $selectedUnused) {
                    ForEach(unusedApps.isEmpty ? ["(cargando…)"] : unusedApps, id: \.self) { Text($0) }
                }.frame(maxWidth: 420)
                Button("Cargar") { loadUnused() }
                Button("Desinstalar") {
                    guard !selectedUnused.isEmpty, !selectedUnused.hasPrefix("(") else { return }
                    notify("Desinstalando \(selectedUnused)…")
                    output = runCmd("\(macRoot)/scripts/mac-app-uninstaller.sh \(quote(selectedUnused)) --yes")
                    loadUnused()
                }.buttonStyle(.borderedProminent).tint(.red)
            }
            ScrollView {
                Text(output.isEmpty ? "Selecciona una app y pulsa Desinstalar." : output)
                    .font(.system(.body, design: .monospaced)).frame(maxWidth: .infinity, alignment: .topLeading).padding()
                    .background(Color(nsColor: .textBackgroundColor)).cornerRadius(8)
            }
        }.padding(24).onAppear { if unusedApps.isEmpty { loadUnused() } }
    }
    func loadUnused() {
        let raw = runCmd("\(macRoot)/scripts/mac-unused-apps.sh 90")
        unusedApps = raw.split(separator: "\n").dropFirst(2).compactMap { line in
            let parts = line.split(separator: " ", maxSplits: 1, omittingEmptySubsequences: true)
            return parts.count > 1 ? String(parts[1]).trimmingCharacters(in: .whitespaces) : nil
        }
    }

    var ramHistoryView: some View { HistoryPanel(kind: "ram") }
    var historyView: some View { HistoryPanel(kind: "disk") }

    var exportPdfView: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Exportar informe a PDF").font(.largeTitle.bold())
            Text("Genera un PDF con hardware, discos (GB), memoria, procesos y salud del equipo en el Escritorio.").font(.subheadline).foregroundColor(.secondary)
            HStack {
                Button("Generar y abrir PDF") {
                    output = runCmd("\(macRoot)/scripts/mac-export-report.sh")
                    notify("Informe PDF generado")
                }.buttonStyle(.borderedProminent)
                Button("Ver carpeta") { NSWorkspace.shared.open(URL(fileURLWithPath: "\(NSHomeDirectory())/Desktop")) }
            }
            ScrollView {
                Text(output.isEmpty ? "Pulsa 'Generar y abrir PDF'." : output)
                    .font(.system(.body, design: .monospaced)).frame(maxWidth: .infinity, alignment: .topLeading).padding()
                    .background(Color(nsColor: .textBackgroundColor)).cornerRadius(8)
            }
        }.padding(24)
    }
    var optimizeView: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Optimización").font(.largeTitle.bold())
            HStack {
                Button("Simular") { output = runCmd("\(macRoot)/scripts/mac-optimizer-agent.sh optimize --dry-run") }
                Button("Ejecutar") { output = runCmd("\(macRoot)/scripts/mac-optimizer-agent.sh optimize"); notify("Optimización ejecutada") }.buttonStyle(.borderedProminent)
                Button("Ver en Terminal") { openTerminal("\(macRoot)/scripts/mac-optimizer-agent.sh optimize") }
            }
            ScrollView {
                Text(output.isEmpty ? "Revisa primero la simulación." : output)
                    .font(.system(.body, design: .monospaced)).frame(maxWidth: .infinity, alignment: .topLeading).padding()
                    .background(Color(nsColor: .textBackgroundColor)).cornerRadius(8)
            }
        }.padding(24)
    }
}

struct HistoryPanel: View {
    let kind: String
    @State private var values: [Double] = []
    @State private var loading = true
    @State private var csv = ""
    var body: some View {
        ZStack {
            VStack(alignment: .leading, spacing: 12) {
                HStack { Image(systemName: kind == "ram" ? "chart.line.uptrend.xyaxis" : "chart.xyaxis.line").font(.title2).foregroundColor(kind == "ram" ? .green : .blue)
                    Text(kind == "ram" ? "Historial de RAM disponible" : "Historial de espacio libre").font(.largeTitle.bold()) }
                Text(kind == "ram" ? "GB disponibles en cada revisión diaria." : "% libre en cada revisión diaria.").font(.subheadline).foregroundColor(.secondary)
                HStack { Button(action: load) { Label("Actualizar", systemImage: "arrow.clockwise") }.buttonStyle(.borderedProminent).disabled(loading) }
                if values.count < 2 {
                    Text("Muestras: \(values.count). Se acumulan con las revisiones diarias.").foregroundColor(.secondary)
                } else {
                    VStack {
                        HStack(alignment: .bottom, spacing: 2) {
                            ForEach(Array(values.enumerated()), id: \.offset) { i, v in
                                VStack {
                                    Text(kind == "ram" ? String(format: "%.1f", v) : "\(Int(v))%")
                                        .font(.system(size: 8)).rotationEffect(.degrees(-60)).frame(height: 34)
                                    Rectangle().fill(kind == "ram" ? Color.green : Color.blue)
                                        .frame(width: max(4, 340/CGFloat(values.count) - 3), height: max(4, CGFloat(v / (kind == "ram" ? 8 : 100)) * 150))
                                        .cornerRadius(2)
                                }
                            }
                        }
                        Text(kind == "ram" ? "GB disponibles por muestra" : "% libre por muestra").font(.caption).foregroundColor(.secondary)
                    }.frame(height: 230).padding().background(Color(nsColor: .controlBackgroundColor)).cornerRadius(12)
                }
                ScrollView { Text(csv).font(.system(.caption, design: .monospaced)).frame(maxWidth: .infinity, alignment: .topLeading).padding().background(Color(nsColor: .textBackgroundColor)).cornerRadius(8) }.frame(maxHeight: 140)
            }.padding(24)
            if loading { ProgressView("Cargando histórico…").padding(20).background(.regularMaterial, in: RoundedRectangle(cornerRadius: 12)) }
        }.onAppear { load() }
    }
    func load() {
        loading = true
        DispatchQueue.global(qos: .userInitiated).async {
            let file = kind == "ram" ? "ram-history.csv" : "disk-history.csv"
            let raw = runCmd("cut -d, -f2 \(macRoot)/reports/\(file) 2>/dev/null")
            let vals = raw.split(separator: "\n").compactMap { Double($0.trimmingCharacters(in: .whitespaces)) }
            let c = runCmd("tail -20 \(macRoot)/reports/\(file) 2>/dev/null")
            DispatchQueue.main.async { values = vals; csv = c; loading = false }
        }
    }
}

struct DuplicatePanel: View {
    struct Dup: Identifiable { let id = UUID(); let mb: Int; let paths: [String] }
    @State private var dups: [Dup] = []
    @State private var busy = false
    @State private var selected: String = ""
    @State private var message = ""
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack { Image(systemName: "doc.on.doc.fill").font(.title2).foregroundColor(.accentColor); Text("Buscador de duplicados").font(.largeTitle.bold()) }
            HStack {
                Button(action: load) { Label("Buscar", systemImage: "magnifyingglass") }.buttonStyle(.borderedProminent).disabled(busy)
                Button(action: openSelected) { Label("Abrir", systemImage: "folder") }.disabled(selected.isEmpty)
                Button(action: deleteSelected) { Label("Borrar seleccionado", systemImage: "trash") }.tint(.red).disabled(selected.isEmpty)
                if busy { ProgressView().controlSize(.small); Text("Buscando…").font(.caption) }
            }
            if dups.isEmpty && !busy { Text("Pulsa 'Buscar' para analizar duplicados.").foregroundColor(.secondary) }
            ScrollView {
                VStack(alignment: .leading, spacing: 8) {
                    ForEach(dups) { d in
                        VStack(alignment: .leading, spacing: 4) {
                            Text("\(d.mb) MB · \(d.paths.count) copias").font(.headline)
                            ForEach(d.paths, id: \.self) { p in
                                HStack {
                                    Image(systemName: selected == p ? "checkmark.circle.fill" : "circle").foregroundColor(selected == p ? .accentColor : .secondary)
                                    Text((p as NSString).lastPathComponent).font(.system(.caption, design: .monospaced)).lineLimit(1)
                                    Spacer()
                                    Text(p).font(.system(.caption2, design: .monospaced)).foregroundColor(.secondary).lineLimit(1)
                                }.contentShape(Rectangle()).onTapGesture { selected = p }
                            }
                        }.padding(8).background(Color(nsColor: .controlBackgroundColor)).cornerRadius(8)
                    }
                }
            }
            Text(message).font(.caption).foregroundColor(.secondary)
        }.padding(24).onAppear { load() }
    }
    func load() {
        busy = true; message = ""
        DispatchQueue.global(qos: .userInitiated).async {
            let raw = runCmd("\(macRoot)/scripts/mac-duplicates.sh")
            var list: [Dup] = []
            for line in raw.split(separator: "\n") {
                let p = String(line).split(separator: "|")
                if p.count >= 3, p[0] == "DUP" { list.append(Dup(mb: Int(p[1]) ?? 0, paths: Array(p.dropFirst(2)).map(String.init))) }
            }
            DispatchQueue.main.async { dups = list; busy = false }
        }
    }
    func openSelected() {
        let parent = (selected as NSString).deletingLastPathComponent
        NSWorkspace.shared.open(URL(fileURLWithPath: parent))
    }
    func deleteSelected() {
        guard !selected.isEmpty else { return }
        let r = runCmd("rm -f \"\(selected)\"")
        message = r.isEmpty ? "Eliminado: \(selected)" : r
        selected = ""; load()
    }
}

struct LanguagePanel: View {
    @State private var output = ""
    @State private var busy = false
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack { Image(systemName: "globe.badge.chevron.backward").font(.title2).foregroundColor(.accentColor); Text("Limpiar idiomas de apps").font(.largeTitle.bold()) }
            Text("Mantiene español, inglés y Base. El resto se puede eliminar.").font(.subheadline).foregroundColor(.secondary)
            HStack {
                Button(action: { run("list") }) { Label("Listar", systemImage: "list.bullet") }.buttonStyle(.borderedProminent).disabled(busy)
                Button(action: { run("clean") }) { Label("Ejecutar limpieza", systemImage: "trash") }.tint(.red).disabled(busy)
                if busy { ProgressView().controlSize(.small); Text("Trabajando…").font(.caption) }
            }
            ZStack {
                ScrollView { Text(output.isEmpty ? "Pulsa 'Listar' para ver los idiomas." : output).font(.system(.body, design: .monospaced)).frame(maxWidth: .infinity, alignment: .topLeading).padding().background(Color(nsColor: .textBackgroundColor)).cornerRadius(8) }
                if busy { ProgressView("Calculando…").padding().background(.regularMaterial, in: RoundedRectangle(cornerRadius: 10)) }
            }
        }.padding(24).onAppear { run("list") }
    }
    func run(_ mode: String) {
        busy = true
        DispatchQueue.global(qos: .userInitiated).async {
            let r = runCmd("\(macRoot)/scripts/mac-language-clean.sh \(mode)")
            DispatchQueue.main.async { output = r; busy = false }
        }
    }
}

struct BatteryPanel: View {
    @State private var info = ""
    @State private var pct = "0"; @State private var cycles = "?"; @State private var source = ""
    @State private var loading = true
    var body: some View {
        ZStack {
            VStack(alignment: .leading, spacing: 12) {
                HStack { Image(systemName: "battery.100.bolt").font(.title2).foregroundColor(.green); Text("Batería y salud").font(.largeTitle.bold()) }
                HStack(spacing: 24) {
                    ZStack {
                        Circle().stroke(Color.gray.opacity(0.2), lineWidth: 14)
                        Circle().trim(from: 0, to: CGFloat(min(max((Double(pct) ?? 0),0),100)/100))
                            .stroke(Color.green, style: StrokeStyle(lineWidth: 14, lineCap: .round)).rotationEffect(.degrees(-90))
                        Text("\(pct)%").font(.title.bold())
                    }.frame(width: 120, height: 120)
                    VStack(alignment: .leading) {
                        Text("Ciclos de carga: \(cycles)").font(.headline)
                        Text(source).font(.subheadline).foregroundColor(.secondary)
                    }
                }
                ScrollView { Text(info).font(.system(.body, design: .monospaced)).frame(maxWidth: .infinity, alignment: .topLeading).padding().background(Color(nsColor: .textBackgroundColor)).cornerRadius(8) }
            }.padding(24)
            if loading { ProgressView("Leyendo batería…").padding(20).background(.regularMaterial, in: RoundedRectangle(cornerRadius: 12)) }
        }.onAppear { load() }
    }
    func load() {
        loading = true
        DispatchQueue.global(qos: .userInitiated).async {
            let i = runCmd("\(macRoot)/scripts/mac-battery.sh")
            let p = runCmd("pmset -g batt | grep -o '[0-9]*%' | head -1 | tr -d '%'").trimmingCharacters(in: .whitespacesAndNewlines)
            let c = runCmd("system_profiler SPPowerDataType 2>/dev/null | grep -i 'Cycle Count' | awk '{print $3}'").trimmingCharacters(in: .whitespacesAndNewlines)
            let s = runCmd("pmset -g batt | head -1").trimmingCharacters(in: .whitespacesAndNewlines)
            DispatchQueue.main.async { info = i; pct = p; cycles = c; source = s; loading = false }
        }
    }
}

struct HardwareCard: View {
    let icon: String; let title: String; let value: String; let detail: String; let color: Color
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 6) {
                Image(systemName: icon).foregroundColor(color)
                Text(title).font(.caption).foregroundColor(.secondary)
            }
            Text(value).font(.system(size: 22, weight: .bold)).lineLimit(2).minimumScaleFactor(0.7)
            Text(detail).font(.caption).foregroundColor(.secondary).fixedSize(horizontal: false, vertical: true)
        }
        .padding(14).frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(nsColor: .controlBackgroundColor)).cornerRadius(12)
    }
}

struct HardwarePanel: View {
    @State private var loading = true
    @State private var chip = "Apple M2"
    @State private var coreDetail = ""
    @State private var ramValue = "—"
    @State private var ramDetail = ""
    @State private var gpu = "—"
    @State private var gpuDetail = ""
    @State private var display = "—"
    @State private var displayDetail = ""
    @State private var system = "—"
    @State private var systemDetail = ""
    @State private var intDisk = "—"
    @State private var intDiskDetail = ""
    @State private var extDisk = "—"
    @State private var extDiskDetail = ""

    var body: some View {
        ZStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    HStack(spacing: 10) {
                        Image(systemName: "laptopcomputer").font(.title2).foregroundColor(.accentColor)
                        Text("Mi equipo").font(.largeTitle.bold())
                        Spacer()
                        Button(action: load) { Label("Actualizar", systemImage: "arrow.clockwise") }.disabled(loading)
                        Button(action: copySummary) { Label("Copiar resumen", systemImage: "doc.on.doc") }
                    }
                    Text("Hardware, memoria y gráfica de este Mac. Valores de capacidad en GB decimales.").font(.subheadline).foregroundColor(.secondary)

                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 260), spacing: 14)], spacing: 14) {
                        HardwareCard(icon: "cpu", title: "Procesador", value: chip, detail: coreDetail, color: .blue)
                        HardwareCard(icon: "memorychip", title: "Memoria RAM", value: ramValue, detail: ramDetail, color: .orange)
                        HardwareCard(icon: "rectangle.3.group", title: "Tarjeta gráfica", value: gpu, detail: gpuDetail, color: .purple)
                        HardwareCard(icon: "display", title: "Pantalla", value: display, detail: displayDetail, color: .teal)
                        HardwareCard(icon: "internaldrive", title: "Disco interno", value: intDisk, detail: intDiskDetail, color: .green)
                        HardwareCard(icon: "externaldrive", title: "Disco externo", value: extDisk, detail: extDiskDetail, color: .indigo)
                        HardwareCard(icon: "desktopcomputer", title: "Sistema", value: system, detail: systemDetail, color: .gray)
                    }
                    Text("Memoria unificada: la RAM la comparten el procesador y la GPU; no hay VRAM independiente.").font(.caption2).foregroundColor(.secondary)
                }.padding(24)
            }
            if loading { ProgressView("Leyendo hardware…").padding(20).background(.regularMaterial, in: RoundedRectangle(cornerRadius: 12)) }
        }.onAppear { load() }
    }

    func field(_ text: String, _ key: String) -> String {
        for line in text.split(separator: "\n") {
            let s = line.trimmingCharacters(in: .whitespaces)
            if s.hasPrefix(key) {
                let parts = s.split(separator: ":", maxSplits: 1, omittingEmptySubsequences: false)
                if parts.count == 2 { return parts[1].trimmingCharacters(in: .whitespaces) }
            }
        }
        return ""
    }

    func load() {
        loading = true
        DispatchQueue.global(qos: .userInitiated).async {
            let c = runCmd("sysctl -n machdep.cpu.brand_string").trimmingCharacters(in: .whitespacesAndNewlines)
            let total = runCmd("sysctl -n hw.ncpu").trimmingCharacters(in: .whitespacesAndNewlines)
            let perf = runCmd("sysctl -n hw.perflevel0.physicalcpu").trimmingCharacters(in: .whitespacesAndNewlines)
            let eff = runCmd("sysctl -n hw.perflevel1.physicalcpu").trimmingCharacters(in: .whitespacesAndNewlines)
            let bytes = Double(runCmd("sysctl -n hw.memsize").trimmingCharacters(in: .whitespacesAndNewlines)) ?? 0
            let ramGB = String(format: "%.2f", bytes / 1_000_000_000).replacingOccurrences(of: ".", with: ",")
            let displays = runCmd("system_profiler SPDisplaysDataType 2>/dev/null")
            let gpuName = field(displays, "Chipset Model")
            let gpuCores = field(displays, "Total Number of Cores")
            let metal = field(displays, "Metal Support")
            let res = field(displays, "Resolution")
            let displayType = field(displays, "Display Type")
            let model = runCmd("sysctl -n hw.model").trimmingCharacters(in: .whitespacesAndNewlines)
            let macName = field(runCmd("system_profiler SPHardwareDataType 2>/dev/null"), "Model Name")
            let ver = runCmd("sw_vers -productVersion").trimmingCharacters(in: .whitespacesAndNewlines)
            let build = runCmd("sw_vers -buildVersion").trimmingCharacters(in: .whitespacesAndNewlines)
            let stats = diskStats()
            let internalDisk = stats.first(where: { $0.name.contains("Macintosh") || $0.name.localizedCaseInsensitiveContains("interno") })
            let externalDisk = stats.first(where: { $0.name.localizedCaseInsensitiveContains("externo") })
            DispatchQueue.main.async {
                chip = c.isEmpty ? "Apple Silicon" : c
                coreDetail = "\(total) núcleos" + (perf.isEmpty ? "" : " · \(perf) rendimiento + \(eff) eficiencia")
                ramValue = bytes > 0 ? "\(String(format: "%.0f", bytes / 1_073_741_824)) GB unificados" : "8 GB unificados"
                ramDetail = "\(ramGB) GB decimales · compartida con la GPU"
                gpu = gpuName.isEmpty ? "Apple GPU integrada" : gpuName
                gpuDetail = "\(gpuCores.isEmpty ? "8" : gpuCores) núcleos · \(metal.isEmpty ? "Metal" : metal)"
                display = res.isEmpty ? "Liquid Retina" : res
                displayDetail = displayType.localizedCaseInsensitiveContains("built-in") ? "Liquid Retina integrada" : (displayType.isEmpty ? "Pantalla integrada" : displayType)
                system = "macOS \(ver)"
                systemDetail = "\(macName.isEmpty ? model : macName) (\(model)) · build \(build)"
                intDisk = internalDisk != nil ? "\(internalDisk!.free) libres" : "—"
                intDiskDetail = internalDisk != nil ? "\(internalDisk!.name) · \(internalDisk!.pct)% usado" : "No detectado"
                extDisk = externalDisk != nil ? "\(externalDisk!.free) libres" : "No conectado"
                extDiskDetail = externalDisk != nil ? "\(externalDisk!.name) · \(externalDisk!.pct)% usado" : "Conecta el disco para verlo aquí"
                loading = false
            }
        }
    }

    func copySummary() {
        let text = """
        MacOptimizer Pro — Mi equipo
        Procesador: \(chip) (\(coreDetail))
        RAM: \(ramValue) · \(ramDetail)
        Gráfica: \(gpu) · \(gpuDetail)
        Pantalla: \(display) · \(displayDetail)
        Disco interno: \(intDisk) · \(intDiskDetail)
        Disco externo: \(extDisk) · \(extDiskDetail)
        Sistema: \(system) · \(systemDetail)
        """
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(text, forType: .string)
        notify("Resumen del equipo copiado")
    }
}

struct DashboardPanel: View {
    @EnvironmentObject var appState: AppState
    @State private var intPct = "0"; @State private var intFree = "—"
    @State private var elPct = "0"; @State private var elFree = "—"
    @State private var ramFree = "0"; @State private var ramUsed = "0"; @State private var swap = "0"
    @State private var loading = true
    @State private var actionBusy = false

    var body: some View {
        ZStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    HStack { Image(systemName: "gauge.high").font(.title2).foregroundColor(.accentColor); Text("Panel de control").font(.largeTitle.bold()) }
                    HStack(spacing: 16) {
                        StatCard(title: "Disco interno", value: intFree, sub: "libres · \(intPct)% usado", color: .blue, progress: Double(intPct) ?? 0)
                        StatCard(title: "Disco Externo", value: elFree, sub: "libres · \(elPct)% usado", color: .green, progress: Double(elPct) ?? 0)
                        StatCard(title: "RAM disponible", value: "\(ramFree) GB", sub: "usada \(ramUsed) GB · swap \(swap)", color: .orange, progress: Double(ramUsed) ?? 0 / 8 * 100)
                    }
                    HStack(spacing: 24) {
                        DiskRing(pct: Double(intPct) ?? 0, title: "Disco interno")
                        DiskRing(pct: Double(elPct) ?? 0, title: "Disco Externo")
                        VStack(alignment: .leading, spacing: 6) {
                            Text("Capacidad (GB)").font(.headline)
                            Text("Interno: \(intPct)% usado").font(.system(.body, design: .monospaced))
                            Text("Libre: \(intFree)").font(.system(.body, design: .monospaced))
                            Text("Disco Externo: \(elPct)% usado · \(elFree) libres").font(.system(.body, design: .monospaced))
                        }
                    }
                    HStack(spacing: 16) {
                        QuickButton(title: "Estado", icon: "waveform.path.ecg", color: .blue) { appState.selection = "Estado" }
                        QuickButton(title: "Auditoría", icon: "doc.text.magnifyingglass", color: .purple) { appState.selection = "Auditoría" }
                        QuickButton(title: "Desinstalador", icon: "trash", color: .red) { appState.selection = "Desinstalador" }
                        QuickButton(title: "Red", icon: "network", color: .teal) { appState.selection = "Monitor de Red" }
                    }
                    VStack(alignment: .leading) {
                        Text("Acciones rápidas").font(.headline)
                        HStack {
                            Button(action: { runAction("\(macRoot)/scripts/mac-clean-all.sh") }) { Label("Limpieza total", systemImage: "sparkles") }
                                .buttonStyle(.borderedProminent).tint(.green).disabled(actionBusy)
                            Button(action: { runAction("\(macRoot)/scripts/mac-free-ram.sh") }) { Label("Liberar RAM", systemImage: "bolt") }.disabled(actionBusy)
                            Button(action: { appState.selection = "Limpieza cachés" }) { Label("Limpiar cachés", systemImage: "sparkles") }
                            Button(action: { appState.selection = "Salud" }) { Label("Salud", systemImage: "heart") }
                            Button(action: { NSWorkspace.shared.open(URL(fileURLWithPath: "\(NSHomeDirectory())/Desktop/MacOptimizerDesktop.app")) }) { Label("Widget", systemImage: "rectangle.on.rectangle") }
                        }
                        if actionBusy { HStack { ProgressView().controlSize(.small); Text("Trabajando…").font(.caption) } }
                    }
                    Spacer()
                }.padding(24)
            }
            if loading { ProgressView("Cargando datos del equipo…").padding(20).background(.regularMaterial, in: RoundedRectangle(cornerRadius: 12)) }
        }
        .onAppear { load() }
    }
    func load() {
        loading = true
        DispatchQueue.global(qos: .userInitiated).async {
            let p = runCmd("df /System/Volumes/Data | awk 'NR==2{gsub(\"%\",\"\");print $5}'").trimmingCharacters(in: .whitespacesAndNewlines)
            let f = fmtGB(runCmd("df -H /System/Volumes/Data | awk 'NR==2{print $4}'"))
            let st = diskStats()
            let el = st.first(where: { $0.name == "Disco Externo" }) ?? DiskStat(name: "Disco Externo", pct: "0", free: "—")
            let m = memInfo()
            let sw = runCmd("sysctl -n vm.swapusage | sed 's/.*used = //;s/,.*//'").trimmingCharacters(in: .whitespacesAndNewlines)
            DispatchQueue.main.async {
                intPct = p; intFree = f; elPct = el.pct; elFree = el.free
                ramFree = m.0; ramUsed = m.1; swap = sw; loading = false
            }
        }
    }
    func runAction(_ cmd: String) {
        actionBusy = true
        DispatchQueue.global(qos: .userInitiated).async {
            _ = runCmd(cmd)
            DispatchQueue.main.async { actionBusy = false; load() }
        }
    }
}

struct OutputPanel: View {
    let title: String; let cmd: String; let icon: String
    @State private var output = ""
    @State private var busy = false
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack { Image(systemName: "terminal").font(.title2).foregroundColor(.accentColor); Text(title).font(.largeTitle.bold()) }
            HStack {
                Button(action: run) { Label("Ejecutar", systemImage: icon) }.buttonStyle(.borderedProminent).disabled(busy)
                Button(action: { openTerminal(cmd) }) { Label("Abrir en Terminal", systemImage: "terminal") }.disabled(busy)
                if busy { ProgressView().controlSize(.small); Text("Trabajando…").font(.caption).foregroundColor(.secondary) }
            }
            ZStack {
                ScrollView {
                    Text(output.isEmpty ? "Pulsa 'Ejecutar' para ver el resultado aquí." : output)
                        .font(.system(.body, design: .monospaced)).frame(maxWidth: .infinity, alignment: .topLeading).padding()
                        .background(Color(nsColor: .textBackgroundColor)).cornerRadius(8)
                }
                if busy { ProgressView("Cargando…").padding().background(.regularMaterial, in: RoundedRectangle(cornerRadius: 10)) }
            }
        }.padding(24)
    }
    func run() {
        busy = true
        DispatchQueue.global(qos: .userInitiated).async {
            let r = runCmd(cmd)
            DispatchQueue.main.async { output = r; busy = false }
        }
    }
}

struct SidebarHeader: View {
    let text: String
    var body: some View {
        Text(text).font(.caption).fontWeight(.semibold).foregroundColor(.secondary)
            .padding(.top, 10).padding(.bottom, 2).padding(.leading, 6)
            .frame(maxWidth: .infinity, alignment: .leading)
    }
}

struct SidebarButton: View {
    let title: String; let icon: String
    @EnvironmentObject var appState: AppState
    var body: some View {
        let active = appState.selection == title
        Button(action: { appState.selection = title }) {
            HStack(spacing: 9) {
                Image(systemName: icon).frame(width: 18)
                Text(title).lineLimit(1)
                Spacer(minLength: 0)
            }
            .padding(.vertical, 6).padding(.horizontal, 8)
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(Rectangle())
            .background(active ? Color.accentColor : Color.clear)
            .foregroundColor(active ? .white : .primary)
            .cornerRadius(6)
        }.buttonStyle(.plain)
    }
}

struct NavRow: View { let title: String; let icon: String; var body: some View { Label(title, systemImage: icon).tag(title) } }
struct StatCard: View {
    let title: String; let value: String; let sub: String; let color: Color; let progress: Double
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title).font(.headline).foregroundColor(.secondary)
            Text(value).font(.system(size: 28, weight: .bold)).foregroundColor(color)
            Text(sub).font(.caption).foregroundColor(.secondary)
            ProgressView(value: min(max(progress,0),100), total: 100).tint(color)
        }.padding().frame(maxWidth: .infinity).background(Color(nsColor: .controlBackgroundColor)).cornerRadius(12)
    }
}
struct QuickButton: View {
    let title: String; let icon: String; let color: Color; let action: () -> Void
    var body: some View {
        Button(action: action) {
            VStack { Image(systemName: icon).font(.title2); Text(title).font(.caption) }
                .frame(maxWidth: .infinity).padding().background(color.opacity(0.12)).cornerRadius(10)
        }.buttonStyle(.plain)
    }
}

struct DiskRing: View {
    let pct: Double; let title: String
    var body: some View {
        ZStack {
            Circle().stroke(Color.gray.opacity(0.2), lineWidth: 12)
            Circle().trim(from: 0, to: CGFloat(min(max(pct,0),100)/100))
                .stroke(pct >= 80 ? Color.red : Color.blue, style: StrokeStyle(lineWidth: 12, lineCap: .round))
                .rotationEffect(.degrees(-90))
            VStack { Text("\(Int(pct))%").font(.headline); Text(title).font(.caption2).foregroundColor(.secondary) }
        }.frame(width: 110, height: 110)
    }
}