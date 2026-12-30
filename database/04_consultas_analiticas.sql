USE bd_gestion_educativa_dac;

-- Matricula por nivel
SELECT ne.nombre_nivel, COUNT(DISTINCT m.id_estudiante) AS estudiantes
FROM matricula m
JOIN seccion s ON s.id_seccion = m.id_seccion
JOIN grado g ON g.id_grado = s.id_grado
JOIN nivel_educativo ne ON ne.id_nivel = g.id_nivel
WHERE m.id_anio = 2026
GROUP BY ne.nombre_nivel;

-- Matricula por grado y seccion
SELECT ne.nombre_nivel, g.nombre_grado, s.codigo_seccion,
       COUNT(m.id_matricula) AS estudiantes
FROM seccion s
JOIN grado g ON g.id_grado = s.id_grado
JOIN nivel_educativo ne ON ne.id_nivel = g.id_nivel
LEFT JOIN matricula m ON m.id_seccion = s.id_seccion AND m.id_anio = 2026
GROUP BY ne.nombre_nivel, g.id_grado, g.nombre_grado, s.codigo_seccion
ORDER BY ne.id_nivel, g.numero_grado, s.codigo_seccion;

-- Promedio por curso y bimestre
SELECT c.nombre_curso, p.nombre_periodo,
       ROUND(AVG(cal.nota_final), 2) AS promedio
FROM calificacion cal
JOIN asignacion_docente ad ON ad.id_asignacion = cal.id_asignacion
JOIN curso c ON c.id_curso = ad.id_curso
JOIN periodo p ON p.id_periodo = cal.id_periodo
GROUP BY c.id_curso, c.nombre_curso, p.id_periodo, p.nombre_periodo
ORDER BY c.nombre_curso, p.id_periodo;

-- Aprobacion por nivel (umbral demostrativo: 11/20)
SELECT ne.nombre_nivel,
       COUNT(*) AS notas_evaluadas,
       SUM(cal.nota_final >= 11) AS notas_aprobatorias,
       ROUND(100 * SUM(cal.nota_final >= 11) / COUNT(*), 2) AS porcentaje_aprobacion
FROM calificacion cal
JOIN matricula m ON m.id_matricula = cal.id_matricula
JOIN seccion s ON s.id_seccion = m.id_seccion
JOIN grado g ON g.id_grado = s.id_grado
JOIN nivel_educativo ne ON ne.id_nivel = g.id_nivel
GROUP BY ne.nombre_nivel;

-- Asistencia por estado
SELECT a.estado_asistencia, COUNT(*) AS registros,
       ROUND(100 * COUNT(*) / (SELECT COUNT(*) FROM asistencia), 2) AS porcentaje
FROM asistencia a
GROUP BY a.estado_asistencia
ORDER BY registros DESC;

-- Tasa de asistencia institucional: presente + tardanza / sesiones registradas
SELECT ROUND(
  100 * SUM(estado_asistencia IN ('PRESENTE','TARDANZA')) / COUNT(*), 2
) AS tasa_asistencia
FROM asistencia;
