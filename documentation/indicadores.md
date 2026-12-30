# Definición de indicadores

| Indicador | Cálculo | Consideración |
|---|---|---|
| Estudiantes matriculados | Conteo distinto de estudiantes con matrícula | Filtrar el año académico. |
| Promedio académico | Promedio de notas finales válidas | Excluir valores nulos. |
| Aprobación | Notas iguales o superiores a 11 / notas evaluadas | Umbral definido para la demostración. |
| Asistencia efectiva | (Presentes + tardanzas) / registros de asistencia | Una tardanza cuenta como presencia. |
| Puntualidad | Presentes / registros de asistencia | Una tardanza no cuenta como puntual. |
| Inasistencia justificada | Conteo de `FALTA_JUSTIFICADA` | Mostrar por separado. |
| Inasistencia no justificada | Conteo de `FALTA_INJUSTIFICADA` | Mostrar por separado. |
| Calidad de notas | Notas dentro de 0–20 / notas evaluadas | El esquema también aplica una restricción. |

## Criterios de interpretación

La tasa de asistencia efectiva incluye las tardanzas como presencia. La puntualidad se calcula por separado. El porcentaje de aprobación utiliza como unidad la calificación, no el estudiante. Para medir estudiantes aprobados debe definirse previamente si se exige aprobar todas las asignaturas o alcanzar un promedio mínimo.

Las categorías de desempeño y el umbral de 11/20 son convenciones analíticas de este prototipo. No sustituyen el reglamento ni los criterios oficiales de evaluación de una institución.
