USE bd_gestion_educativa_dac;

-- 1. Verificar cantidad de estudiantes y matriculas
SELECT COUNT(*) AS total_estudiantes FROM estudiante;
SELECT COUNT(*) AS total_matriculas FROM matricula WHERE id_anio = 2026;

-- 2. Buscar codigos duplicados (debe devolver cero filas)
SELECT codigo_estudiante, COUNT(*) AS repeticiones
FROM estudiante
GROUP BY codigo_estudiante
HAVING COUNT(*) > 1;

-- 3. Calificaciones fuera de escala (debe devolver cero filas)
SELECT id_calificacion, nota_final
FROM calificacion
WHERE nota_final < 0 OR nota_final > 20;

-- 4. Asistencias duplicadas (debe devolver cero filas)
SELECT id_matricula, id_sesion, COUNT(*) AS repeticiones
FROM asistencia
GROUP BY id_matricula, id_sesion
HAVING COUNT(*) > 1;

-- 5. Cursos asignados a un nivel distinto al de la seccion (cero filas)
SELECT ad.id_asignacion, c.nombre_curso, g.nombre_grado
FROM asignacion_docente ad
JOIN curso c ON c.id_curso = ad.id_curso
JOIN seccion s ON s.id_seccion = ad.id_seccion
JOIN grado g ON g.id_grado = s.id_grado
WHERE c.id_nivel <> g.id_nivel;

-- 6. Estudiantes sin matricula 2026 (cero filas en este escenario)
SELECT e.id_estudiante, e.codigo_estudiante
FROM estudiante e
LEFT JOIN matricula m ON m.id_estudiante = e.id_estudiante AND m.id_anio = 2026
WHERE m.id_matricula IS NULL;

-- 7. Sesiones por bimestre: 45 por periodo
SELECT p.nombre_periodo, COUNT(sc.id_sesion) AS sesiones
FROM periodo p
LEFT JOIN sesion_clase sc ON sc.id_periodo = p.id_periodo
GROUP BY p.id_periodo, p.nombre_periodo
ORDER BY p.id_periodo;

-- 8. Cobertura de asistencia: 500 x 180 = 90,000
SELECT COUNT(*) AS registros_asistencia FROM asistencia;

-- 9. Calificaciones esperadas: 17,600
SELECT COUNT(*) AS registros_calificacion FROM calificacion;

-- 10. Resumen de calidad para auditoria
SELECT 'estudiante' AS tabla, COUNT(*) AS registros FROM estudiante
UNION ALL SELECT 'matricula', COUNT(*) FROM matricula
UNION ALL SELECT 'asistencia', COUNT(*) FROM asistencia
UNION ALL SELECT 'calificacion', COUNT(*) FROM calificacion;
