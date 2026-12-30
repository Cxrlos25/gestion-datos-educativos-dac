# Modelo relacional

```mermaid
erDiagram
  NIVEL_EDUCATIVO ||--o{ GRADO : contiene
  GRADO ||--o{ SECCION : organiza
  ESTUDIANTE ||--o{ MATRICULA : registra
  SECCION ||--o{ MATRICULA : recibe
  ANIO_ACADEMICO ||--o{ MATRICULA : corresponde
  DOCENTE ||--o{ ASIGNACION_DOCENTE : recibe
  CURSO ||--o{ ASIGNACION_DOCENTE : incluye
  SECCION ||--o{ ASIGNACION_DOCENTE : programa
  PERIODO ||--o{ SESION_CLASE : agrupa
  MATRICULA ||--o{ ASISTENCIA : registra
  SESION_CLASE ||--o{ ASISTENCIA : contiene
  MATRICULA ||--o{ CALIFICACION : obtiene
  ASIGNACION_DOCENTE ||--o{ CALIFICACION : evalua
  PERIODO ||--o{ CALIFICACION : organiza
```

## Reglas de cardinalidad

- Un estudiante puede tener una matrícula por cada año académico.
- Una sección agrupa varias matrículas.
- Una asignación identifica docente, curso, sección y año.
- Cada matrícula registra como máximo una asistencia por sesión.
- Cada matrícula obtiene una nota final por asignación y período.

Las claves únicas y foráneas que respaldan estas reglas están declaradas en el script de creación del esquema.
