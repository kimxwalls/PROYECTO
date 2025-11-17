-- ============================================
-- SISTEMA DE GESTIÓN DE MANTENIMIENTO DE ACTIVOS
-- Base de datos MySQL
-- ============================================

CREATE DATABASE IF NOT EXISTS sistema_mantenimiento
CHARACTER SET utf8mb4
COLLATE utf8mb4_unicode_ci;

USE sistema_mantenimiento;

-- ============================================
-- 1. TABLA: usuarios
-- ============================================
CREATE TABLE usuarios (
    id_usuario INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    rol ENUM('admin', 'tecnico', 'supervisor', 'operador') NOT NULL DEFAULT 'operador',
    estado ENUM('activo', 'inactivo', 'suspendido') NOT NULL DEFAULT 'activo',
    fecha_creacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    fecha_actualizacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_email (email),
    INDEX idx_rol (rol),
    INDEX idx_estado (estado)
) ENGINE=InnoDB;

-- ============================================
-- 2. TABLA: activos
-- ============================================
CREATE TABLE activos (
    id_activo INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(150) NOT NULL,
    codigo_interno VARCHAR(50) NOT NULL UNIQUE,
    numero_serie VARCHAR(100),
    area VARCHAR(100),
    ubicacion VARCHAR(200),
    estado ENUM('operativo', 'mantenimiento', 'fuera_servicio', 'baja') NOT NULL DEFAULT 'operativo',
    foto_url VARCHAR(255),
    qr_codigo VARCHAR(255),
    descripcion TEXT,
    marca VARCHAR(100),
    modelo VARCHAR(100),
    fecha_registro TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    fecha_actualizacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_codigo_interno (codigo_interno),
    INDEX idx_area (area),
    INDEX idx_estado (estado)
) ENGINE=InnoDB;

-- ============================================
-- 3. TABLA: mantenimiento_programado
-- ============================================
CREATE TABLE mantenimiento_programado (
    id_mant_prog INT AUTO_INCREMENT PRIMARY KEY,
    id_activo INT NOT NULL,
    tipo ENUM('preventivo', 'predictivo') NOT NULL DEFAULT 'preventivo',
    fecha_programada DATE NOT NULL,
    frecuencia_dias INT,
    criterio_metrico ENUM('horas', 'km', 'ciclos', 'dias') DEFAULT 'dias',
    valor_umbral DECIMAL(10,2),
    descripcion TEXT,
    estado ENUM('pendiente', 'ejecutado', 'cancelado') NOT NULL DEFAULT 'pendiente',
    creado_por INT NOT NULL,
    fecha_creacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    fecha_actualizacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (id_activo) REFERENCES activos(id_activo) ON DELETE CASCADE,
    FOREIGN KEY (creado_por) REFERENCES usuarios(id_usuario) ON DELETE RESTRICT,
    INDEX idx_fecha_programada (fecha_programada),
    INDEX idx_estado (estado),
    INDEX idx_activo (id_activo)
) ENGINE=InnoDB;

-- ============================================
-- 4. TABLA: ordenes_trabajo
-- ============================================
CREATE TABLE ordenes_trabajo (
    id_ot INT AUTO_INCREMENT PRIMARY KEY,
    id_activo INT NOT NULL,
    tipo ENUM('correctivo', 'preventivo', 'predictivo', 'mejora') NOT NULL,
    descripcion_falla TEXT,
    estado ENUM('pendiente', 'en_proceso', 'completado', 'cancelado') NOT NULL DEFAULT 'pendiente',
    prioridad ENUM('baja', 'media', 'alta', 'urgente') DEFAULT 'media',
    fecha_creacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    fecha_inicio DATETIME,
    fecha_fin DATETIME,
    tecnico_asignado INT,
    tiempo_estimado_horas DECIMAL(5,2),
    costo_total DECIMAL(10,2) DEFAULT 0.00,
    observaciones TEXT,
    FOREIGN KEY (id_activo) REFERENCES activos(id_activo) ON DELETE CASCADE,
    FOREIGN KEY (tecnico_asignado) REFERENCES usuarios(id_usuario) ON DELETE SET NULL,
    INDEX idx_estado (estado),
    INDEX idx_tipo (tipo),
    INDEX idx_tecnico (tecnico_asignado),
    INDEX idx_fecha_creacion (fecha_creacion)
) ENGINE=InnoDB;

