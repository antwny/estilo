-- ============================================================
--  Estilo Tienda · Esquema de base de datos (MySQL 8 / H2)
--  Nombres de tablas y columnas en español.
-- ============================================================

CREATE TABLE usuarios (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(80) NOT NULL,
    apellido VARCHAR(80) NOT NULL,
    email VARCHAR(160) NOT NULL,
    contrasena_hash VARCHAR(255) NOT NULL,
    telefono VARCHAR(40),
    rol VARCHAR(20) NOT NULL DEFAULT 'USUARIO',
    activo BOOLEAN NOT NULL DEFAULT TRUE,
    fecha_creacion DATETIME(6) NOT NULL,
    fecha_actualizacion DATETIME(6) NOT NULL,
    CONSTRAINT uk_usuarios_email UNIQUE (email)
);

CREATE TABLE categorias (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(80) NOT NULL,
    slug VARCHAR(100) NOT NULL,
    descripcion VARCHAR(300),
    imagen_url VARCHAR(500),
    orden INT NOT NULL DEFAULT 0,
    activa BOOLEAN NOT NULL DEFAULT TRUE,
    CONSTRAINT uk_categorias_slug UNIQUE (slug)
);

CREATE TABLE productos (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    categoria_id BIGINT NOT NULL,
    nombre VARCHAR(160) NOT NULL,
    descripcion VARCHAR(2000) NOT NULL,
    sku VARCHAR(40) NOT NULL,
    precio DECIMAL(12,2) NOT NULL,
    precio_oferta DECIMAL(12,2),
    stock INT NOT NULL DEFAULT 0,
    destacado BOOLEAN NOT NULL DEFAULT FALSE,
    activo BOOLEAN NOT NULL DEFAULT TRUE,
    calificacion_promedio DECIMAL(3,2) NOT NULL DEFAULT 0,
    total_resenas INT NOT NULL DEFAULT 0,
    fecha_creacion DATETIME(6) NOT NULL,
    fecha_actualizacion DATETIME(6) NOT NULL,
    CONSTRAINT uk_productos_sku UNIQUE (sku),
    CONSTRAINT fk_productos_categoria FOREIGN KEY (categoria_id) REFERENCES categorias (id)
);
CREATE INDEX idx_productos_categoria ON productos (categoria_id);
CREATE INDEX idx_productos_activo ON productos (activo);

CREATE TABLE imagenes_producto (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    producto_id BIGINT NOT NULL,
    url VARCHAR(500) NOT NULL,
    orden INT NOT NULL DEFAULT 0,
    CONSTRAINT fk_imagenes_producto FOREIGN KEY (producto_id) REFERENCES productos (id) ON DELETE CASCADE
);
CREATE INDEX idx_imagenes_producto ON imagenes_producto (producto_id);

CREATE TABLE direcciones (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    usuario_id BIGINT NOT NULL,
    alias VARCHAR(60) NOT NULL,
    destinatario VARCHAR(120) NOT NULL,
    telefono VARCHAR(40) NOT NULL,
    calle VARCHAR(160) NOT NULL,
    numero VARCHAR(20) NOT NULL,
    piso_departamento VARCHAR(60),
    ciudad VARCHAR(100) NOT NULL,
    provincia VARCHAR(100) NOT NULL,
    codigo_postal VARCHAR(20) NOT NULL,
    pais VARCHAR(80) NOT NULL,
    predeterminada BOOLEAN NOT NULL DEFAULT FALSE,
    CONSTRAINT fk_direcciones_usuario FOREIGN KEY (usuario_id) REFERENCES usuarios (id) ON DELETE CASCADE
);
CREATE INDEX idx_direcciones_usuario ON direcciones (usuario_id);

CREATE TABLE carrito_items (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    usuario_id BIGINT NOT NULL,
    producto_id BIGINT NOT NULL,
    cantidad INT NOT NULL,
    fecha_creacion DATETIME(6) NOT NULL,
    CONSTRAINT uk_carrito_usuario_producto UNIQUE (usuario_id, producto_id),
    CONSTRAINT fk_carrito_usuario FOREIGN KEY (usuario_id) REFERENCES usuarios (id) ON DELETE CASCADE,
    CONSTRAINT fk_carrito_producto FOREIGN KEY (producto_id) REFERENCES productos (id)
);

