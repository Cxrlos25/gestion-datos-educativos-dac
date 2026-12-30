-- Colegio Daniel Alcides Carrion
-- Esquema relacional de demostracion. MySQL 8.0+
-- Todos los registros del proyecto son sinteticos.

CREATE DATABASE IF NOT EXISTS bd_gestion_educativa_dac
  CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
USE bd_gestion_educativa_dac;

CREATE TABLE nivel_educativo (
  id_nivel TINYINT UNSIGNED PRIMARY KEY,
  nombre_nivel VARCHAR(30) NOT NULL UNIQUE
) ENGINE=InnoDB;

CREATE TABLE grado (
  id_grado TINYINT UNSIGNED PRIMARY KEY,
  id_nivel TINYINT UNSIGNED NOT NULL,
  numero_grado TINYINT UNSIGNED NOT NULL,
  nombre_grado VARCHAR(50) NOT NULL,
  CONSTRAINT fk_grado_nivel FOREIGN KEY (id_nivel) REFERENCES nivel_educativo(id_nivel),
  CONSTRAINT uq_grado_nivel_numero UNIQUE (id_nivel, numero_grado)
) ENGINE=InnoDB;

CREATE TABLE seccion (
  id_seccion TINYINT UNSIGNED PRIMARY KEY,
  id_grado TINYINT UNSIGNED NOT NULL,
  codigo_seccion CHAR(1) NOT NULL,
  capacidad_referencial TINYINT UNSIGNED NOT NULL,
  CONSTRAINT fk_seccion_grado FOREIGN KEY (id_grado) REFERENCES grado(id_grado),
  CONSTRAINT uq_seccion_grado_codigo UNIQUE (id_grado, codigo_seccion)
) ENGINE=InnoDB;

CREATE TABLE anio_academico (
  id_anio SMALLINT UNSIGNED PRIMARY KEY,
  anio SMALLINT UNSIGNED NOT NULL UNIQUE,
  fecha_inicio DATE NOT NULL,
  fecha_fin DATE NOT NULL,
  estado VARCHAR(20) NOT NULL,
  CONSTRAINT chk_anio_fechas CHECK (fecha_fin >= fecha_inicio)
) ENGINE=InnoDB;

CREATE TABLE periodo (
  id_periodo TINYINT UNSIGNED PRIMARY KEY,
  id_anio SMALLINT UNSIGNED NOT NULL,
  numero_periodo TINYINT UNSIGNED NOT NULL,
  nombre_periodo VARCHAR(30) NOT NULL,
  fecha_inicio DATE NOT NULL,
  fecha_fin DATE NOT NULL,
  CONSTRAINT fk_periodo_anio FOREIGN KEY (id_anio) REFERENCES anio_academico(id_anio),
  CONSTRAINT uq_periodo_anio_numero UNIQUE (id_anio, numero_periodo),
  CONSTRAINT chk_periodo_fechas CHECK (fecha_fin >= fecha_inicio),
  CONSTRAINT chk_periodo_numero CHECK (numero_periodo BETWEEN 1 AND 4)
) ENGINE=InnoDB;

CREATE TABLE estudiante (
  id_estudiante INT UNSIGNED PRIMARY KEY,
  codigo_estudiante VARCHAR(20) NOT NULL UNIQUE,
  nombres VARCHAR(100) NOT NULL,
  apellidos VARCHAR(100) NOT NULL,
  fecha_nacimiento DATE NOT NULL,
  estado VARCHAR(15) NOT NULL DEFAULT 'ACTIVO',
  INDEX idx_estudiante_apellidos (apellidos)
) ENGINE=InnoDB;

CREATE TABLE docente (
  id_docente SMALLINT UNSIGNED PRIMARY KEY,
  codigo_docente VARCHAR(20) NOT NULL UNIQUE,
  nombres VARCHAR(100) NOT NULL,
  apellidos VARCHAR(100) NOT NULL,
  especialidad_referencial VARCHAR(80),
  estado VARCHAR(15) NOT NULL DEFAULT 'ACTIVO'
) ENGINE=InnoDB;

CREATE TABLE curso (
  id_curso SMALLINT UNSIGNED PRIMARY KEY,
  id_nivel TINYINT UNSIGNED NOT NULL,
  nombre_curso VARCHAR(100) NOT NULL,
  estado VARCHAR(15) NOT NULL DEFAULT 'ACTIVO',
  CONSTRAINT fk_curso_nivel FOREIGN KEY (id_nivel) REFERENCES nivel_educativo(id_nivel),
  CONSTRAINT uq_curso_nivel_nombre UNIQUE (id_nivel, nombre_curso)
) ENGINE=InnoDB;

CREATE TABLE matricula (
  id_matricula INT UNSIGNED PRIMARY KEY,
  id_estudiante INT UNSIGNED NOT NULL,
  id_seccion TINYINT UNSIGNED NOT NULL,
  id_anio SMALLINT UNSIGNED NOT NULL,
  fecha_matricula DATE NOT NULL,
  estado VARCHAR(20) NOT NULL,
  CONSTRAINT fk_matricula_estudiante FOREIGN KEY (id_estudiante) REFERENCES estudiante(id_estudiante),
  CONSTRAINT fk_matricula_seccion FOREIGN KEY (id_seccion) REFERENCES seccion(id_seccion),
  CONSTRAINT fk_matricula_anio FOREIGN KEY (id_anio) REFERENCES anio_academico(id_anio),
  CONSTRAINT uq_matricula_estudiante_anio UNIQUE (id_estudiante, id_anio),
  INDEX idx_matricula_seccion_anio (id_seccion, id_anio)
) ENGINE=InnoDB;