-- ============================================
-- 5. TABLA: checklist_items
-- ============================================
CREATE TABLE checklist_items (
    id_check INT AUTO_INCREMENT PRIMARY KEY,
    id_activo INT NOT NULL,
    descripcion VARCHAR(255) NOT NULL,
    obligatorio BOOLEAN DEFAULT FALSE,
    orden INT DEFAULT 0,
    categoria VARCHAR(100),
    fecha_creacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (id_activo) REFERENCES activos(id_activo) ON DELETE CASCADE,
    INDEX idx_activo (id_activo),
    INDEX idx_obligatorio (obligatorio)
) ENGINE=InnoDB;

-- ============================================
-- 6. TABLA: registros_mantenimiento
-- ============================================
CREATE TABLE registros_mantenimiento (
    id_reg_mant INT AUTO_INCREMENT PRIMARY KEY,
    id_ot INT NOT NULL,
    tecnico INT NOT NULL,
    fecha DATETIME NOT NULL,
    observaciones TEXT,
    firma_url VARCHAR(255),
    foto_evidencia_url VARCHAR(255),
    duracion_horas DECIMAL(5,2),
    resultado ENUM('exitoso', 'parcial', 'fallido') DEFAULT 'exitoso',
    fecha_creacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (id_ot) REFERENCES ordenes_trabajo(id_ot) ON DELETE CASCADE,
    FOREIGN KEY (tecnico) REFERENCES usuarios(id_usuario) ON DELETE RESTRICT,
    INDEX idx_ot (id_ot),
    INDEX idx_tecnico (tecnico),
    INDEX idx_fecha (fecha)
) ENGINE=InnoDB;

-- ============================================
-- 7. TABLA: repuestos
-- ============================================
CREATE TABLE repuestos (
    id_repuesto INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(150) NOT NULL,
    descripcion TEXT,
    codigo VARCHAR(50) UNIQUE,
    unidad ENUM('unidad', 'kg', 'litro', 'metro', 'caja', 'set') NOT NULL DEFAULT 'unidad',
    stock_actual DECIMAL(10,2) NOT NULL DEFAULT 0.00,
    stock_minimo DECIMAL(10,2) DEFAULT 0.00,
    precio_unitario DECIMAL(10,2) NOT NULL DEFAULT 0.00,
    proveedor VARCHAR(150),
    ubicacion_almacen VARCHAR(100),
    fecha_registro TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    fecha_actualizacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_codigo (codigo),
    INDEX idx_stock (stock_actual)
) ENGINE=InnoDB;

-- ============================================
-- 8. TABLA: repuestos_usados
-- ============================================
CREATE TABLE repuestos_usados (
    id_rep_usado INT AUTO_INCREMENT PRIMARY KEY,
    id_reg_mant INT NOT NULL,
    id_repuesto INT NOT NULL,
    cantidad DECIMAL(10,2) NOT NULL,
    costo_unitario DECIMAL(10,2) NOT NULL,
    costo_total DECIMAL(10,2) GENERATED ALWAYS AS (cantidad * costo_unitario) STORED,
    fecha_uso TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (id_reg_mant) REFERENCES registros_mantenimiento(id_reg_mant) ON DELETE CASCADE,
    FOREIGN KEY (id_repuesto) REFERENCES repuestos(id_repuesto) ON DELETE RESTRICT,
    INDEX idx_reg_mant (id_reg_mant),
    INDEX idx_repuesto (id_repuesto)
) ENGINE=InnoDB;

-- ============================================
-- 9. TABLA: notificaciones
-- ============================================
CREATE TABLE notificaciones (
    id_notificacion INT AUTO_INCREMENT PRIMARY KEY,
    id_usuario INT NOT NULL,
    titulo VARCHAR(200) NOT NULL,
    mensaje TEXT NOT NULL,
    tipo ENUM('mantenimiento', 'alerta', 'recordatorio', 'sistema', 'urgente') NOT NULL DEFAULT 'sistema',
    leido BOOLEAN DEFAULT FALSE,
    fecha_envio TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (id_usuario) REFERENCES usuarios(id_usuario) ON DELETE CASCADE,
    INDEX idx_usuario (id_usuario),
    INDEX idx_leido (leido),
    INDEX idx_fecha (fecha_envio)
) ENGINE=InnoDB;

