-- Base de datos de AgroVerde (MySQL 8)
-- Para verla en MySQL Workbench: File > Import > Reverse Engineer MySQL Create Script,
-- elegir este archivo y marcar "Place imported objects on a diagram".
-- Relaciones IDENTIFICADORAS (linea continua): solo propiedad_miembro y cultivo_fase,
-- porque su llave primaria esta formada por sus dos llaves foraneas.
-- Todas las demas son NO identificadoras (linea punteada): cada tabla tiene su propio id.

CREATE DATABASE IF NOT EXISTS agroverde DEFAULT CHARACTER SET utf8mb4;
USE agroverde;

-- ============ CATALOGOS ============
CREATE TABLE rol (
  id_rol INT AUTO_INCREMENT PRIMARY KEY,
  nombre VARCHAR(45) NOT NULL
) ENGINE=InnoDB;

CREATE TABLE tipo_cultivo (
  id_tipo_cultivo INT AUTO_INCREMENT PRIMARY KEY,
  nombre VARCHAR(80) NOT NULL,
  validacion VARCHAR(100),
  recomendacion TEXT
) ENGINE=InnoDB;

CREATE TABLE fase_fenologica (
  id_fase_fenologica INT AUTO_INCREMENT PRIMARY KEY,
  nombre VARCHAR(80) NOT NULL,
  descripcion TEXT
) ENGINE=InnoDB;

CREATE TABLE tipo_reporte (
  id_tipo_reporte INT AUTO_INCREMENT PRIMARY KEY,
  nombre VARCHAR(80) NOT NULL
) ENGINE=InnoDB;

-- ============ USUARIOS Y PROPIEDADES ============
CREATE TABLE usuario (
  id_usuario INT AUTO_INCREMENT PRIMARY KEY,
  id_rol INT NOT NULL,
  nombre VARCHAR(255) NOT NULL,
  apellido VARCHAR(255),
  email VARCHAR(190) NOT NULL UNIQUE,
  telefono VARCHAR(255),
  contrasena VARCHAR(255) NOT NULL,
  sal VARCHAR(255),
  orden INT,
  datos_app JSON,
  CONSTRAINT fk_usuario_rol FOREIGN KEY (id_rol) REFERENCES rol (id_rol)
) ENGINE=InnoDB;

CREATE TABLE propiedad (
  id_propiedad INT AUTO_INCREMENT PRIMARY KEY,
  id_usuario INT NOT NULL,                -- dueno
  id_front INT,
  nombre VARCHAR(255) NOT NULL,
  tipo VARCHAR(255),
  zona VARCHAR(255),
  ubicacion VARCHAR(255),
  latitud DECIMAL(10,6),
  longitud DECIMAL(10,6),
  area DECIMAL(12,2),
  notas TEXT,
  habilitado TINYINT(1) DEFAULT 1,
  fecha_inhabilitado DATE,
  inhabilitado_por VARCHAR(255),
  orden INT,
  datos_app JSON,
  CONSTRAINT fk_propiedad_usuario FOREIGN KEY (id_usuario) REFERENCES usuario (id_usuario)
) ENGINE=InnoDB;

-- IDENTIFICADORA: un usuario esta una sola vez en cada propiedad
CREATE TABLE propiedad_miembro (
  id_propiedad INT NOT NULL,
  id_usuario INT NOT NULL,
  permisos JSON,
  PRIMARY KEY (id_propiedad, id_usuario),
  CONSTRAINT fk_miembro_propiedad FOREIGN KEY (id_propiedad) REFERENCES propiedad (id_propiedad),
  CONSTRAINT fk_miembro_usuario FOREIGN KEY (id_usuario) REFERENCES usuario (id_usuario)
) ENGINE=InnoDB;

CREATE TABLE invitacion (
  id_invitacion INT AUTO_INCREMENT PRIMARY KEY,
  id_propiedad INT NOT NULL,
  codigo VARCHAR(255) NOT NULL UNIQUE,
  correo VARCHAR(255),
  invitado_por VARCHAR(255),
  fecha DATE,
  usada TINYINT(1) DEFAULT 0,
  orden INT,
  datos_app JSON,
  CONSTRAINT fk_invitacion_propiedad FOREIGN KEY (id_propiedad) REFERENCES propiedad (id_propiedad)
) ENGINE=InnoDB;

