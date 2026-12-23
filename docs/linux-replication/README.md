# MacOptimizer en Ubuntu Server

Documentación para que los agentes del servidor repliquen las herramientas de
MacOptimizer del MacBook Air M2 en **Ubuntu Server**.

## Para qué sirve esta carpeta

Esta carpeta describe el conjunto completo de herramientas de mantenimiento del
Mac y cómo portarlo a Linux. Los agentes del servidor deben leerla antes de
escribir o ejecutar nada.

## Documentos

| Documento | Contenido | Para quién |
|---|---|---|
| `INVENTARIO_HERRAMIENTAS.md` | Qué hace cada script, qué imprime y con qué se sustituye en Linux | Todos |
| `GUIA_REPLICACION_UBUNTU.md` | Pasos concretos: estructura, dependencias, systemd, cron, adaptaciones | Agentes que implementan |
| `PROTOCOLO_AGENTES_SERVIDOR.md` | Reglas de seguridad, orden de trabajo, formato de reporte y criterios de aceptación | Agentes que ejecutan |
| `systemd/` | Plantillas de servicios y timers listos para instalar | Agentes que despliegan |
| `linux/` | Versiones Linux de los scripts ya portados y probados | Agentes que mantienen |

## Origen

- Equipo: MacBook Air M2, 8 GB RAM, macOS 27.
- Repositorio local: `~/MacOptimizer` (scripts, config, docs, reports, logs).
- Fuentes Swift: `~/MacOptimizer/src/` (solo macOS; las apps GUI no se portan).
- Fecha de esta documentación: 22 de diciembre de 2026.

## Regla de oro

Nada se borra sin simulación previa (`--dry-run`) y sin registro en
`logs/`. Los scripts del Mac siguen esa filosofía y en Linux debe mantenerse.
