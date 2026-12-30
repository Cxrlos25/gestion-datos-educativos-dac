# Diccionario de datos

El esquema completo está definido en `database/01_esquema_mysql.sql`. Esta tabla resume las entidades principales.

| Tabla | Campos relevantes | Descripción |
|---|---|---|
| `nivel_educativo` | `id_nivel`, `nombre_nivel` | Primaria o secundaria. |
| `grado` | `id_grado`, `id_nivel`, `numero_grado` | Grado dentro de un nivel. |
| `seccion` | `id_seccion`, `id_grado`, `codigo_seccion` | Sección A o B de un grado. |
| `anio_academico` | `id_anio`, `anio`, fechas | Año escolar del escenario. |
| `periodo` | `id_periodo`, `id_anio`, fechas | Bimestre académico. |
| `estudiante` | `id_estudiante`, `codigo_estudiante`, nombres, apellidos | Registro ficticio del estudiante. |
| `docente` | `id_docente`, `codigo_docente`, nombres, apellidos | Registro ficticio del docente. |
| `curso` | `id_curso`, `id_nivel`, `nombre_curso` | Curso asociado a un nivel. |
| `matricula` | `id_matricula`, estudiante, sección, año | Matrícula anual del estudiante. |
| `asignacion_docente` | docente, curso, sección, año | Asignación académica. |
| `sesion_clase` | `id_sesion`, `id_periodo`, `fecha_sesion` | Sesión del calendario escolar. |
| `asistencia` | matrícula, sesión, estado | Asistencia del estudiante a una sesión. |
| `calificacion` | matrícula, asignación, período, nota | Nota final del curso en un bimestre. |
| `auditoria_datos` | proceso, tabla, conteos | Resultado resumido de una revisión. |
| `incidencia_datos` | tabla, registro, tipo, detalle | Hallazgo que requiere revisión. |

Los archivos CSV contienen las columnas de carga de cada tabla y conservan los nombres técnicos del esquema SQL.