CREATE TABLE asignacion_docente (
  id_asignacion INT UNSIGNED PRIMARY KEY,
  id_docente SMALLINT UNSIGNED NOT NULL,
  id_curso SMALLINT UNSIGNED NOT NULL,
  id_seccion TINYINT UNSIGNED NOT NULL,
  id_anio SMALLINT UNSIGNED NOT NULL,
  CONSTRAINT fk_asignacion_docente FOREIGN KEY (id_docente) REFERENCES docente(id_docente),
  CONSTRAINT fk_asignacion_curso FOREIGN KEY (id_curso) REFERENCES curso(id_curso),
  CONSTRAINT fk_asignacion_seccion FOREIGN KEY (id_seccion) REFERENCES seccion(id_seccion),
  CONSTRAINT fk_asignacion_anio FOREIGN KEY (id_anio) REFERENCES anio_academico(id_anio),
  CONSTRAINT uq_asignacion UNIQUE (id_curso, id_seccion, id_anio)
) ENGINE=InnoDB;

CREATE TABLE sesion_clase (
  id_sesion INT UNSIGNED PRIMARY KEY,
  id_periodo TINYINT UNSIGNED NOT NULL,
  fecha_sesion DATE NOT NULL,
  numero_sesion TINYINT UNSIGNED NOT NULL,
  tipo_sesion VARCHAR(20) NOT NULL DEFAULT 'REGULAR',
  CONSTRAINT fk_sesion_periodo FOREIGN KEY (id_periodo) REFERENCES periodo(id_periodo),
  CONSTRAINT uq_sesion_fecha UNIQUE (fecha_sesion),
  CONSTRAINT uq_sesion_periodo_numero UNIQUE (id_periodo, numero_sesion)
) ENGINE=InnoDB;

CREATE TABLE asistencia (
  id_asistencia INT UNSIGNED PRIMARY KEY,
  id_matricula INT UNSIGNED NOT NULL,
  id_sesion INT UNSIGNED NOT NULL,
  estado_asistencia VARCHAR(25) NOT NULL,
  observacion VARCHAR(250) NULL,
  CONSTRAINT fk_asistencia_matricula FOREIGN KEY (id_matricula) REFERENCES matricula(id_matricula),
  CONSTRAINT fk_asistencia_sesion FOREIGN KEY (id_sesion) REFERENCES sesion_clase(id_sesion),
  CONSTRAINT uq_asistencia_matricula_sesion UNIQUE (id_matricula, id_sesion),
  CONSTRAINT chk_asistencia_estado CHECK (
    estado_asistencia IN ('PRESENTE','TARDANZA','FALTA_JUSTIFICADA','FALTA_INJUSTIFICADA')
  ),
  INDEX idx_asistencia_sesion_estado (id_sesion, estado_asistencia)
) ENGINE=InnoDB;

CREATE TABLE calificacion (
  id_calificacion INT UNSIGNED PRIMARY KEY,
  id_matricula INT UNSIGNED NOT NULL,
  id_asignacion INT UNSIGNED NOT NULL,
  id_periodo TINYINT UNSIGNED NOT NULL,
  nota_final DECIMAL(4,1) NOT NULL,
  CONSTRAINT fk_calificacion_matricula FOREIGN KEY (id_matricula) REFERENCES matricula(id_matricula),
  CONSTRAINT fk_calificacion_asignacion FOREIGN KEY (id_asignacion) REFERENCES asignacion_docente(id_asignacion),
  CONSTRAINT fk_calificacion_periodo FOREIGN KEY (id_periodo) REFERENCES periodo(id_periodo),
  CONSTRAINT uq_calificacion UNIQUE (id_matricula, id_asignacion, id_periodo),
  CONSTRAINT chk_calificacion_nota CHECK (nota_final BETWEEN 0 AND 20),
  INDEX idx_calificacion_periodo (id_periodo)
) ENGINE=InnoDB;

CREATE TABLE auditoria_datos (
  id_auditoria BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  fecha_ejecucion DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  proceso VARCHAR(80) NOT NULL,
  tabla_revisada VARCHAR(80) NOT NULL,
  registros_evaluados INT UNSIGNED NOT NULL,
  incidencias_detectadas INT UNSIGNED NOT NULL,
  observacion VARCHAR(500)
) ENGINE=InnoDB;

CREATE TABLE incidencia_datos (
  id_incidencia BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  fecha_deteccion DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  tabla_origen VARCHAR(80) NOT NULL,
  registro_referencia VARCHAR(80),
  tipo_incidencia VARCHAR(80) NOT NULL,
  detalle VARCHAR(500) NOT NULL,
  estado VARCHAR(20) NOT NULL DEFAULT 'PENDIENTE'
) ENGINE=InnoDB;
