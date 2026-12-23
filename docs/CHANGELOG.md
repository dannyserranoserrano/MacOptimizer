# CHANGELOG - MacOptimizer

Registro de cambios realizados en el equipo MacBook Air M2.

## 2026-11-27 — Auditoría y optimización inicial

### Fase 0: Preparación
- Auditoría completa de disco, RAM, procesos y carpetas.
- Identificados iCloud (1,6 TB libres) y Disco Externo (877 GB libres).
- Creada estructura unificada `MacOptimizer/` en local, iCloud y Disco Externo.

### Fase 1: Seguridad
- Verificado sha256 de `backup_sd_sistema_antiguo_20261127-0029.img.gz` (coincide).
- Time Machine snapshot local purgado (thinlocalsnapshots).

### Fase 2: Limpieza de cachés (liberado ~2,5 GB)
- Eliminado `Library/Application Support/Google/GoogleUpdater/crx_cache` (780 M).
- Eliminado `Library/Application Support/Dropbox/DropboxUpdater/crx_cache` (376 M).
- Eliminado `Library/Application Support/com.wondershare.Installer` (247 M).
- Eliminado `Library/Application Support/com.apple.wallpaper/aerials` (457 M).
- Eliminado `MoneyPrinterTurbo/storage/cache_videos` (679 M).
- Eliminado `.npm/_npx` (109 M).
- Eliminado `.continue/.utils/.chromium-browser-snapshots` (298 M).
- Eliminado `Library/Application Support/Code/CachedExtensionVSIXs` (193 M).
- Eliminado `.platformio/.cache` (203 M).

### Fase 3: Movimientos
A iCloud (`~/Library/Mobile Documents/com~apple~CloudDocs/MacOptimizer/archive/`):
- `Downloads/copia-seguridad-20261125.zip` (114 M).
- `Pictures/fotos-personales.zip` (169 M).
- `Pictures/fotos-personales/` (171 M).

A Disco Externo (`/Volumes/TU_DISCO/MacOptimizer/archive/`):
- `Downloads/backup_sd_sistema_antiguo_20261127-0029.img.gz` (6,5 G).
- `Downloads/rpi-trixie.img` (2,6 G).
- `tv-limpieza/` (6,6 G).
- `.lmstudio/models/.../DeepSeek-R1-Distill-Llama-8B-Q3_K_L.gguf` (4,0 G) + symlink local.
- `.android/avd/` (1,5 G) + symlink local (`~/.android/avd`).

### Fase 4: Rendimiento
- Creado LaunchAgent `com.danielserrano.macoptimizer.audit` (auditoría semanal).
- Activado iCloud Optimize Storage (ya activo).
- Recomendado: desactivar agents de terceros no esenciales (ver plan).

### Completado en esta sesión
- Eliminado `/usr/local/share/dotnet` (13 G) mediante privilegios de administrador. .NET activo sigue siendo Homebrew 10.x.
- Ejecutado `purge` para liberar memoria inactiva.
- Espacio libre final: 52 GB (73 % usado).

### Proyectos implementados (MacOptimizer)
- `mac-storage-health.sh` — monitor diario (launchd) de interno/Disco Externo/iCloud/symlinks.
- `mac-integrity-check.sh` — verificación de hashes y symlinks.
- `mac-large-files.sh` — listado de archivos grandes (>500M) para cuarentena.
- `mac-app-uninstaller.sh` — desinstalador limpio de apps + restos en Library.
- `mac-login-items.sh` — listado de agents de terceros.
- `mac-suggest.sh` — sugerencias inteligentes por antigüedad de acceso.
- `mac-thermal.sh` — monitor térmico/carga.
- `mac-disk-tree.sh` — visualizador de uso de disco por tamaño.
- App de escritorio `MacOptimizer.app` (menú con 22 acciones).
- App de barra de menús `MacOptimizerBar.app` (estado disco/RAM + acciones rápidas).
- LaunchAgents: auditoría semanal, salud diaria, limpieza mensual.

