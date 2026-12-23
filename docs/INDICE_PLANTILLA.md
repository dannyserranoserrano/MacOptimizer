# Guía de almacenamiento (plantilla)

**Objetivo:** máxima eficiencia y espacio libre en el equipo local.
**Política de 3 niveles:** local (mínimo) → nube (primera opción) → disco externo (segunda opción).

## 1. Los 3 niveles

### Nivel 1 — LOCAL
- **Ruta base:** `$HOME`
- **Qué va aquí:** apps, datos activos, cachés, configuración, SSH, llaveros, proyectos en uso.
- **Qué NO va aquí:** archivos grandes sin usar, copias de seguridad, VMs, modelos LLM, media pesada.
- **Regla:** mantener al menos 25 % libre.

### Nivel 2 — NUBE (iCloud, Dropbox, Nextcloud…)
- **Qué va aquí:** documentos personales, fotos, trabajo, copias ligeras, certificados.
- **Ventaja:** sincroniza entre equipos y puede evictar archivos con "Optimizar almacenamiento".
- **Regla:** todo lo personal/documental va primero aquí.

### Nivel 3 — DISCO EXTERNO
- **Ruta base:** punto de montaje del volumen (en macOS `/Volumes/<nombre>`; en Linux `/media/<usuario>/<nombre>` o `/mnt/<nombre>`).
- **Qué va aquí:** archivos grandes, copias de sistemas, VMs, modelos LLM, media, proyectos inactivos, cuarentena.
- **Limitación típica:** exFAT no soporta permisos Unix ni symlinks dentro del disco. Los datos "vivos" se quedan en local o nube y se enlazan con symlinks.
- **Regla:** solo cuando la nube no sea viable (tamaño, permisos, uso offline).

En MacOptimizer el volumen externo se detecta por contenido (`MacOptimizer/archive`), así que puede cambiar de nombre sin romper nada. También se puede fijar en `.env`:

```bash
MACOPT_EXTVOL="/Volumes/TU_DISCO"
```

## 2. Reglas de decisión (qué va dónde)

1. **¿Documento personal, foto o trabajo?** → nube.
2. **¿Grande (>500 MB), copia, VM o modelo?** → disco externo.
3. **¿Una app lo necesita en vivo con permisos Unix?** → local.
4. **¿Es caché, configuración o credencial?** → local, no mover.
5. **¿Dudas?** → nube primero; si no cabe o falla, externo.

## 3. Herramientas disponibles

| Comando | Función |
|---|---|
| `macopt status` | Estado de disco/RAM/procesos |
| `macopt audit` | Auditoría completa → `reports/` |
| `macopt optimize --dry-run` | Simular optimización |
| `macopt optimize` | Ejecutar el manifiesto |
| `macopt perms` | Verificar permisos |
| `mac-storage-health.sh` | Monitor de salud |
| `mac-integrity-check.sh` | Verificar hashes/symlinks |
| `mac-cache-clean.sh [--dry-run]` | Limpiar cachés |
| `mac-large-files.sh` | Archivos grandes |
| `mac-suggest.sh` | Sugerencias por antigüedad |
| `mac-duplicates.sh` | Duplicados |
| `mac-thermal.sh` | Monitor térmico |
| `mac-disk-tree.sh` | Árbol de uso de disco |
| `mac-login-items.sh` | Ítems de inicio |
| `mac-app-uninstaller.sh` | Desinstalador limpio |

## 4. Automatizaciones

- **Salud diaria**: `mac-storage-health.sh` (LaunchAgent/systemd timer).
- **Auditoría semanal**: `mac-optimizer-agent.sh audit`.
- **Limpieza mensual**: cachés + auditoría + salud + integridad.

Plantillas systemd en `docs/linux-replication/systemd/`.

## 5. Consejos

- Mueve, no dupliques: el contenido debe existir en un solo sitio.
- Mantén un `INDEX.md` propio con lo que hay en cada nivel (no se sube a git).
- Revisa duplicados antes de archivar: `mac-duplicates.sh`.
- Un disco externo sin copia también es un punto único de fallo: la nube o un segundo disco deben tener lo importante.