-- ============ TERRENOS Y CULTIVOS ============
CREATE TABLE terreno (
  id_terreno INT AUTO_INCREMENT PRIMARY KEY,
  id_propiedad INT NOT NULL,
  id_front INT,
  nombre VARCHAR(255) NOT NULL,
  ubicacion VARCHAR(255),
  area DECIMAL(12,2),
  tipo_suelo VARCHAR(255),
  fuente_agua VARCHAR(255),
  caudal DECIMAL(12,2),
  zona VARCHAR(255),
  uso_anterior VARCHAR(255),
  habilitado TINYINT(1) DEFAULT 1,
  fecha_inhabilitado DATE,
  inhabilitado_por VARCHAR(255),
  orden INT,
  datos_app JSON,
  CONSTRAINT fk_terreno_propiedad FOREIGN KEY (id_propiedad) REFERENCES propiedad (id_propiedad)
) ENGINE=InnoDB;

CREATE TABLE historial_terreno (
  id_historial_terreno INT AUTO_INCREMENT PRIMARY KEY,
  id_terreno INT NOT NULL,
  orden INT,
  datos_app JSON,
  CONSTRAINT fk_histterreno_terreno FOREIGN KEY (id_terreno) REFERENCES terreno (id_terreno)
) ENGINE=InnoDB;

CREATE TABLE clima (
  id_clima INT AUTO_INCREMENT PRIMARY KEY,
  id_terreno INT NOT NULL,
  fecha DATE,
  temperatura DECIMAL(5,2),
  precipitacion DECIMAL(6,2),
  alertas VARCHAR(255),
  CONSTRAINT fk_clima_terreno FOREIGN KEY (id_terreno) REFERENCES terreno (id_terreno)
) ENGINE=InnoDB;

CREATE TABLE cultivo (
  id_cultivo INT AUTO_INCREMENT PRIMARY KEY,
  id_propiedad INT NOT NULL,
  id_front INT,
  id_terreno INT NOT NULL,
  id_tipo_cultivo INT NOT NULL,
  nombre VARCHAR(255) NOT NULL,
  terreno_nombre VARCHAR(255),
  etapa VARCHAR(255),
  estado VARCHAR(255),
  fecha_inicio DATE,
  fecha_cosecha DATE,
  area DECIMAL(12,2),
  rendimiento DECIMAL(12,2),
  temporada VARCHAR(255),
  seleccion_semilla VARCHAR(100),
  comparacion VARCHAR(255),
  latitud DECIMAL(10,6),
  longitud DECIMAL(10,6),
  notas TEXT,
  habilitado TINYINT(1) DEFAULT 1,
  fecha_inhabilitado DATE,
  inhabilitado_por VARCHAR(255),
  orden INT,
  datos_app JSON,
  CONSTRAINT fk_cultivo_propiedad FOREIGN KEY (id_propiedad) REFERENCES propiedad (id_propiedad),
  CONSTRAINT fk_cultivo_terreno FOREIGN KEY (id_terreno) REFERENCES terreno (id_terreno),
  CONSTRAINT fk_cultivo_tipo FOREIGN KEY (id_tipo_cultivo) REFERENCES tipo_cultivo (id_tipo_cultivo)
) ENGINE=InnoDB;

-- IDENTIFICADORA: cada cultivo pasa una vez por cada fase
CREATE TABLE cultivo_fase (
  id_cultivo INT NOT NULL,
  id_fase_fenologica INT NOT NULL,
  fecha_estimada DATE,
  fecha_real DATE,
  PRIMARY KEY (id_cultivo, id_fase_fenologica),
  CONSTRAINT fk_cultivofase_cultivo FOREIGN KEY (id_cultivo) REFERENCES cultivo (id_cultivo),
  CONSTRAINT fk_cultivofase_fase FOREIGN KEY (id_fase_fenologica) REFERENCES fase_fenologica (id_fase_fenologica)
) ENGINE=InnoDB;

