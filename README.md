<p align="center">
  <img src="screenshots/logo-colegio-dac.png" width="145">
</p>

<h1 align="center">Gestión de datos educativos</h1>
<p align="center">Colegio Daniel Alcides Carrión</p>

Proyecto de organización y análisis de información escolar para 500 estudiantes de primaria y secundaria.

## ¿Qué es?

Es una propuesta de sistema de gestión de datos educativos que permite
organizar la información de los estudiantes en un solo lugar.

Incluye datos de matrícula, cursos, asistencia y calificaciones.
La información se almacena de forma organizada para facilitar su consulta
y análisis.

## ¿Para qué se puede aplicar?

Este tipo de sistema puede utilizarse en instituciones educativas para:

- Consultar la información de los estudiantes.
- Llevar el control de matrículas y asistencia.
- Revisar las calificaciones por curso y período.
- Identificar inasistencias frecuentes.
- Analizar el rendimiento académico.
- Elaborar reportes para docentes y personal administrativo.
- Apoyar la planificación y gestión del colegio.



## 1. Vista general

<img src="screenshots/vista-previa-analitica.svg" width="850">

*Vista previa de indicadores elaborada con los datos de ejemplo.*

## 2. Organización del sistema

<img src="screenshots/arquitectura-datos.svg" width="850">

## 3. Base de datos

<img src="screenshots/modelo-relacional.svg" width="850">

## 4. Resultados de validación

<img src="screenshots/evidencia-validacion.svg" width="850">

Se realizaron pruebas para comprobar los registros, las relaciones y la consistencia de los datos.

- 48 pruebas aprobadas.
- 0 pruebas fallidas.
- 2 verificaciones pendientes: ejecución MySQL y visualización en Power BI Desktop.

[Ver informe de validación](evidence/validation_report.md)

## 5. Datos del proyecto

| Elemento | Cantidad |
|---|---:|
| Estudiantes | 500 |
| Primaria | 300 |
| Secundaria | 200 |
| Secciones | 22 |
| Docentes ficticios | 30 |
| Cursos | 18 |
| Asistencias | 90,000 |
| Calificaciones | 17,600 |

## 6. Herramientas

- MySQL y SQL
- Python
- Excel
- Power BI (preparación del modelo e indicadores)

## 7. Carpetas

- `database/`: consultas y estructura SQL.
- `datasets/`: información en CSV.
- `documentation/`: documentación.
- `evidence/`: resultados de pruebas.
- `excel/`: validación de datos.
- `powerbi/`: medidas y configuración.
- `scripts/`: generación y validación.
- `screenshots/`: imágenes del proyecto.

**Importante:** todos los datos son ficticios y se utilizan únicamente con fines demostrativos.

## Autor

Carlos Andre Hinostroza Altamirano

[GitHub](https://github.com/Cxrlos25)