### Mejoras gráficas y nuevas herramientas
- Creada `MacOptimizerPro.app` (SwiftUI): Dashboard con tarjetas de disco/RAM, desinstalador con lista de apps, analizador de redes, vistas de mantenimiento/almacenamiento/sistema con salida en pantalla.
- Menubar `MacOptimizerBar.app` actualizado: acceso directo a Pro, red y desinstalador.
- Menú de escritorio `MacOptimizer.app` ampliado a 25 acciones.
- Añadido `mac-network.sh` (interfaces, WiFi, conexiones, puertos, DNS, ping).
- `MacOptimizerPro.app` ampliada: Monitor de Red en tiempo real (ping/IP/conexiones cada 5 s), Gestor de Login con interruptores (launchctl load/unload), Visor de Reportes con gráficas de uso de disco, gráfico de anillo de capacidad y buscador de duplicados.
- Unificación de notación: **GB decimal** (`df -H`) en scripts, apps y documentación (antes GiB).
- Alerta automática de disco cuando el uso supera el 80 % (20 % libre).
- Nuevos scripts: `mac-unused-apps.sh`, `mac-language-clean.sh`, `mac-export-report.sh`.
- `MacOptimizerPro.app`: añadidas vistas "Apps sin usar" (con desinstalación), "Limpiar idiomas", "Exportar PDF", "Historial de espacio" (gráfica de líneas) y botón "Limpieza total" en Dashboard.
- `mac-clean-all.sh`: limpieza total en un clic.
- `reports/disk-history.csv`: historial de espacio libre registrado por el monitor de salud.
- Nuevos scripts: `mac-temp-files.sh`, `mac-browser-extensions.sh`.
- `MacOptimizerPro.app`: vistas "Archivos temporales", "Extensiones navegador" y "Procesos / Apps pesadas" (con botón Cerrar y acceso al Monitor de Actividad).
- Nuevas vistas: "Gestor de extensiones" (desactivar/activar con un clic), "Batería" (anillo, ciclos, estado) y "Programador de tareas" (toggles y ejecutar ahora).
- Nuevos scripts: `mac-browser-ext-toggle.sh`, `mac-battery.sh`, `mac-schedule.sh`, `mac-disks.sh`, `mac-logs.sh`, `mac-performance-profile.sh`.
- Renombrado el disco externo de "Elements" a "Disco Externo" (exFAT limita a 11 caracteres sin espacios). Alias "Disco externo" en el Escritorio. Actualizadas todas las rutas y symlinks.
- Nuevas vistas en Pro: "Gestor de discos", "Visor de logs" y "Perfil de rendimiento".
- Icono original y comercial creado para MacOptimizer (`MacOptimizer.icns`), aplicado a las apps.
- Creada `MacOptimizerDesktop.app`: widget flotante con métricas y botones de liberación de espacio/RAM.
- Retiradas las apps antiguas `MacOptimizer.app` y `MacOptimizerBar.app` (movidas a Papelera).
- `mac-ext-path.sh`: detección dinámica del volumen externo; el sistema ya no se rompe si se renombra el disco.
- Widget rediseñado estilo widget nativo de macOS (material translúcido, esquinas redondeadas, anillo de RAM, barras de discos, botones compactos).
- Configuración de discos en el widget (seleccionar volúmenes y añadir rutas personalizadas).
- Corregido el cálculo de RAM: disponible = free+inactive+speculative+purgeable, usada = active+wired+compressor (antes solo Pages free ≈ 61 MB).
- Eliminadas las peticiones de contraseña en tareas no críticas: `mac-free-ram.sh` y `mac-clean-all.sh` funcionan sin sudo.
- Widget ahora movible (arrastrable) y con configuración de discos e intervalo de actualización (5/10/30 s).
- Atajos globales: ⌥⌘L (liberar RAM) y ⌥⌘E (liberar espacio).
- Umbrales con notificación: disco >80 %, swap >500 MB, RAM disponible <1 GB.
- Historial de RAM (`reports/ram-history.csv`) con gráfica en MacOptimizer Pro.
- Tema visual del widget configurable (Sistema/Claro/Oscuro).
- Preferencias: sonido de alertas e inicio automático del widget (LaunchAgent `...desktop`).
- `mac-export-history.sh`: exporta históricos de disco y RAM a CSV en el Escritorio.
- Widget ajustado: ventana borderless sin botones de tráfico, nivel normal (detrás de las ventanas de apps pero interactiva), arrastre desde la cabecera.
- Pro: vista Configuración accesible desde la barra lateral y menú "Archivo"; menús en español; corregido el `.tag()` de las filas de navegación.
- Pro: spinners de carga en Dashboard, Batería y paneles de acciones; botones con iconos; menús reorganizados sin duplicados.
- Reparación integral de incidencias: rutas absolutas en vez de `macopt`, nombres comerciales de extensiones/ítems/procesos, programador, perfil de rendimiento, limpieza de idiomas con botón, duplicados con abrir/borrar, WiFi y velocidad de red, verificación de restos al desinstalar, spinners e históricos con valores.
- `mac-app-uninstaller.sh` admite `--yes` para uso no interactivo desde la app gráfica.
- Eliminados: Windows.utm (Disco Externo), GitHub-legacy, Ollama, .cache, Trae, .nuget, .p2, .codex.

