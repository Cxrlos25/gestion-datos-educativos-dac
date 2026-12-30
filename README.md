# Gestión y análisis de datos educativos
## Colegio Daniel Alcides Carrión · Proyecto demostrativo

Este repositorio contiene el diseño de una base de datos y un conjunto de herramientas para revisar información de matrícula, asistencia y rendimiento académico. El escenario contempla 500 estudiantes de primaria y secundaria durante el año académico simulado 2026.

**Importante:** es un proyecto independiente de portafolio. Los nombres, códigos, matrículas, asistencias y calificaciones son sintéticos. No son registros del colegio ni deben utilizarse para tomar decisiones sobre estudiantes reales.

## Alcance del escenario

| Elemento | Cantidad |
|---|---:|
| Estudiantes de primaria | 300 |
| Estudiantes de secundaria | 200 |
| Secciones | 22 |
| Docentes ficticios | 30 |
| Cursos del catálogo | 18 |
| Asignaciones de curso y sección | 196 |
| Bimestres | 4 |
| Sesiones de clase | 180 |
| Registros de asistencia | 90,000 |
| Registros de calificaciones | 17,600 |
| **Registros principales** | **108,600** |

La asistencia contempla 180 sesiones por estudiante. Las calificaciones corresponden a una nota final por curso y bimestre. La escala utilizada es de 0 a 20.

El calendario distribuye 45 sesiones por bimestre e incluye recesos simulados entre períodos. No representa el calendario oficial de una institución ni incorpora feriados nacionales.

## Herramientas

- **MySQL 8.0.16 o superior:** almacenamiento relacional, restricciones y consultas.
- **CSV:** intercambio y carga de los datos.
- **Excel:** revisión de muestras y controles.
- **Power BI:** modelo analítico, medidas DAX y visualización.

## Organización del repositorio

```text
database/        Esquema, carga, controles, consultas y vistas SQL
datasets/        Catálogos y datos sintéticos en CSV
documentation/   Arquitectura, diccionario, modelo y reglas de indicadores
excel/           Libro de revisión y validación
powerbi/         Medidas DAX, tema visual y guía de construcción
scripts/         Generación y validación automatizada
evidence/        Informes de pruebas y manifiesto SHA-256
screenshots/     Capturas reales del informe cuando se construya
```

## Preparación de la base de datos

Requisitos: MySQL 8.0.16 o superior. Para cargar los CSV se debe habilitar `LOCAL INFILE` tanto en el cliente como en el servidor, según la configuración del entorno.

Desde la raíz del repositorio:

```bash
mysql --local-infile=1 -u usuario -p < database/01_esquema_mysql.sql
mysql --local-infile=1 -u usuario -p bd_gestion_educativa_dac < database/02_carga_csv_mysql.sql
```

Después, ejecutar en este orden:

1. `database/03_controles_calidad.sql`
2. `database/04_consultas_analiticas.sql`
3. `database/05_vistas_power_bi.sql`

El script de carga mantiene activas las restricciones de integridad referencial. Los CSV están guardados en UTF-8 sin BOM y con saltos de línea LF.

## Generar y validar los datos

Para regenerar los archivos con la semilla fija:

```bash
python scripts/generate_dataset.py
```

Para ejecutar las comprobaciones automáticas:

```bash
python scripts/validate_dataset.py
```

El informe se guarda en `evidence/validation_report.md` y los resultados detallados en `evidence/validation_report.json`. El archivo `evidence/sha256_manifest.txt` permite comprobar la integridad de los archivos incluidos en la versión validada.

## Power BI

La carpeta `powerbi/` contiene las medidas DAX, el tema visual y la guía para construir el modelo y las cuatro páginas del informe:

1. Resumen institucional.
2. Rendimiento académico.
3. Asistencia.
4. Calidad de datos.

**El archivo PBIX y las capturas finales todavía no están incluidos.** Deben construirse y comprobarse en Power BI Desktop; no se ha agregado un archivo vacío ni imágenes de referencia presentadas como resultados reales.

El escudo oficial también está pendiente de recibir el archivo original autorizado. Hasta entonces, el tema utiliza una paleta provisional azul y dorado.

## Criterios y supuestos

- Se considera una matrícula por estudiante para el año 2026.
- Cada grado tiene dos secciones: A y B.
- Se consideran 25 estudiantes por sección de primaria y 20 por sección de secundaria.
- Los cursos son un catálogo referencial; deben contrastarse con el plan curricular aplicable antes de cualquier adaptación institucional.
- El umbral de 11/20 se utiliza únicamente para los indicadores demostrativos.
- Las tasas de asistencia y las calificaciones son simuladas.

## Autor

Carlos Andre Hinostroza Altamirano  
GitHub: [Cxrlos25](https://github.com/Cxrlos25)

## Licencia

MIT. Consulta el archivo `LICENSE`.
