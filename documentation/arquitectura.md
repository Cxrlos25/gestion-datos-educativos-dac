# Arquitectura de la solución

## Flujo general

Los archivos CSV se cargan en MySQL. La base relacional conserva el detalle operativo y las vistas `vw_dim_*` y `vw_fact_*` exponen una capa de lectura para Power BI.

```text
CSV -> MySQL relacional -> vistas analíticas -> Power BI
                         -> controles de calidad
```

## Componentes

1. **Fuentes:** catálogos, estudiantes, matrículas, asignaciones, sesiones, asistencias y calificaciones.
2. **Persistencia:** tablas normalizadas con claves primarias, claves foráneas, restricciones e índices.
3. **Calidad:** consultas de control y tablas para registrar auditorías e incidencias.
4. **Analítica:** vistas de dimensiones, hechos y controles de calidad.
5. **Visualización:** cuatro páginas de Power BI: resumen institucional, rendimiento, asistencia y calidad de datos.

## Decisiones de diseño

- MySQL con motor InnoDB y codificación `utf8mb4`.
- Identificadores numéricos internos y códigos de demostración para estudiantes y docentes.
- Integridad referencial aplicada en el motor de base de datos.
- Un registro de asistencia por matrícula y sesión.
- Una calificación final por matrícula, asignación y bimestre.
- Separación entre el modelo operativo y las vistas de consumo analítico.

## Límites del alcance

No se implementan autenticación, portal web, permisos por roles ni integraciones con sistemas externos. El objetivo es demostrar modelamiento, administración, validación y análisis de datos.