-- ============================================
-- 10. TABLA: metricas_uso_activos
-- ============================================
CREATE TABLE metricas_uso_activos (
    id_met INT AUTO_INCREMENT PRIMARY KEY,
    id_activo INT NOT NULL,
    tipo ENUM('horas', 'km', 'ciclos', 'produccion') NOT NULL,
    valor_actual DECIMAL(12,2) NOT NULL,
    valor_anterior DECIMAL(12,2) DEFAULT 0.00,
    diferencia DECIMAL(12,2) GENERATED ALWAYS AS (valor_actual - valor_anterior) STORED,
    fecha_registro DATETIME NOT NULL,
    registrado_por INT,
    observaciones TEXT,
    FOREIGN KEY (id_activo) REFERENCES activos(id_activo) ON DELETE CASCADE,
    FOREIGN KEY (registrado_por) REFERENCES usuarios(id_usuario) ON DELETE SET NULL,
    INDEX idx_activo (id_activo),
    INDEX idx_tipo (tipo),
    INDEX idx_fecha (fecha_registro)
) ENGINE=InnoDB;

-- ============================================
-- DATOS DE EJEMPLO
-- ============================================

-- Insertar usuario administrador por defecto
INSERT INTO usuarios (nombre, email, password_hash, rol, estado) VALUES
('Administrador', 'admin@sistema.com', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'admin', 'activo'),
('Juan Técnico', 'tecnico@sistema.com', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'tecnico', 'activo');

-- Insertar activo de ejemplo
INSERT INTO activos (nombre, codigo_interno, numero_serie, area, ubicacion, estado) VALUES
('Compresor Principal A1', 'COMP-001', 'SN-2024-001', 'Producción', 'Planta Baja - Sector A', 'operativo'),
('Bomba Hidráulica B2', 'BOMB-002', 'SN-2024-002', 'Mantenimiento', 'Planta Alta - Sector B', 'operativo');

-- ============================================
-- VISTAS ÚTILES
-- ============================================

-- Vista de órdenes de trabajo activas
CREATE VIEW vw_ordenes_activas AS
SELECT 
    ot.id_ot,
    ot.tipo,
    a.nombre AS activo,
    a.codigo_interno,
    ot.estado,
    ot.prioridad,
    u.nombre AS tecnico,
    ot.fecha_creacion,
    ot.fecha_inicio
FROM ordenes_trabajo ot
JOIN activos a ON ot.id_activo = a.id_activo
LEFT JOIN usuarios u ON ot.tecnico_asignado = u.id_usuario
WHERE ot.estado IN ('pendiente', 'en_proceso');

-- Vista de stock bajo de repuestos
CREATE VIEW vw_repuestos_stock_bajo AS
SELECT 
    id_repuesto,
    nombre,
    codigo,
    stock_actual,
    stock_minimo,
    (stock_minimo - stock_actual) AS faltante,
    proveedor
FROM repuestos
WHERE stock_actual <= stock_minimo;

-- ============================================
-- TRIGGERS
-- ============================================

-- Trigger para actualizar stock al usar repuestos
DELIMITER $$
CREATE TRIGGER trg_actualizar_stock_repuestos
AFTER INSERT ON repuestos_usados
FOR EACH ROW
BEGIN
    UPDATE repuestos
    SET stock_actual = stock_actual - NEW.cantidad
    WHERE id_repuesto = NEW.id_repuesto;
END$$
DELIMITER ;

-- Trigger para crear notificación cuando stock es bajo
DELIMITER $$
CREATE TRIGGER trg_notificar_stock_bajo
AFTER UPDATE ON repuestos
FOR EACH ROW
BEGIN
    IF NEW.stock_actual <= NEW.stock_minimo AND OLD.stock_actual > OLD.stock_minimo THEN
        INSERT INTO notificaciones (id_usuario, titulo, mensaje, tipo)
        SELECT id_usuario, 
               'Stock Bajo de Repuesto',
               CONCAT('El repuesto "', NEW.nombre, '" tiene stock bajo. Stock actual: ', NEW.stock_actual),
               'alerta'
        FROM usuarios 
        WHERE rol IN ('admin', 'supervisor');
    END IF;
END$$
DELIMITER ;

-- ============================================
-- PROCEDIMIENTOS ALMACENADOS
-- ============================================

-- Procedimiento para crear orden de trabajo preventiva
DELIMITER $$
CREATE PROCEDURE sp_crear_ot_preventiva(
    IN p_id_activo INT,
    IN p_descripcion TEXT,
    IN p_tecnico INT
)
BEGIN
    INSERT INTO ordenes_trabajo (id_activo, tipo, descripcion_falla, tecnico_asignado, estado)
    VALUES (p_id_activo, 'preventivo', p_descripcion, p_tecnico, 'pendiente');
END$$
DELIMITER ;

-- ============================================
-- FIN DEL SCRIPT
-- ============================================