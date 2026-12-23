# Plan de trabajo: Auditoría y optimización de almacenamiento

**Equipo:** MacBook Air M2 · 8 GB RAM · 256 GB SSD
**Usuario:** usuario local · macOS 26.6.2 (Tahoe)
**Fecha de inicio:** 2026-11-27
**Agente responsable:** MacOptimizer (ver `scripts/mac-optimizer-agent.sh`)

---

## 0. Estado actual (actualizado 2026-12-23)

- Disco interno (Data): 245 GB total · 195 GB usados · **22 GB libres · 90 % lleno**.
- Disco externo: 1000 GB · 137 GB usados · **863 GB libres · 14 % usado**.
- Apps activas: MacOptimizerPro.app y MacOptimizerDesktop.app (las apps antiguas se retiraron).
- Código fuente permanente: `src/MacOptimizerPro.swift` y `src/MacOptimizerDesktop.swift`.
- Instalador: `installer/MacOptimizer-1.0.dmg`.
- Repositorio GitHub: `el repositorio del proyecto`.

---

## 1. Resumen ejecutivo (original, 2026-11-27)

- Disco interno (Data): 228 GB total · ~177 GB usados · ~15 GB libres · **93 % lleno**.
- RAM: 8 GB · presión moderada-alta (compresor ~2,2 GB, swap ~569 MB).
- iCloud: activo · Desktop & Documents sincronizados · Optimize Storage activo · **~1,6 TB libres** en cuota.
- Disco externo Disco Externo: 931 GB total · 55 GB usados · **877 GB libres** · formato exFAT.
- Objetivo: liberar ≥ 40-60 GB del disco interno, dejar ≥ 25 % libre, reducir presión de RAM, mantener todo funcional.

---

## 2. Análisis del equipo

### 2.1 Hardware
| Componente | Valor |
|---|---|
| Modelo | MacBook Air (Mac14,2) · M2 · 8 núcleos (4P+4E) |
| RAM | 8 GB LPDDR5 unificada |
| SSD interno | 228 GB (APFS) |
| SO | macOS 26.6.2 |
| Disco externo | WD Disco Externo 931 GB (exFAT) montado en `/Volumes/TU_DISCO` |
| iCloud | cuenta iCloud del usuario · cuota ~2 TB |

### 2.2 Discos
| Volumen | Tamaño | Usado | Libre | Uso |
|---|---|---|---|---|
| / (sistema) | 228 GB | 15 GB | 19 GB | 45 % |
| Data | 228 GB | 177 GB | 15 GB | 93 % |
| Disco Externo | 931 GB | 55 GB | 877 GB | 6 % |
| Fing (USB) | 88 MiB | 62 MiB | 26 MiB | 70 % |

### 2.3 Memoria
- Free pages ~42 k (~677 MB) en el momento de la auditoría.
- Wired ~1,5 GB · Active ~1,3 GB · Inactive ~1,7 GB.
- Compressor ~2,2 GB · Swap usado ~569 MB de 2 GB.
- Procesos con mayor consumo: Chrome, OpenCode, contacts, WindowServer, Terminal.

### 2.4 Top consumidores de espacio (home + sistema)
| Ruta | Tamaño | Tipo |
|---|---|---|
| /usr/local/share/dotnet | 13 GB | SDKs .NET múltiples (6/7/8/9) |
| ~/Library | 13 GB | Datos de apps |
| ~/Downloads | 8,8 GB | Imágenes de SD (6,5 G) + RPi (2,1 G) |
| ~/tv-limpieza | 6,6 GB | Backups de TV + APKs |
| ~/Pictures (Photos Library) | 5,2 GB | Biblioteca Fotos (iCloud Fotos activo) |
| ~/MoneyPrinterTurbo | 1,9 GB | Proyecto + cachés de vídeo |
| ~/.lmstudio/models | ~4 GB | Modelo LLM (DeepSeek 8B) |
| ~/.android/avd | ~1,5 GB | Imágenes de emulador |
| /Applications | 16 GB | Aplicaciones instaladas |
| ~/Library/Application Support/Google | 2,3 GB | Perfil Chrome + updater |
| ~/Library/Developer | 1,8 GB | Xamarin/Xcode/simuladores |
| ~/Library/Group Containers (WhatsApp) | 1,3 GB | Datos WhatsApp |

---

## 3. Clasificación de contenido

### 3.1 Prioridad de almacenamiento
1. **iCloud** (primera opción): documentos, fotos, archivos de trabajo, backups ligeros, contenido personal. Sincroniza entre dispositivos; con Optimize Storage se evicta a la nube cuando hay presión.
2. **Disco Externo (disco externo)**: archivos grandes que no necesitan ejecutarse en vivo, backups de sistemas (img.gz, RPi), APKs, bibliotecas de modelos LLM, AVDs, bibliotecas multimedia pesadas, proyectos inactivos.
3. **Disco interno**: solo lo imprescindible para ejecutar apps y el SO (apps, caches activos, bases de datos de apps, configuración).

