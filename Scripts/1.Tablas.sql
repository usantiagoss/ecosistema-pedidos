CREATE DATABASE IF NOT EXISTS TiendaVirtual
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_0900_ai_ci;

USE TiendaVirtual;

-- =========================
-- TABLAS BASE
-- =========================

CREATE TABLE IF NOT EXISTS roles (
  id_role INT AUTO_INCREMENT PRIMARY KEY,
  nombre VARCHAR(50) NOT NULL UNIQUE
) ENGINE=InnoDB;

INSERT IGNORE INTO roles(nombre) VALUES ('ADMIN'), ('CLIENTE');

CREATE TABLE IF NOT EXISTS usuarios (
  id_usuario BIGINT AUTO_INCREMENT PRIMARY KEY,
  email VARCHAR(150) NOT NULL UNIQUE,
  pass_hash VARCHAR(255) NOT NULL,
  nombre VARCHAR(120) NOT NULL,
  id_role INT NOT NULL,
  activo TINYINT(1) NOT NULL DEFAULT 1,
  creado_en TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  actualizado_en TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  FOREIGN KEY (id_role) REFERENCES roles(id_role)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS productos (
  id_producto BIGINT AUTO_INCREMENT PRIMARY KEY,
  sku VARCHAR(60) NOT NULL UNIQUE,
  nombre VARCHAR(150) NOT NULL,
  descripcion TEXT NULL,
  precio DECIMAL(12,2) NOT NULL,
  stock INT NOT NULL DEFAULT 0,
  activo TINYINT(1) NOT NULL DEFAULT 1,
  creado_en TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  actualizado_en TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS pedidos (
  id_pedido BIGINT AUTO_INCREMENT PRIMARY KEY,
  id_usuario BIGINT NOT NULL,
  estado ENUM('CREADO','PAGADO','CANCELADO','ENVIADO') NOT NULL DEFAULT 'CREADO',
  total DECIMAL(12,2) NOT NULL DEFAULT 0.00,
  creado_en TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  actualizado_en TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  FOREIGN KEY (id_usuario) REFERENCES usuarios(id_usuario),
  INDEX (id_usuario, creado_en)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS pedido_detalle (
  id_detalle BIGINT AUTO_INCREMENT PRIMARY KEY,
  id_pedido BIGINT NOT NULL,
  id_producto BIGINT NOT NULL,
  cantidad INT NOT NULL,
  precio_unit DECIMAL(12,2) NOT NULL,
  subtotal DECIMAL(12,2) NOT NULL,
  FOREIGN KEY (id_pedido) REFERENCES pedidos(id_pedido) ON DELETE CASCADE,
  FOREIGN KEY (id_producto) REFERENCES productos(id_producto),
  UNIQUE KEY uk_pedido_producto (id_pedido, id_producto)
) ENGINE=InnoDB;

-- =========================
-- AUDITORÍA
-- =========================

CREATE TABLE IF NOT EXISTS audit_log (
  id_audit BIGINT AUTO_INCREMENT PRIMARY KEY,
  evento VARCHAR(60) NOT NULL,              -- ej: 'USUARIO_LOGIN', 'PEDIDO_CREAR'
  actor_email VARCHAR(150) NULL,            -- quién lo hizo (email)
  ip_origen VARCHAR(45) NULL,               -- IPv4/IPv6 (lo pasa el backend)
  entidad VARCHAR(60) NULL,                 -- ej: 'pedidos'
  entidad_id VARCHAR(60) NULL,              -- ej: id_pedido
  detalle JSON NULL,                        -- info extra (segura)
  creado_en TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  INDEX (evento, creado_en),
  INDEX (actor_email, creado_en)
) ENGINE=InnoDB;