### Pendiente / Acciones manuales
- Optimización de Fotos (iCloud): ajuste activo; Photos evicta bajo presión real (~1,1 GB).
- Cerrar pestañas de Chrome y apps pesadas para mantener RAM libre.

### Métricas
- Antes: Data 177 G usados / 15 G libres (93 %).
- Después Fase 2-3: Data 155 G usados / 37 G libres (81 %).
- Liberado: ~22 G. Con .NET pendiente: hasta ~35 G adicionales.
}
## 2026-12-10 — Vista «Mi equipo» y fuentes permanentes

### Nuevo
- **MacOptimizer Pro → Mi equipo**: procesador, RAM unificada, tarjeta gráfica, pantalla, discos y versión de macOS. Capacidades en GB decimales, botón **Actualizar** y **Copiar resumen**.
- **Barra lateral reparada**: la selección ya cambia al hacer clic en cualquier sección. Se sustituyó `List(selection:)` por botones propios con resaltado.

### Mantenimiento
- Fuentes recuperadas desde el historial de la sesión y guardadas en `MacOptimizer/src/`:
  - `MacOptimizerPro.swift`
  - `MacOptimizerDesktop.swift`
- Nuevos scripts de compilación:
  - `scripts/mac-build-pro.sh`
  - `scripts/mac-build-desktop.sh`
- Compilación con `-target arm64-apple-macosx26.0` y firma ad-hoc para evitar el error de LaunchServices (`-10825`) por minos 28.0.
- Copias de seguridad de las fuentes en `MacOptimizer/backups/recovery/`, iCloud y disco externo.

## 2026-12-22 — Documentación Linux desplegada en el servidor

- Creada `docs/linux-replication/`: inventario de herramientas, guía de replicación Ubuntu, protocolo de agentes, plantillas systemd y scripts Linux portados.
- Desplegada en un servidor Ubuntu: `~/Documents/github/MacOptimizer-linux/`.
- Verificado en el servidor: `bash -n` de todos los scripts y ejecución de `mac-heavy.sh` y `mac-ext-path.sh`.

## 2026-12-23 — Análisis del proyecto, documentación, instalador y GitHub

### Documentación
- `INDEX.md` actualizado al estado real: disco interno 245 GB · 195 GB usados · 22 GB libres (90 %); externo 863 GB libres (14 %).
- Eliminadas de `INDEX.md` las referencias a `Windows.utm`, `.lmstudio` y a las apps retiradas `MacOptimizer.app` / `MacOptimizerBar.app`.
- Añadidos a `INDEX.md`: `installer/`, `docs/linux-replication/` y el repositorio GitHub.
- `PLAN_TRABAJO.md` con sección "Estado actual" al principio.
- Nuevo `README.md` del proyecto para GitHub.

### Instalador
- Nuevo `installer/build-installer.sh` (reproducible).
- Nuevo `installer/MacOptimizer-1.0.dmg` (9 MB): MacOptimizer Pro + Desktop, 32 scripts, configuración, LaunchAgents, `Instalar MacOptimizer.command` y `Desinstalar MacOptimizer.command`.
- Verificado montando el DMG y comprobando su contenido.

### Repositorio
- `git init` en `~/MacOptimizer` con `.gitignore` (logs, reports, backups, archive, .dmg).
- Repositorio GitHub creado: `el repositorio del proyecto` (privado).
- Release `v1.0` con el instalador `.dmg` adjunto.

## 2026-12-23 (2) — Repositorio sin datos personales

- Rutas personales sustituidas por `$HOME` en scripts y por `NSHomeDirectory()` en las fuentes Swift (apps recompiladas).
- Configuración de máquina movida a `.env` (ignorado por git) con plantilla `.env.example`: `MACOPT_ROOT`, `MACOPT_EXTVOL`, `MACOPT_ICLOUD`.
- `mac-ext-path.sh` acepta `MACOPT_EXTVOL` y sigue detectando el disco por contenido.
- Dejan de versionarse: `INDEX.md`, `docs/INDEX.md`, `docs/DOCUMENTOS_UBICACIONES.md`, `config/moves.manifest`, `config/widget-disks.txt` (hay plantillas `.example`).
- Documentación saneada: sin usuarios, IPs, servidores ni nombres de archivos personales.
- LaunchAgents del instalador convertidos en plantillas con `__HOME__`.
- Instalador `.dmg` reconstruido y verificado sin datos personales.
- Historial de git reescrito y repositorio recreado para eliminar los commits anteriores.

## 2026-12-23 (3) — Licencia y autoría

- Añadida licencia MIT (reutilización permitida).
- Autor de los commits: Danny Serrano.