-- ============ INSUMOS ============
CREATE TABLE proveedor (
  id_proveedor INT AUTO_INCREMENT PRIMARY KEY,
  id_propiedad INT NOT NULL,
  id_front INT,
  nombre VARCHAR(255) NOT NULL,
  telefono VARCHAR(255),
  correo VARCHAR(255),
  insumo_que_provee VARCHAR(255),
  habilitado TINYINT(1) DEFAULT 1,
  orden INT,
  datos_app JSON,
  CONSTRAINT fk_proveedor_propiedad FOREIGN KEY (id_propiedad) REFERENCES propiedad (id_propiedad)
) ENGINE=InnoDB;

CREATE TABLE insumo (
  id_insumo INT AUTO_INCREMENT PRIMARY KEY,
  id_propiedad INT NOT NULL,
  id_front INT,
  id_usuario INT,
  nombre VARCHAR(255) NOT NULL,
  categoria VARCHAR(255),
  cantidad_stock DECIMAL(12,2),
  unidad VARCHAR(255),
  minimo DECIMAL(12,2),
  precio DECIMAL(14,2),
  proveedor_nombre VARCHAR(255),
  fecha_llegada DATE,
  fecha_caducidad DATE,
  codigo_barras VARCHAR(255),
  habilitado TINYINT(1) DEFAULT 1,
  orden INT,
  datos_app JSON,
  UNIQUE KEY uq_insumo_codigo (id_propiedad, codigo_barras),
  CONSTRAINT fk_insumo_propiedad FOREIGN KEY (id_propiedad) REFERENCES propiedad (id_propiedad),
  CONSTRAINT fk_insumo_usuario FOREIGN KEY (id_usuario) REFERENCES usuario (id_usuario)
) ENGINE=InnoDB;

CREATE TABLE ingreso_insumo (
  id_ingreso INT AUTO_INCREMENT PRIMARY KEY,
  id_propiedad INT NOT NULL,
  id_front INT,
  id_insumo INT NOT NULL,
  id_proveedor INT,
  tipo VARCHAR(255),
  insumo_nombre VARCHAR(255),
  proveedor_nombre VARCHAR(255),
  cantidad DECIMAL(12,2),
  unidad VARCHAR(255),
  valor DECIMAL(14,2),
  fecha_ingreso DATE,
  motivo VARCHAR(255),
  orden INT,
  datos_app JSON,
  CONSTRAINT fk_ingreso_propiedad FOREIGN KEY (id_propiedad) REFERENCES propiedad (id_propiedad),
  CONSTRAINT fk_ingreso_insumo FOREIGN KEY (id_insumo) REFERENCES insumo (id_insumo),
  CONSTRAINT fk_ingreso_proveedor FOREIGN KEY (id_proveedor) REFERENCES proveedor (id_proveedor)
) ENGINE=InnoDB;

CREATE TABLE uso_insumo (
  id_uso INT AUTO_INCREMENT PRIMARY KEY,
  id_propiedad INT NOT NULL,
  id_front INT,
  id_cultivo INT NOT NULL,
  id_insumo INT NOT NULL,
  cultivo_nombre VARCHAR(255),
  insumo_nombre VARCHAR(255),
  cantidad_usada DECIMAL(12,2),
  unidad VARCHAR(255),
  fecha_uso DATE,
  observaciones TEXT,
  orden INT,
  datos_app JSON,
  CONSTRAINT fk_uso_propiedad FOREIGN KEY (id_propiedad) REFERENCES propiedad (id_propiedad),
  CONSTRAINT fk_uso_cultivo FOREIGN KEY (id_cultivo) REFERENCES cultivo (id_cultivo),
  CONSTRAINT fk_uso_insumo FOREIGN KEY (id_insumo) REFERENCES insumo (id_insumo)
) ENGINE=InnoDB;

