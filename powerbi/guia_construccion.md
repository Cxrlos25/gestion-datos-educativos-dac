# Guía para construir el informe en Power BI

## Conexión a MySQL

1. Abrir Power BI Desktop.
2. Seleccionar **Obtener datos > Base de datos MySQL**.
3. Conectarse a `bd_gestion_educativa_dac`.
4. Importar las vistas `vw_dim_estudiante`, `vw_dim_seccion`, `vw_dim_curso`, `vw_dim_docente`, `vw_dim_periodo`, `vw_fact_matricula`, `vw_fact_asistencia`, `vw_fact_calificaciones` y `vw_calidad_datos`.
5. Importar `tema_dac.json` desde **Vista > Temas > Examinar temas**.
6. Crear las medidas indicadas en `medidas_dax.dax`.

## Tabla calendario
Crear una tabla calculada en Power BI con esta expresion DAX:

```DAX
DimFecha =
ADDCOLUMNS (
    CALENDAR ( DATE ( 2026, 3, 2 ), DATE ( 2026, 12, 18 ) ),
    "Anio", YEAR ( [Date] ),
    "MesN", MONTH ( [Date] ),
    "Mes", FORMAT ( [Date], "MMMM" ),
    "DiaSemanaN", WEEKDAY ( [Date], 2 ),
    "DiaSemana", FORMAT ( [Date], "dddd" )
)
```

Marcar `DimFecha` como tabla de fechas. Relacionar `DimFecha[Date]` con `vw_fact_asistencia[fecha_sesion]` en una relacion 1:* y direccion simple. La tabla calendario incluye tambien dias sin sesion para permitir ejes mensuales completos.

## Relaciones sugeridas

- `vw_dim_estudiante[id_estudiante]` 1:* `vw_fact_matricula[id_estudiante]`
- `vw_dim_seccion[id_seccion]` 1:* `vw_fact_matricula[id_seccion]`
- `vw_dim_estudiante[id_estudiante]` 1:* `vw_fact_asistencia[id_estudiante]`
- `vw_dim_seccion[id_seccion]` 1:* `vw_fact_asistencia[id_seccion]`
- `vw_dim_periodo[id_periodo]` 1:* `vw_fact_asistencia[id_periodo]`
- `vw_dim_estudiante[id_estudiante]` 1:* `vw_fact_calificaciones[id_estudiante]`
- `vw_dim_seccion[id_seccion]` 1:* `vw_fact_calificaciones[id_seccion]`
- `vw_dim_curso[id_curso]` 1:* `vw_fact_calificaciones[id_curso]`
- `vw_dim_docente[id_docente]` 1:* `vw_fact_calificaciones[id_docente]`
- `vw_dim_periodo[id_periodo]` 1:* `vw_fact_calificaciones[id_periodo]`

Mantener el filtrado en una sola dirección, desde las dimensiones hacia las tablas de hechos. La vista `vw_calidad_datos` es independiente y no requiere relaciones.

## Página 1 · Resumen institucional

**Tarjetas:** estudiantes matriculados, estudiantes de primaria, estudiantes de secundaria, asistencia efectiva y promedio académico.

**Gráficos:** estudiantes por nivel, matrícula por grado y sección, asistencia por bimestre.

**Filtros:** nivel, grado, sección y período.

## Página 2 · Rendimiento académico

**Tarjetas:** promedio académico y porcentaje de aprobación.

**Gráficos:** promedio por curso, promedio por bimestre, distribución de notas por rango y comparación entre niveles.

**Filtros:** nivel, grado, sección, curso y período.

## Página 3 · Asistencia

**Tarjetas:** asistencia efectiva, puntualidad, tardanzas e inasistencias.

**Gráficos:** asistencia por mes, estado de asistencia por nivel y sección.

**Filtros:** nivel, grado, sección y período.

## Página 4 · Calidad de datos

**Tarjetas:** controles ejecutados, incidencias detectadas y porcentaje de controles conformes.

**Gráficos:** incidencias por control y tabla de resultados.

La página se alimenta de `vw_calidad_datos`, que revisa duplicados, integridad referencial, escala de notas y volúmenes esperados. La tabla `incidencia_datos` queda disponible para registrar hallazgos manuales y hacer seguimiento.

## Archivo PBIX

El archivo `.pbix` se debe construir y guardar desde Power BI Desktop. El repositorio incluye el esquema SQL, las vistas, las medidas y esta guía; no incluye un PBIX vacío ni capturas presentadas como resultados ejecutados.