### 3.2 Qué NO mover (debe quedar en interno)
- `/System`, `/Applications` (apps activas), `~/Library` salvo cachés limpias.
- Bases de datos de apps (Photos.sqlite, WhatsApp, etc.) → rompe apps.
- Credenciales/SSH/Keychains (`~/.ssh`, `~/Library/Keychains`).
- Configuración de apps y preferencias.
- Cualquier cosa que una app abra por ruta absoluta sin soporte de reubicación.

### 3.3 Qué SÍ mover (candidatos)
| Contenido | Tamaño | Destino | Riesgo | Método |
|---|---|---|---|---|
| backup_sd_sistema_antiguo_*.img.gz | 6,5 GB | Disco Externo/Archive/downloads | Bajo | mover + verificar sha256 |
| rpi-trixie.img | 2,1 GB | Disco Externo/Archive/downloads | Bajo | mover |
| copia-seguridad-*.zip | 114 MiB | iCloud o Disco Externo | Bajo | mover |
| tv-limpieza (backups + apks) | 6,6 GB | Disco Externo/Archive/tv-limpieza | Bajo | mover (copiar + verificar + borrar original) |
| fotos personales (zip + carpeta) | 340 MiB | iCloud/Archive/pictures | Bajo | mover a iCloud |
| Modelo DeepSeek GGUF | 4 GB | Disco Externo/Archive/models | Medio | mover; reconfigurar LM Studio |
| AVDs Android | 1,5 GB | Disco Externo/Archive/android-avd | Medio | mover + ANDROID_AVD_HOME |
| .NET SDKs antiguos (6,7 + preview) | ~2 GB | desinstalar (no mover) | Medio | dotnet-core-uninstall |
| Cachés Chrome/Brave/Code | ~2 GB | limpiar (no mover) | Bajo | borrar cachés |
| wallpaper aerials | 457 MiB | borrar/regenerar | Bajo | borrar |
| wondershare installer | 247 MiB | borrar | Bajo | borrar |
| .lmstudio/.continue/.npm caches | ~1 GB | limpiar | Bajo | borrar cachés |
| GoogleUpdater crx_cache | 753 MiB | borrar | Bajo | borrar |
| MoneyPrinterTurbo/storage/cache_videos | 681 MiB | borrar o Disco Externo | Bajo | borrar caché |
| Photos Library (si iCloud Fotos activo) | 5,2 GB | mantener + optimize | Medio | activar "Optimizar almacenamiento" en Fotos |
| .NET completo (si no se usa) | 13 GB | mover a Disco Externo o desinstalar | Alto | evaluar uso |

### 3.4 iCloud: ya en uso
- Desktop & Documents sincronizados (FXICloudDriveDesktop/Documents = 1).
- Optimize Storage activo (bird).
- iCloud Fotos activo (SystemLibrary cloud sync).
- iCloud Drive (CloudDocs) contiene Downloads, Familia, etc. (~132 KiB local porque está evictado/optimizado).

---

## 4. Estructura unificada de carpetas

La misma estructura se crea en los tres destinos para evitar confusiones:

```
MacOptimizer/
├── docs/          # planes, auditorías, changelog
├── scripts/       # agente y utilidades
├── reports/       # reportes de sistema (RAM, disco, procesos)
├── config/        # configuración del agente
├── backups/       # copias de seguridad de metadatos antes de mover
├── archive/       # contenido movido (espejo por categoría)
│   ├── downloads/
│   ├── pictures/
│   ├── tv-limpieza/
│   ├── media/
│   ├── dev/
│   ├── apps/
│   ├── library-cache/
│   ├── models/
│   ├── android-avd/
│   └── dotnet/
└── logs/          # logs de ejecución del agente
```

Ubicaciones:
- Local: `$HOME/MacOptimizer`
- iCloud: `~/Library/Mobile Documents/com~apple~CloudDocs/MacOptimizer`
- Disco Externo: `/Volumes/TU_DISCO/MacOptimizer`

---

## 5. Plan de trabajo (fases)

### Fase 0 — Preparación (completada)
- [x] Auditoría inicial (disco, RAM, procesos, carpetas).
- [x] Identificación de iCloud y Disco Externo.
- [x] Creación de estructura unificada.
- [x] Creación del agente y documentación.

### Fase 1 — Seguridad y respaldo (antes de mover)
- [ ] Crear backup de metadatos (lista de archivos + hashes) en `backups/`.
- [ ] Verificar integridad del disco externo (`fsck_exfat` solo lectura).
- [ ] Confirmar permisos de escritura en Disco Externo e iCloud.
- [ ] Activar Time Machine local (ya hay snapshots) — verificar.

