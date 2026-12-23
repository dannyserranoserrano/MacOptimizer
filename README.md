# MacOptimizer

![Icono](docs/macoptimizer.iconset/icon_256x256.png)

Conjunto de herramientas de mantenimiento, limpieza y monitorización para
macOS (y guía de replicación para Ubuntu Server), con dos apps nativas en
SwiftUI.

## Qué incluye

| Componente | Descripción |
|---|---|
| **MacOptimizer Pro** | App gráfica: Dashboard, Mi equipo, Desinstalador, Monitor de Red/WiFi, Batería, históricos, extensiones, duplicados, configuración… |
| **MacOptimizer Desktop** | Widget flotante de escritorio con discos, RAM, atajos globales y configuración. |
| **32 scripts Bash** | Agente, limpieza, salud, integridad, red, discos, batería, duplicados, idiomas, logs, exportación… |
| **Agente MacOptimizer** | `macopt status/audit/report/optimize/perms` con LaunchAgents diarios, semanales y mensuales. |
| **Documentación** | Índice de almacenamiento, plan de trabajo, changelog y guía de replicación en Ubuntu Server. |
| **Instalador** | `installer/MacOptimizer-1.0.dmg` con las apps, scripts y configuración. |

## Estructura

```text
MacOptimizer/
├── scripts/      # herramientas .sh (macOS) + build
├── src/          # fuentes SwiftUI de Pro y del widget
├── config/       # configuración (widget, manifiesto de movimientos)
├── .env.example  # plantilla de configuración local (.env no se versiona)
├── docs/         # INDEX, PLAN, CHANGELOG, plantilla, linux-replication/
├── reports/      # auditorías e históricos CSV (generados)
├── logs/         # registros (generados)
├── installer/    # instalador .dmg y script de construcción
└── README.md
```

## Instalación rápida

1. Abre `installer/MacOptimizer-1.0.dmg`.
2. Ejecuta `Instalar MacOptimizer.command`.
3. Las apps quedan en `/Applications` y las herramientas en `~/MacOptimizer`.

Requisitos: macOS 11 o superior. Las apps se firman de forma ad-hoc; si
Gatekeeper lo pide, abre con clic derecho → Abrir.

## Compilar desde el código

```bash
~/MacOptimizer/scripts/mac-build-pro.sh
~/MacOptimizer/scripts/mac-build-desktop.sh
```

Compilan con `-target arm64-apple-macosx26.0` y firma ad-hoc para que
LaunchServices acepte las apps en macOS reciente.

## Ubuntu Server

En `docs/linux-replication/` está todo lo necesario para replicar el
mantenimiento en Ubuntu: inventario de herramientas, tabla macOS→Linux,
plantillas systemd y scripts ya portados. Protocolo recomendado para los
agentes del servidor en `PROTOCOLO_AGENTES_SERVIDOR.md`.

## Configuración local

Los valores propios de cada máquina (rutas, disco externo, iCloud) van en `.env`,
que **no se sube a git**:

```bash
cp .env.example .env
# edita MACOPT_ROOT, MACOPT_EXTVOL, MACOPT_ICLOUD...
```

También hay ejemplos de configuración: `config/moves.manifest.example` y
`config/widget-disks.txt.example`.

## Documentación

- `docs/INDICE_PLANTILLA.md` — plantilla de índice de almacenamiento.
- `docs/PLAN_TRABAJO.md` — plan y estado del proyecto.
- `docs/CHANGELOG.md` — registro de cambios.
- `docs/linux-replication/README.md` — replicación en Linux.

## Licencia

[MIT](LICENSE) © 2026 Danny Serrano. Puedes usar, modificar y redistribuir el proyecto
citando el aviso de copyright.
