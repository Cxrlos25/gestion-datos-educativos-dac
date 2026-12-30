USE bd_gestion_educativa_dac;

-- Dimensiones para el modelo semantico de Power BI
CREATE OR REPLACE VIEW vw_dim_estudiante AS
SELECT id_estudiante, codigo_estudiante, nombres, apellidos, fecha_nacimiento, estado
FROM estudiante;

CREATE OR REPLACE VIEW vw_dim_seccion AS
SELECT s.id_seccion, s.codigo_seccion, s.capacidad_referencial,
       g.id_grado, g.numero_grado, g.nombre_grado,
       n.id_nivel, n.nombre_nivel
FROM seccion s
JOIN grado g ON g.id_grado = s.id_grado
JOIN nivel_educativo n ON n.id_nivel = g.id_nivel;

CREATE OR REPLACE VIEW vw_dim_curso AS
SELECT c.id_curso, c.nombre_curso, n.id_nivel, n.nombre_nivel
FROM curso c
JOIN nivel_educativo n ON n.id_nivel = c.id_nivel;

CREATE OR REPLACE VIEW vw_dim_docente AS
SELECT id_docente, codigo_docente, nombres, apellidos, especialidad_referencial, estado
FROM docente;

CREATE OR REPLACE VIEW vw_dim_periodo AS
SELECT p.id_periodo, p.numero_periodo, p.nombre_periodo,
       p.fecha_inicio, p.fecha_fin, a.anio
FROM periodo p
JOIN anio_academico a ON a.id_anio = p.id_anio;

CREATE OR REPLACE VIEW vw_fact_matricula AS
SELECT m.id_matricula, m.id_estudiante, m.id_seccion, m.id_anio,
       m.fecha_matricula, m.estado
FROM matricula m;

CREATE OR REPLACE VIEW vw_fact_asistencia AS
SELECT a.id_asistencia, a.id_matricula, m.id_estudiante, m.id_seccion,
       sc.id_sesion, sc.fecha_sesion, sc.id_periodo, a.estado_asistencia
FROM asistencia a
JOIN matricula m ON m.id_matricula = a.id_matricula
JOIN sesion_clase sc ON sc.id_sesion = a.id_sesion;

CREATE OR REPLACE VIEW vw_fact_calificaciones AS
SELECT cal.id_calificacion, cal.id_matricula, m.id_estudiante, m.id_seccion,
       ad.id_curso, ad.id_docente, cal.id_periodo, cal.nota_final
FROM calificacion cal
JOIN matricula m ON m.id_matricula = cal.id_matricula
JOIN asignacion_docente ad ON ad.id_asignacion = cal.id_asignacion;

-- Vista de controles de calidad para la cuarta pagina del informe.
CREATE OR REPLACE VIEW vw_calidad_datos AS
SELECT 'CODIGOS_ESTUDIANTE_DUPLICADOS' AS control,
       (SELECT COUNT(*) FROM estudiante) AS registros_evaluados,
       (SELECT COUNT(*) FROM (
          SELECT codigo_estudiante FROM estudiante
          GROUP BY codigo_estudiante HAVING COUNT(*) > 1
        ) AS duplicados) AS incidencias
UNION ALL
SELECT 'MATRICULAS_DUPLICADAS_POR_ANIO',
       (SELECT COUNT(*) FROM matricula),
       (SELECT COUNT(*) FROM (
          SELECT id_estudiante, id_anio FROM matricula
          GROUP BY id_estudiante, id_anio HAVING COUNT(*) > 1
        ) AS duplicados)
UNION ALL
SELECT 'ASISTENCIAS_DUPLICADAS',
       (SELECT COUNT(*) FROM asistencia),
       (SELECT COUNT(*) FROM (
          SELECT id_matricula, id_sesion FROM asistencia
          GROUP BY id_matricula, id_sesion HAVING COUNT(*) > 1
        ) AS duplicados)
UNION ALL
SELECT 'CALIFICACIONES_FUERA_DE_ESCALA',
       (SELECT COUNT(*) FROM calificacion),
       (SELECT COUNT(*) FROM calificacion WHERE nota_final < 0 OR nota_final > 20)
UNION ALL
SELECT 'ESTUDIANTES_SIN_MATRICULA_2026',
       (SELECT COUNT(*) FROM estudiante),
       (SELECT COUNT(*) FROM estudiante e
        LEFT JOIN matricula m ON m.id_estudiante = e.id_estudiante AND m.id_anio = 2026
        WHERE m.id_matricula IS NULL)
UNION ALL
SELECT 'CURSOS_INCOMPATIBLES_CON_NIVEL',
       (SELECT COUNT(*) FROM asignacion_docente),
       (SELECT COUNT(*) FROM asignacion_docente ad
        JOIN curso c ON c.id_curso = ad.id_curso
        JOIN seccion s ON s.id_seccion = ad.id_seccion
        JOIN grado g ON g.id_grado = s.id_grado
        WHERE c.id_nivel <> g.id_nivel)
UNION ALL
SELECT 'SESIONES_DISTINTAS_A_180',
       180,
       ABS(180 - (SELECT COUNT(*) FROM sesion_clase))
UNION ALL
SELECT 'ASISTENCIAS_DISTINTAS_A_90000',
       90000,
       ABS(90000 - (SELECT COUNT(*) FROM asistencia))
UNION ALL
SELECT 'CALIFICACIONES_DISTINTAS_A_17600',
       17600,
       ABS(17600 - (SELECT COUNT(*) FROM calificacion));