### Fase 2 — Limpieza segura (sin mover, solo borrar cachés regenerables)
- [ ] Borrar cachés de navegadores (Chrome/Brave/Firefox) si no están en uso.
- [ ] Borrar GoogleUpdater crx_cache.
- [ ] Borrar caché wondershare installer.
- [ ] Borrar aerials videos (wallpaper) y dejar que se regeneren.
- [ ] Borrar cache_videos de MoneyPrinterTurbo.
- [ ] Borrar cachés de .npm/_npx antiguos, .continue chromium.
- [ ] Purgar snapshots locales de Time Machine (ya thinned).
- [ ] Desinstalar SDKs .NET antiguos (mantener 8.0.300).
- [ ] Eliminar modelos LLM no usados.

### Fase 3 — Movimiento de archivos grandes (confirmación del usuario)
- [ ] Mover backups de SD y RPi a Disco Externo.
- [ ] Mover tv-limpieza a Disco Externo.
- [ ] Mover fotos personales a iCloud.
- [ ] Mover modelo DeepSeek a Disco Externo (+ reconfig LM Studio).
- [ ] Mover AVDs Android a Disco Externo (+ ANDROID_AVD_HOME).
- [ ] Evaluar mover .NET completo a Disco Externo o desinstalar.
- [ ] Evaluar mover MoneyPrinterTurbo/storage a Disco Externo (symlink) — riesgo medio.

### Fase 4 — Optimización de rendimiento
- [ ] Revisar login items y agents de terceros; desactivar los no esenciales.
- [ ] Ajustar `vm.compressor_mode` si procede (no recomendado cambiar; solo monitoreo).
- [ ] Activar "Optimizar almacenamiento" en Fotos (iCloud).
- [ ] Configurar Photos para no descargar originales (optimize).
- [ ] Reducir pestañas/procesos Chrome.
- [ ] Verificar que Disco Externo se desmonte con seguridad (no dormir con I/O).

### Fase 5 — Documentación y agente
- [x] Crear agente `mac-optimizer-agent.sh`.
- [x] Crear agente OpenCode `mac-optimizer`.
- [ ] Programar auditoría periódica (launchd) solo lectura.
- [ ] Generar reporte final con espacio liberado y métricas.

---

## 6. Agente MacOptimizer

Ubicación: `~/MacOptimizer/scripts/mac-optimizer-agent.sh` (y espejo en iCloud/Disco Externo).

Capacidades:
- `audit`: reporte de disco, RAM, top procesos, archivos grandes, cachés. Solo lectura.
- `optimize --dry-run`: lista acciones sin ejecutar.
- `optimize`: ejecuta limpieza segura (cachés) y movimientos aprobados en `config/moves.manifest`.
- `report`: genera informe en `reports/`.
- `status`: espacio libre, RAM, carga.

Toda acción se registra en `docs/CHANGELOG.md` y `logs/`.

### Permisos necesarios
- Lectura/escritura en `~`, `/Volumes/TU_DISCO`, iCloud Drive.
- Para `/usr/local` y desinstalar .NET: `sudo` (se pedirá cuando corresponda).
- Para launchd: permiso de instalación de agentes de usuario (no requiere sudo).
- Para Time Machine thinning: ya ejecutado sin sudo (tmutil permite al usuario).

Si falta algún permiso, el agente lo indicará y pedirá elevación.

---

## 7. Riesgos y mitigaciones

| Riesgo | Mitigación |
|---|---|
| exFAT no soporta symlinks/permisos Unix | No crear symlinks en Disco Externo; solo archivos/blobs. Live app data se mantiene en interno o iCloud (APFS). |
| Mover biblioteca de Fotos rompe sincronización | No mover el .photoslibrary; usar optimización de iCloud. |
| Mover AVDs rompe rutas | Usar ANDROID_AVD_HOME y verificar en Android Studio. |
| Borrar cachés rompe apps temporalmente | Solo cachés regenerables; apps las recrean. |
| Pérdida de datos al mover | Siempre copiar + verificar (rsync -a + checksum) + borrar original solo tras verificación. |
| iCloud eviction rompe acceso offline | Solo mover a iCloud contenido que no requiera acceso offline inmediato; mantener local lo crítico. |

---

## 8. Métricas de éxito

- Espacio libre interno ≥ 25 % (≥ 57 GB) tras Fase 2-3.
- RAM: reducir swap a < 200 MB en uso normal; free pages > 1 GB.
- Sin apps rotas tras movimientos.
- Documentación completa en los 3 destinos.
- Agente operativo y con auditoría periódica.

---

## 9. Notas

- El formato exFAT de Disco Externo impide permisos Unix; por eso los datos "vivos" de apps van a iCloud (APFS) o se quedan en interno.
- iCloud tiene ~1,6 TB libres, por lo que es la primera opción para documentos y archivos personales.
- Toda operación destructiva requiere confirmación explícita del usuario.
}