-- ============ PLAGAS, REPORTES Y OTROS ============
CREATE TABLE plaga (
  id_plaga INT AUTO_INCREMENT PRIMARY KEY,
  id_propiedad INT NOT NULL,
  id_front INT,
  id_cultivo INT,
  id_usuario INT,
  nombre VARCHAR(255) NOT NULL,
  tipo VARCHAR(255),
  fecha DATE,
  ubicacion VARCHAR(255),
  estado VARCHAR(255),
  nivel_riesgo VARCHAR(45),
  notas TEXT,
  habilitado TINYINT(1) DEFAULT 1,
  orden INT,
  datos_app JSON,
  CONSTRAINT fk_plaga_propiedad FOREIGN KEY (id_propiedad) REFERENCES propiedad (id_propiedad),
  CONSTRAINT fk_plaga_cultivo FOREIGN KEY (id_cultivo) REFERENCES cultivo (id_cultivo),
  CONSTRAINT fk_plaga_usuario FOREIGN KEY (id_usuario) REFERENCES usuario (id_usuario)
) ENGINE=InnoDB;

CREATE TABLE reporte (
  id_reporte INT AUTO_INCREMENT PRIMARY KEY,
  id_propiedad INT NOT NULL,
  id_front INT,
  id_tipo_reporte INT NOT NULL,
  id_usuario INT,
  nombre VARCHAR(255) NOT NULL,
  fecha DATE,
  notas TEXT,
  habilitado TINYINT(1) DEFAULT 1,
  fecha_inhabilitado DATE,
  inhabilitado_por VARCHAR(255),
  orden INT,
  datos_app JSON,
  CONSTRAINT fk_reporte_propiedad FOREIGN KEY (id_propiedad) REFERENCES propiedad (id_propiedad),
  CONSTRAINT fk_reporte_tipo FOREIGN KEY (id_tipo_reporte) REFERENCES tipo_reporte (id_tipo_reporte),
  CONSTRAINT fk_reporte_usuario FOREIGN KEY (id_usuario) REFERENCES usuario (id_usuario)
) ENGINE=InnoDB;

CREATE TABLE evento_calendario (
  id_evento INT AUTO_INCREMENT PRIMARY KEY,
  id_propiedad INT NOT NULL,
  fecha DATE,
  titulo VARCHAR(255),
  orden INT,
  datos_app JSON,
  CONSTRAINT fk_evento_propiedad FOREIGN KEY (id_propiedad) REFERENCES propiedad (id_propiedad)
) ENGINE=InnoDB;

CREATE TABLE historial (
  id_historial INT AUTO_INCREMENT PRIMARY KEY,
  id_propiedad INT,
  titulo VARCHAR(255),
  detalle TEXT,
  tipo VARCHAR(255),
  modulo VARCHAR(255),
  fecha DATE,
  hora VARCHAR(255),
  usuario_nombre VARCHAR(255),
  correo VARCHAR(255),
  orden INT,
  datos_app JSON,
  CONSTRAINT fk_historial_propiedad FOREIGN KEY (id_propiedad) REFERENCES propiedad (id_propiedad)
) ENGINE=InnoDB;

CREATE TABLE notificacion (
  id_notificacion INT AUTO_INCREMENT PRIMARY KEY,
  id_usuario INT,
  titulo VARCHAR(255),
  detalle TEXT,
  leida TINYINT(1) DEFAULT 0,
  llave VARCHAR(255),
  fecha DATE,
  orden INT,
  datos_app JSON,
  CONSTRAINT fk_notificacion_usuario FOREIGN KEY (id_usuario) REFERENCES usuario (id_usuario)
) ENGINE=InnoDB;

CREATE TABLE mensaje_soporte (
  id_mensaje INT AUTO_INCREMENT PRIMARY KEY,
  id_usuario INT,
  orden INT,
  datos_app JSON,
  CONSTRAINT fk_mensaje_usuario FOREIGN KEY (id_usuario) REFERENCES usuario (id_usuario)
) ENGINE=InnoDB;

CREATE TABLE datos (
  clave VARCHAR(190) PRIMARY KEY,
  valor LONGTEXT,
  actualizado TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB;

INSERT INTO rol (nombre) VALUES ('Usuario');
INSERT INTO fase_fenologica (nombre) VALUES ('Siembra'),('Germinación'),('Crecimiento'),('Floración'),('Fructificación'),('Cosecha');
INSERT INTO tipo_reporte (nombre) VALUES ('Producción'),('Consumo de insumos'),('Plagas'),('Clima');
