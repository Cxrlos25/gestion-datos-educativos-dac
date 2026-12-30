<p align="center">
  <img src="screenshots/banner-dac.svg" alt="Gestión y análisis de datos educativos - DAC" width="100%">
</p>

<p align="center">
  <a href="https://github.com/Cxrlos25/gestion-datos-educativos-dac/actions/workflows/validacion.yml"><img src="https://github.com/Cxrlos25/gestion-datos-educativos-dac/actions/workflows/validacion.yml/badge.svg" alt="Validación automática"></a>
  <img src="https://img.shields.io/badge/Pruebas%20locales-48%20aprobadas-16865d?style=flat-square" alt="48 pruebas aprobadas">
  <img src="https://img.shields.io/badge/Errores-0-16865d?style=flat-square" alt="0 errores">
  <img src="https://img.shields.io/badge/MySQL-ejecución%20pendiente-d6a84f?style=flat-square" alt="MySQL pendiente">
  <img src="https://img.shields.io/badge/Power%20BI-PBIX%20pendiente-d6a84f?style=flat-square" alt="Power BI pendiente">
  <img src="https://img.shields.io/badge/Licencia-MIT-315b86?style=flat-square" alt="Licencia MIT">
</p>

<h1 align="center">Gestión y análisis de datos educativos</h1>
<h3 align="center">Colegio Daniel Alcides Carrión · Proyecto demostrativo de portafolio</h3>

Este proyecto propone una solución de gestión y análisis de información académica para un escenario escolar de **500 estudiantes**, distribuidos entre primaria y secundaria. Integra un modelo relacional en MySQL, datos sintéticos en CSV, controles de calidad con Python, un libro de revisión en Excel y una capa analítica preparada para Power BI.

> **Aviso sobre los datos:** todos los nombres, códigos, matrículas, asistencias y calificaciones son sintéticos. El proyecto es una demostración técnica independiente; no contiene registros oficiales del colegio ni debe utilizarse para tomar decisiones sobre estudiantes reales.

## Resumen del escenario

| Indicador | Volumen |
|---|---:|
| Estudiantes de primaria | **300** |
| Estudiantes de secundaria | **200** |
| Secciones | **22** |
| Docentes ficticios | **30** |
| Cursos del catálogo | **18** |
| Asignaciones de curso y sección | **196** |
| Períodos académicos | **4 bimestres** |
| Sesiones de clase | **180** |
| Registros de asistencia | **90,000** |
| Registros de calificaciones | **17,600** |
| **Registros principales** | **108,600** |

## Vista general del proyecto

La siguiente vista previa se calculó directamente desde los CSV del proyecto. **No es una captura de Power BI ni representa un archivo PBIX terminado.**

<p align="center">
  <img src="screenshots/vista-previa-analitica.svg" alt="Vista previa analítica basada en los datos sintéticos" width="100%">
</p>

Resultados descriptivos del conjunto simulado:

- Asistencia registrada como presente: **92.61%**.
- Promedio general de calificaciones: **14.47/20**.
- Registros con nota igual o superior a 11: **92.50%**.

Estos valores describen únicamente el dataset sintético generado para el ejercicio.

## Arquitectura

<p align="center">
  <img src="screenshots/arquitectura-datos.svg" alt="Arquitectura de datos del proyecto" width="100%">
</p>

| Componente | Función | Estado |
|---|---|---|
| CSV | Datos y catálogos sintéticos | Incluido |
| Python | Generación y controles de calidad | Ejecutado |
| MySQL | Esquema, carga, controles y vistas SQL | Scripts incluidos; ejecución pendiente |
| Excel | Libro de revisión de datos | Archivo incluido y estructura comprobada |
| Power BI | Medidas DAX, tema y guía de construcción | Preparación incluida; PBIX pendiente |

## Modelo relacional

<p align="center">
  <img src="screenshots/modelo-relacional.svg" alt="Diagrama simplificado del modelo relacional" width="100%">
</p>

El esquema contempla entidades de estudiantes, matrículas, grados, secciones, docentes, cursos, asignaciones, períodos, sesiones, asistencias y calificaciones. Las claves primarias, foráneas y restricciones están definidas en `database/01_esquema_mysql.sql`.

## Evidencias de validación

