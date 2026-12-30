# Evidencias del proyecto

Esta carpeta conserva los resultados de las validaciones realizadas sobre el escenario sintético.

## Última ejecución local reportada

- Controles aprobados: **48**
- Controles fallidos: **0**
- Verificaciones no ejecutadas: **2**

Las verificaciones pendientes requieren:
1. Ejecutar los scripts SQL contra un servidor MySQL real.
2. Construir y abrir el archivo PBIX en Power BI Desktop.

No se presentan estas dos actividades como pruebas aprobadas.

## Archivos

- `validation_report.md`: resumen legible de los controles.
- `validation_report.json`: resultado estructurado.
- `sha256_manifest.txt`: hashes SHA-256 para revisar integridad.

## Repetir las pruebas

Desde la raíz del repositorio:

```bash
python3 scripts/validate_dataset.py
```
