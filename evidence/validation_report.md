# Informe de validacion del proyecto

**Resultado de controles de datos y estructura:** PASS
**Pruebas aprobadas:** 48  |  **Fallidas:** 0  |  **No ejecutadas:** 2

Fecha de ejecucion (UTC): 2026-12-30T00:29:22.535701+00:00

## Volumen comprobado

| Elemento | Registros |
|---|---:|
| Estudiantes | 500 |
| Matriculas | 500 |
| Secciones | 22 |
| Docentes ficticios | 30 |
| Cursos | 18 |
| Asignaciones | 196 |
| Bimestres | 4 |
| Sesiones | 180 |
| Asistencias | 90,000 |
| Calificaciones | 17,600 |
| **Registros principales** | **108,600** |

## Resultado por prueba

| Prueba | Estado | Detalle |
|---|---|---|
| CSV files present | PASS | 13 CSV files found |
| UTF-8 without BOM | PASS | BOM files: none |
| LF line endings | PASS | CRLF files: none |
| 500 students | PASS | Observed: 500 |
| 300 primary students | PASS | Expected 300 students assigned to primary sections |
| 200 secondary students | PASS | Expected 200 students assigned to secondary sections |
| 22 sections | PASS | Observed: 22 |
| 30 fictional teachers | PASS | Observed: 30 |
| 18 courses | PASS | Observed: 18 |
| 196 course-section assignments | PASS | Observed: 196 |
| 4 bimesters | PASS | Observed: 4 |
| 180 class sessions | PASS | Observed: 180 |
| 90,000 attendance records | PASS | Observed: 90000 |
| 17,600 grade records | PASS | Observed: 17600 |
| 108,600 principal records | PASS | Observed: 108600 |
| Unique student IDs | PASS |  |
| Unique student codes | PASS |  |
| Every student has one 2026 enrollment | PASS |  |
| Enrollment foreign keys | PASS |  |
| Section capacity distribution | PASS |  |
| Assignment foreign keys | PASS |  |
| Assignment course-level consistency | PASS |  |
| Assignment teacher specialization consistency | PASS |  |
| 45 sessions per bimestre | PASS | {1: 45, 2: 45, 3: 45, 4: 45} |
| Unique session dates | PASS |  |
| Sessions reference valid periods | PASS |  |
| Session dates within academic year | PASS |  |
| Periods are chronological and non-overlapping | PASS |  |
| Unique attendance per enrollment/session | PASS |  |
| Attendance foreign keys | PASS |  |
| Valid attendance statuses | PASS | {'PRESENTE': 83348, 'TARDANZA': 2253, 'FALTA_JUSTIFICADA': 2615, 'FALTA_INJUSTIFICADA': 1784} |
| Complete attendance matrix | PASS |  |
| Unique student/course/period grade | PASS |  |
| Grade range 0-20 | PASS |  |
| Grade period foreign keys | PASS |  |
| Grade enrollment and assignment foreign keys | PASS |  |
| Grade assignment belongs to student's section | PASS |  |
| Expected grade volume by level/course/period | PASS | Formula: 300x8x4 + 200x10x4 = 17600 |
| Five SQL scripts present | PASS | Observed: 5 |
| Every SQL import path exists | PASS | SQL paths: 13; CSV files: 13 |
| SQL load keeps foreign-key checks enabled | PASS |  |
| Power BI quality view defined | PASS |  |
| Excel workbook opens | PASS |  |
| Excel expected sheets | PASS | ['Calendario_bimestres', 'Catalogo_cursos', 'Muestra_asistencia', 'Muestra_estudiantes', 'Muestra_notas', 'Reglas', 'Resumen'] |
| Power BI theme JSON valid | PASS |  |
| DAX includes core measures | PASS |  |
| PBIX not misrepresented | PASS | No PBIX included; Power BI Desktop build is pending. |
| Dataset generation is reproducible | PASS | Dataset regenerado: 500 estudiantes, 90000 asistencias, 17600 calificaciones. |
| MySQL execution | NOT RUN | MySQL client/server is not installed in this environment. |
| Power BI Desktop rendering | NOT RUN | Power BI Desktop is not available in this environment; PBIX and screenshots remain pending. |

## Limites de esta evidencia

- Las pruebas verifican los CSV, sus relaciones, las cantidades, la reproducibilidad del generador y la estructura de los entregables.
- No se ejecutaron los scripts SQL contra un servidor MySQL porque el entorno de validacion no dispone de cliente/servidor MySQL.
- No se genero ni se valido un archivo PBIX: requiere Power BI Desktop.
- No se ha publicado el repositorio en GitHub. La publicacion se realizara despues de completar las pruebas de MySQL y el informe Power BI.
- Los datos son sinteticos y no corresponden a estudiantes ni docentes reales.