<p align="center">
  <img src="screenshots/evidencia-validacion.svg" alt="48 pruebas aprobadas, cero fallidas y dos no ejecutadas" width="100%">
</p>

La última ejecución local reportada del validador obtuvo **48 controles aprobados y 0 fallidos**. Hay **2 verificaciones no ejecutadas** porque requieren herramientas externas:

1. Ejecución de los scripts contra un servidor MySQL real.
2. Apertura y renderizado de un informe PBIX en Power BI Desktop.

El detalle se conserva en:

- [`evidence/validation_report.md`](evidence/validation_report.md)
- [`evidence/validation_report.json`](evidence/validation_report.json)
- [`evidence/sha256_manifest.txt`](evidence/sha256_manifest.txt)

### Captura del repositorio publicado

<p align="center">
  <img src="screenshots/github-repository-publicado.png" alt="Captura real de la página del repositorio en GitHub" width="100%">
</p>

## Tecnologías y herramientas

- **Python 3:** generación reproducible y validación de datos.
- **MySQL 8.0.16+:** diseño de base de datos relacional.
- **SQL:** carga, consultas, controles y vistas analíticas.
- **Excel:** revisión de muestras y reglas de validación.
- **Power BI:** medidas DAX, tema visual y especificación de dashboards.

## Estructura del repositorio

```text
.
├── .github/workflows/   # Validación automática en GitHub Actions
├── database/            # Esquema, carga, controles, consultas y vistas SQL
├── datasets/            # 13 archivos CSV sintéticos
├── documentation/       # Arquitectura, diccionario, modelo e indicadores
├── evidence/            # Informes de validación y hashes
├── excel/               # Libro de revisión y validación
├── powerbi/             # Medidas DAX, tema y guía
├── screenshots/         # Diagramas, vistas previas y captura del repositorio
└── scripts/             # Generador y validador Python
```

## Cómo ejecutar las validaciones

Requisito: Python 3. No se necesitan bibliotecas externas para ejecutar el validador.

Desde la raíz del repositorio:

```bash
python3 scripts/validate_dataset.py
```

El script revisa, entre otros puntos:

- Cantidades de estudiantes, matrículas, sesiones, asistencias y calificaciones.
- Distribución de 300 estudiantes de primaria y 200 de secundaria.
- Duplicados y relaciones entre entidades.
- Estados de asistencia y escala de notas de 0 a 20.
- Integridad de los archivos CSV y estructura del libro Excel.
- Validez del tema JSON de Power BI y presencia de medidas DAX.
- Reproducibilidad de la generación de datos.

## Preparación de MySQL

Con MySQL 8.0.16+ instalado y `LOCAL INFILE` habilitado, ejecutar desde la raíz:

```bash
mysql --local-infile=1 -u usuario -p < database/01_esquema_mysql.sql
mysql --local-infile=1 -u usuario -p bd_gestion_educativa_dac < database/02_carga_csv_mysql.sql
```

Después, ejecutar los archivos `03_controles_calidad.sql`, `04_consultas_analiticas.sql` y `05_vistas_power_bi.sql` en ese orden.

**La ejecución real contra un servidor MySQL todavía debe realizarse y documentarse.**

## Estado de Power BI

La carpeta `powerbi/` incluye medidas DAX, tema visual y guía de construcción para cuatro páginas:

1. Resumen institucional.
2. Rendimiento académico.
3. Asistencia.
4. Calidad de datos.

El archivo `.pbix` y las capturas reales de Power BI **aún no están incluidos**. Se incorporarán cuando el informe se construya y se valide en Power BI Desktop.

## Supuestos del escenario

- Año académico demostrativo: 2026.
- 300 estudiantes de primaria y 200 de secundaria.
- Dos secciones por grado.
- Cuatro bimestres y 180 sesiones de clase.
- Escala de calificación vigesimal.
- Umbral de aprobación referencial: 11/20.
- Calendario con recesos simulados; no equivale al calendario oficial de una institución.

Consulta [`documentation/supuestos_y_limitaciones.md`](documentation/supuestos_y_limitaciones.md) antes de reutilizar el modelo.

## Autor

**Carlos Andre Hinostroza Altamirano**  
GitHub: [@Cxrlos25](https://github.com/Cxrlos25)

## Licencia

Distribuido bajo licencia MIT. Consulta el archivo [`LICENSE`](LICENSE).