CREATE TABLE pedidos (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    numero_pedido VARCHAR(30) NOT NULL,
    usuario_id BIGINT NOT NULL,
    estado VARCHAR(30) NOT NULL,
    metodo_pago VARCHAR(30) NOT NULL,
    estado_pago VARCHAR(30) NOT NULL,
    subtotal DECIMAL(12,2) NOT NULL,
    costo_envio DECIMAL(12,2) NOT NULL,
    total DECIMAL(12,2) NOT NULL,
    envio_nombre VARCHAR(120) NOT NULL,
    envio_telefono VARCHAR(40) NOT NULL,
    envio_calle VARCHAR(160) NOT NULL,
    envio_numero VARCHAR(20) NOT NULL,
    envio_piso_departamento VARCHAR(60),
    envio_ciudad VARCHAR(100) NOT NULL,
    envio_provincia VARCHAR(100) NOT NULL,
    envio_codigo_postal VARCHAR(20) NOT NULL,
    envio_pais VARCHAR(80) NOT NULL,
    notas VARCHAR(500),
    fecha_creacion DATETIME(6) NOT NULL,
    fecha_actualizacion DATETIME(6) NOT NULL,
    CONSTRAINT uk_pedidos_numero UNIQUE (numero_pedido),
    CONSTRAINT fk_pedidos_usuario FOREIGN KEY (usuario_id) REFERENCES usuarios (id)
);
CREATE INDEX idx_pedidos_usuario ON pedidos (usuario_id);
CREATE INDEX idx_pedidos_estado ON pedidos (estado);

CREATE TABLE pedido_items (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    pedido_id BIGINT NOT NULL,
    producto_id BIGINT,
    nombre_producto VARCHAR(160) NOT NULL,
    sku VARCHAR(40) NOT NULL,
    precio_unitario DECIMAL(12,2) NOT NULL,
    cantidad INT NOT NULL,
    subtotal DECIMAL(12,2) NOT NULL,
    CONSTRAINT fk_pedido_items_pedido FOREIGN KEY (pedido_id) REFERENCES pedidos (id) ON DELETE CASCADE,
    CONSTRAINT fk_pedido_items_producto FOREIGN KEY (producto_id) REFERENCES productos (id)
);
CREATE INDEX idx_pedido_items_pedido ON pedido_items (pedido_id);

CREATE TABLE pagos (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    pedido_id BIGINT NOT NULL,
    referencia VARCHAR(60) NOT NULL,
    metodo VARCHAR(30) NOT NULL,
    estado VARCHAR(30) NOT NULL,
    monto DECIMAL(12,2) NOT NULL,
    mensaje VARCHAR(255),
    fecha_creacion DATETIME(6) NOT NULL,
    CONSTRAINT uk_pagos_pedido UNIQUE (pedido_id),
    CONSTRAINT fk_pagos_pedido FOREIGN KEY (pedido_id) REFERENCES pedidos (id) ON DELETE CASCADE
);

CREATE TABLE resenas (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    producto_id BIGINT NOT NULL,
    usuario_id BIGINT NOT NULL,
    calificacion INT NOT NULL,
    comentario VARCHAR(1000),
    fecha_creacion DATETIME(6) NOT NULL,
    CONSTRAINT uk_resenas_producto_usuario UNIQUE (producto_id, usuario_id),
    CONSTRAINT ck_resenas_calificacion CHECK (calificacion BETWEEN 1 AND 5),
    CONSTRAINT fk_resenas_producto FOREIGN KEY (producto_id) REFERENCES productos (id) ON DELETE CASCADE,
    CONSTRAINT fk_resenas_usuario FOREIGN KEY (usuario_id) REFERENCES usuarios (id) ON DELETE CASCADE
);
CREATE INDEX idx_resenas_producto ON resenas (producto_id);

CREATE TABLE favoritos (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    usuario_id BIGINT NOT NULL,
    producto_id BIGINT NOT NULL,
    fecha_creacion DATETIME(6) NOT NULL,
    CONSTRAINT uk_favoritos_usuario_producto UNIQUE (usuario_id, producto_id),
    CONSTRAINT fk_favoritos_usuario FOREIGN KEY (usuario_id) REFERENCES usuarios (id) ON DELETE CASCADE,
    CONSTRAINT fk_favoritos_producto FOREIGN KEY (producto_id) REFERENCES productos (id) ON DELETE CASCADE
);
