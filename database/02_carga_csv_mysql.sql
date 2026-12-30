-- Ejecutar despues de 01_esquema_mysql.sql.
-- Ejecutar desde la raiz del repositorio con LOCAL INFILE habilitado.
-- Los CSV usan UTF-8 sin BOM y fin de linea LF.
USE bd_gestion_educativa_dac;
LOAD DATA LOCAL INFILE 'datasets/niveles.csv' INTO TABLE nivel_educativo
CHARACTER SET utf8mb4 FIELDS TERMINATED BY ',' ENCLOSED BY '"' LINES TERMINATED BY '\n'
IGNORE 1 LINES (id_nivel, nombre_nivel);

LOAD DATA LOCAL INFILE 'datasets/grados.csv' INTO TABLE grado
CHARACTER SET utf8mb4 FIELDS TERMINATED BY ',' ENCLOSED BY '"' LINES TERMINATED BY '\n'
IGNORE 1 LINES (id_grado, id_nivel, numero_grado, nombre_grado);

LOAD DATA LOCAL INFILE 'datasets/secciones.csv' INTO TABLE seccion
CHARACTER SET utf8mb4 FIELDS TERMINATED BY ',' ENCLOSED BY '"' LINES TERMINATED BY '\n'
IGNORE 1 LINES (id_seccion, id_grado, codigo_seccion, capacidad_referencial);

LOAD DATA LOCAL INFILE 'datasets/anios_academicos.csv' INTO TABLE anio_academico
CHARACTER SET utf8mb4 FIELDS TERMINATED BY ',' ENCLOSED BY '"' LINES TERMINATED BY '\n'
IGNORE 1 LINES (id_anio, anio, @fecha_inicio, @fecha_fin, estado)
SET fecha_inicio = STR_TO_DATE(@fecha_inicio, '%Y-%m-%d'),
    fecha_fin = STR_TO_DATE(@fecha_fin, '%Y-%m-%d');

LOAD DATA LOCAL INFILE 'datasets/periodos.csv' INTO TABLE periodo
CHARACTER SET utf8mb4 FIELDS TERMINATED BY ',' ENCLOSED BY '"' LINES TERMINATED BY '\n'
IGNORE 1 LINES (id_periodo, id_anio, numero_periodo, nombre_periodo, @fecha_inicio, @fecha_fin)
SET fecha_inicio = STR_TO_DATE(@fecha_inicio, '%Y-%m-%d'),
    fecha_fin = STR_TO_DATE(@fecha_fin, '%Y-%m-%d');

LOAD DATA LOCAL INFILE 'datasets/estudiantes.csv' INTO TABLE estudiante
CHARACTER SET utf8mb4 FIELDS TERMINATED BY ',' ENCLOSED BY '"' LINES TERMINATED BY '\n'
IGNORE 1 LINES (id_estudiante, codigo_estudiante, nombres, apellidos, @fecha_nacimiento, estado)
SET fecha_nacimiento = STR_TO_DATE(@fecha_nacimiento, '%Y-%m-%d');

LOAD DATA LOCAL INFILE 'datasets/docentes.csv' INTO TABLE docente
CHARACTER SET utf8mb4 FIELDS TERMINATED BY ',' ENCLOSED BY '"' LINES TERMINATED BY '\n'
IGNORE 1 LINES (id_docente, codigo_docente, nombres, apellidos, especialidad_referencial, estado);

LOAD DATA LOCAL INFILE 'datasets/cursos.csv' INTO TABLE curso
CHARACTER SET utf8mb4 FIELDS TERMINATED BY ',' ENCLOSED BY '"' LINES TERMINATED BY '\n'
IGNORE 1 LINES (id_curso, id_nivel, nombre_curso, estado);

LOAD DATA LOCAL INFILE 'datasets/matriculas.csv' INTO TABLE matricula
CHARACTER SET utf8mb4 FIELDS TERMINATED BY ',' ENCLOSED BY '"' LINES TERMINATED BY '\n'
IGNORE 1 LINES (id_matricula, id_estudiante, id_seccion, id_anio, @fecha_matricula, estado)
SET fecha_matricula = STR_TO_DATE(@fecha_matricula, '%Y-%m-%d');

LOAD DATA LOCAL INFILE 'datasets/asignaciones_docentes.csv' INTO TABLE asignacion_docente
CHARACTER SET utf8mb4 FIELDS TERMINATED BY ',' ENCLOSED BY '"' LINES TERMINATED BY '\n'
IGNORE 1 LINES (id_asignacion, id_docente, id_curso, id_seccion, id_anio);

LOAD DATA LOCAL INFILE 'datasets/sesiones_clase.csv' INTO TABLE sesion_clase
CHARACTER SET utf8mb4 FIELDS TERMINATED BY ',' ENCLOSED BY '"' LINES TERMINATED BY '\n'
IGNORE 1 LINES (id_sesion, id_periodo, @fecha_sesion, numero_sesion, tipo_sesion)
SET fecha_sesion = STR_TO_DATE(@fecha_sesion, '%Y-%m-%d');

LOAD DATA LOCAL INFILE 'datasets/asistencias.csv' INTO TABLE asistencia
CHARACTER SET utf8mb4 FIELDS TERMINATED BY ',' ENCLOSED BY '"' LINES TERMINATED BY '\n'
IGNORE 1 LINES (id_asistencia, id_matricula, id_sesion, estado_asistencia, observacion);

LOAD DATA LOCAL INFILE 'datasets/calificaciones.csv' INTO TABLE calificacion
CHARACTER SET utf8mb4 FIELDS TERMINATED BY ',' ENCLOSED BY '"' LINES TERMINATED BY '\n'
IGNORE 1 LINES (id_calificacion, id_matricula, id_asignacion, id_periodo, nota_final);

