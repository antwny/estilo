-- ============================================================
--  Estilo Tienda · Datos iniciales
--  Catálogo de ropa: Mujer, Hombre e Infantil.
--  Usuarios demo (contraseñas indicadas en el README).
-- ============================================================

INSERT INTO usuarios (nombre, apellido, email, contrasena_hash, telefono, rol, activo, fecha_creacion, fecha_actualizacion) VALUES
('Ana', 'Gómez', 'admin@estilotienda.com', '$2y$10$j7LjqbkIA4U/hEKJL/7M2OFMqSJTiYPodwxrVDRYg0dO.hlL8fGjS', '+51 987 654 100', 'ADMIN', TRUE, NOW(), NOW()),
('Lucía', 'Martínez', 'lucia@demo.com', '$2y$10$QH0TEjI81c5b6I9yi0/aVOXG0VSTDNttkBjGV6sMxq/Q0PKWRpLMO', '+51 987 654 101', 'USUARIO', TRUE, NOW(), NOW()),
('Sofía', 'Fernández', 'sofia@demo.com', '$2y$10$QH0TEjI81c5b6I9yi0/aVOXG0VSTDNttkBjGV6sMxq/Q0PKWRpLMO', '+51 987 654 102', 'USUARIO', TRUE, NOW(), NOW()),
('Martín', 'Rossi', 'martin@demo.com', '$2y$10$QH0TEjI81c5b6I9yi0/aVOXG0VSTDNttkBjGV6sMxq/Q0PKWRpLMO', '+51 987 654 103', 'USUARIO', TRUE, NOW(), NOW());

INSERT INTO categorias (nombre, slug, descripcion, imagen_url, orden, activa) VALUES
('Mujer', 'mujer', 'Prendas con estilo para todos los días, con materiales nobles y calce cuidado.', 'https://images.unsplash.com/photo-1483985988355-763728e1935b?auto=format&fit=crop&w=1200&q=80', 1, TRUE),
('Hombre', 'hombre', 'Básicos de calidad y sastrería relajada para armar looks atemporales.', 'https://images.unsplash.com/photo-1503342217505-b0a15ec3261c?auto=format&fit=crop&w=1200&q=80', 2, TRUE),
('Infantil', 'infantil', 'Ropa cómoda y resistente, pensada para acompañar cada aventura.', 'https://images.unsplash.com/photo-1519238263530-99bdd11df2ea?auto=format&fit=crop&w=1200&q=80', 3, TRUE);

-- ---------- Mujer ----------
INSERT INTO productos (categoria_id, nombre, descripcion, sku, precio, precio_oferta, stock, destacado, activo, calificacion_promedio, total_resenas, fecha_creacion, fecha_actualizacion) VALUES
((SELECT id FROM categorias WHERE slug = 'mujer'), 'Vestido midi de lino', 'Vestido midi confeccionado en lino 100% natural, con escote redondo y cinturón de tela. Liviano y fresco para los días de calor.', 'MUJ-VES-001', 189.00, 149.00, 24, TRUE, TRUE, 0, 0, NOW(), NOW()),
((SELECT id FROM categorias WHERE slug = 'mujer'), 'Blusa de seda fluida', 'Blusa de seda con caída suave, manga larga y puño elástico. Un básico elegante que combina con todo.', 'MUJ-BLU-002', 129.00, NULL, 18, TRUE, TRUE, 0, 0, NOW(), NOW()),
((SELECT id FROM categorias WHERE slug = 'mujer'), 'Jean recto tiro alto', 'Jean de denim rígido con tiro alto y pierna recta. Calce favorecedor y lavado azul medio.', 'MUJ-JEA-003', 159.00, NULL, 32, FALSE, TRUE, 0, 0, NOW(), NOW()),
((SELECT id FROM categorias WHERE slug = 'mujer'), 'Blazer oversize', 'Blazer de sastrería en mezcla de lana, hombros estructurados y forrería interior. Ideal para looks de oficina.', 'MUJ-BLA-004', 289.00, NULL, 12, TRUE, TRUE, 0, 0, NOW(), NOW()),
((SELECT id FROM categorias WHERE slug = 'mujer'), 'Falda plisada satinada', 'Falda midi plisada en satén, cintura elástica y movimiento fluido. Perfecta para ocasiones especiales.', 'MUJ-FAL-005', 139.00, 109.00, 20, FALSE, TRUE, 0, 0, NOW(), NOW());

-- ---------- Hombre ----------
INSERT INTO productos (categoria_id, nombre, descripcion, sku, precio, precio_oferta, stock, destacado, activo, calificacion_promedio, total_resenas, fecha_creacion, fecha_actualizacion) VALUES
((SELECT id FROM categorias WHERE slug = 'hombre'), 'Camisa oxford', 'Camisa oxford de algodón, corte regular, cuello button-down y bolsillo frontal. Un clásico de todos los días.', 'HOM-CAM-006', 149.00, NULL, 28, TRUE, TRUE, 0, 0, NOW(), NOW()),
((SELECT id FROM categorias WHERE slug = 'hombre'), 'Remera de algodón pesado', 'Remera de algodón peinado 240 g, cuello redondo reforzado y calce relajado. Suavidad y durabilidad.', 'HOM-REM-007', 69.00, NULL, 60, TRUE, TRUE, 0, 0, NOW(), NOW()),
((SELECT id FROM categorias WHERE slug = 'hombre'), 'Pantalón chino', 'Pantalón chino de gabardina elástica, corte slim y bolsillos laterales. Comodidad formal para todos los días.', 'HOM-PAN-008', 139.00, 119.00, 26, FALSE, TRUE, 0, 0, NOW(), NOW()),
((SELECT id FROM categorias WHERE slug = 'hombre'), 'Buzo crew con capucha', 'Buzo de frisa con capucha doble y bolsillo canguro. Interior afelpado y puños elasticados.', 'HOM-BUZ-009', 129.00, NULL, 35, FALSE, TRUE, 0, 0, NOW(), NOW()),
((SELECT id FROM categorias WHERE slug = 'hombre'), 'Campera bomber', 'Campera bomber en nylon repelente al agua, con cierre metálico y puños acanalados. Abrigo liviano.', 'HOM-CMP-010', 299.00, NULL, 10, TRUE, TRUE, 0, 0, NOW(), NOW());

-- ---------- Infantil ----------
INSERT INTO productos (categoria_id, nombre, descripcion, sku, precio, precio_oferta, stock, destacado, activo, calificacion_promedio, total_resenas, fecha_creacion, fecha_actualizacion) VALUES
((SELECT id FROM categorias WHERE slug = 'infantil'), 'Conjunto de algodón orgánico', 'Conjunto de dos piezas en algodón orgánico: buzo con capucha y jogger. Libre de tinturas agresivas.', 'INF-CON-011', 89.00, NULL, 30, TRUE, TRUE, 0, 0, NOW(), NOW()),
((SELECT id FROM categorias WHERE slug = 'infantil'), 'Vestido floral', 'Vestido de algodón con estampado floral, manga corta y volados. Fresco y cómodo para jugar.', 'INF-VES-012', 79.00, 59.00, 22, FALSE, TRUE, 0, 0, NOW(), NOW()),
((SELECT id FROM categorias WHERE slug = 'infantil'), 'Buzo canguro kids', 'Buzo de frisa suave con capucha y bolsillo canguro. Colores vivos que resisten los lavados.', 'INF-BUZ-013', 69.00, NULL, 40, TRUE, TRUE, 0, 0, NOW(), NOW()),
((SELECT id FROM categorias WHERE slug = 'infantil'), 'Jean elastizado kids', 'Jean con cintura elastizada y rodillas reforzadas. Pensado para acompañar cada movimiento.', 'INF-JEA-014', 79.00, NULL, 25, FALSE, TRUE, 0, 0, NOW(), NOW()),
((SELECT id FROM categorias WHERE slug = 'infantil'), 'Campera rompeviento', 'Campera liviana rompeviento con capucha, cierre central y bolsillos con cierre. Ideal para días de lluvia.', 'INF-CMP-015', 119.00, NULL, 16, FALSE, TRUE, 0, 0, NOW(), NOW());

-- ---------- Imágenes ----------
INSERT INTO imagenes_producto (producto_id, url, orden) VALUES
((SELECT id FROM productos WHERE sku = 'MUJ-VES-001'), 'https://images.unsplash.com/photo-1595777457583-95e059d581b8?auto=format&fit=crop&w=900&q=80', 0),
((SELECT id FROM productos WHERE sku = 'MUJ-VES-001'), 'https://images.unsplash.com/photo-1490481651871-ab68de25d43d?auto=format&fit=crop&w=900&q=80', 1),

((SELECT id FROM productos WHERE sku = 'MUJ-BLU-002'), 'https://images.unsplash.com/photo-1485968579580-b6d095142e6e?auto=format&fit=crop&w=900&q=80', 0),
((SELECT id FROM productos WHERE sku = 'MUJ-BLU-002'), 'https://images.unsplash.com/photo-1483985988355-763728e1935b?auto=format&fit=crop&w=900&q=80', 1),

((SELECT id FROM productos WHERE sku = 'MUJ-JEA-003'), 'https://images.unsplash.com/photo-1541099649105-f69ad21f3246?auto=format&fit=crop&w=900&q=80', 0),
((SELECT id FROM productos WHERE sku = 'MUJ-JEA-003'), 'https://images.unsplash.com/photo-1475178626620-a4d074967452?auto=format&fit=crop&w=900&q=80', 1),

((SELECT id FROM productos WHERE sku = 'MUJ-BLA-004'), 'https://images.unsplash.com/photo-1591047139829-d91aecb6caea?auto=format&fit=crop&w=900&q=80', 0),
((SELECT id FROM productos WHERE sku = 'MUJ-BLA-004'), 'https://images.unsplash.com/photo-1548624149-f9b1859aa7d0?auto=format&fit=crop&w=900&q=80', 1),

((SELECT id FROM productos WHERE sku = 'MUJ-FAL-005'), 'https://images.unsplash.com/photo-1583496661160-fb5886a0aaaa?auto=format&fit=crop&w=900&q=80', 0),
((SELECT id FROM productos WHERE sku = 'MUJ-FAL-005'), 'https://images.unsplash.com/photo-1551163943-3f6a855d1153?auto=format&fit=crop&w=900&q=80', 1),

((SELECT id FROM productos WHERE sku = 'HOM-CAM-006'), 'https://images.unsplash.com/photo-1596755094514-f87e34085b2c?auto=format&fit=crop&w=900&q=80', 0),
((SELECT id FROM productos WHERE sku = 'HOM-CAM-006'), 'https://images.unsplash.com/photo-1602810318383-e386cc2a3ccf?auto=format&fit=crop&w=900&q=80', 1),

((SELECT id FROM productos WHERE sku = 'HOM-REM-007'), 'https://images.unsplash.com/photo-1521572163474-6864f9cf17ab?auto=format&fit=crop&w=900&q=80', 0),
((SELECT id FROM productos WHERE sku = 'HOM-REM-007'), 'https://images.unsplash.com/photo-1583743814966-8936f5b7be1a?auto=format&fit=crop&w=900&q=80', 1),

((SELECT id FROM productos WHERE sku = 'HOM-PAN-008'), 'https://images.unsplash.com/photo-1473966968600-fa801b869a1a?auto=format&fit=crop&w=900&q=80', 0),
((SELECT id FROM productos WHERE sku = 'HOM-PAN-008'), 'https://images.unsplash.com/photo-1506629082955-511b1aa562c8?auto=format&fit=crop&w=900&q=80', 1),

((SELECT id FROM productos WHERE sku = 'HOM-BUZ-009'), 'https://images.unsplash.com/photo-1556821840-3a63f95609a7?auto=format&fit=crop&w=900&q=80', 0),
((SELECT id FROM productos WHERE sku = 'HOM-BUZ-009'), 'https://images.unsplash.com/photo-1578681994506-b8f463449011?auto=format&fit=crop&w=900&q=80', 1),

((SELECT id FROM productos WHERE sku = 'HOM-CMP-010'), 'https://images.unsplash.com/photo-1551028719-00167b16eac5?auto=format&fit=crop&w=900&q=80', 0),
((SELECT id FROM productos WHERE sku = 'HOM-CMP-010'), 'https://images.unsplash.com/photo-1592878904946-b3cd8ae243d0?auto=format&fit=crop&w=900&q=80', 1),

((SELECT id FROM productos WHERE sku = 'INF-CON-011'), 'https://images.unsplash.com/photo-1519238263530-99bdd11df2ea?auto=format&fit=crop&w=900&q=80', 0),
((SELECT id FROM productos WHERE sku = 'INF-CON-011'), 'https://images.unsplash.com/photo-1471286174890-9c112ffca5b4?auto=format&fit=crop&w=900&q=80', 1),

((SELECT id FROM productos WHERE sku = 'INF-VES-012'), 'https://images.unsplash.com/photo-1503919545889-aef636e10ad4?auto=format&fit=crop&w=900&q=80', 0),
((SELECT id FROM productos WHERE sku = 'INF-VES-012'), 'https://images.unsplash.com/photo-1519457431-44ccd64a579b?auto=format&fit=crop&w=900&q=80', 1),

((SELECT id FROM productos WHERE sku = 'INF-BUZ-013'), 'https://images.unsplash.com/photo-1519457431-44ccd64a579b?auto=format&fit=crop&w=900&q=80', 0),
((SELECT id FROM productos WHERE sku = 'INF-BUZ-013'), 'https://images.unsplash.com/photo-1514090458221-65bb69cf63e6?auto=format&fit=crop&w=900&q=80', 1),

((SELECT id FROM productos WHERE sku = 'INF-JEA-014'), 'https://images.unsplash.com/photo-1471286174890-9c112ffca5b4?auto=format&fit=crop&w=900&q=80', 0),
((SELECT id FROM productos WHERE sku = 'INF-JEA-014'), 'https://images.unsplash.com/photo-1519238263530-99bdd11df2ea?auto=format&fit=crop&w=900&q=80', 1),

((SELECT id FROM productos WHERE sku = 'INF-CMP-015'), 'https://images.unsplash.com/photo-1522771930-78848d9293e8?auto=format&fit=crop&w=900&q=80', 0),
((SELECT id FROM productos WHERE sku = 'INF-CMP-015'), 'https://images.unsplash.com/photo-1503919545889-aef636e10ad4?auto=format&fit=crop&w=900&q=80', 1);

-- ---------- Reseñas ----------
INSERT INTO resenas (producto_id, usuario_id, calificacion, comentario, fecha_creacion) VALUES
((SELECT id FROM productos WHERE sku = 'MUJ-VES-001'), (SELECT id FROM usuarios WHERE email = 'lucia@demo.com'), 5, 'El lino es fresco y la caída es hermosa. Pedí un talle más y quedó perfecto.', NOW()),
((SELECT id FROM productos WHERE sku = 'MUJ-VES-001'), (SELECT id FROM usuarios WHERE email = 'sofia@demo.com'), 4, 'Muy lindo, aunque el color es un poco más claro que en la foto.', NOW()),
((SELECT id FROM productos WHERE sku = 'MUJ-BLA-004'), (SELECT id FROM usuarios WHERE email = 'sofia@demo.com'), 5, 'La uso para trabajar y eleva cualquier outfit.', NOW()),
((SELECT id FROM productos WHERE sku = 'HOM-CAM-006'), (SELECT id FROM usuarios WHERE email = 'martin@demo.com'), 5, 'Excelente calidad de algodón, el calce es impecable.', NOW()),
((SELECT id FROM productos WHERE sku = 'HOM-CAM-006'), (SELECT id FROM usuarios WHERE email = 'lucia@demo.com'), 4, 'Le regalé a mi pareja y le encantó.', NOW()),
((SELECT id FROM productos WHERE sku = 'HOM-REM-007'), (SELECT id FROM usuarios WHERE email = 'martin@demo.com'), 4, 'Buena remera, tela gruesa. El talle es amplio.', NOW()),
((SELECT id FROM productos WHERE sku = 'INF-CON-011'), (SELECT id FROM usuarios WHERE email = 'lucia@demo.com'), 5, 'A mi hija le encantó, la tela es suavísima.', NOW()),
((SELECT id FROM productos WHERE sku = 'INF-CON-011'), (SELECT id FROM usuarios WHERE email = 'sofia@demo.com'), 5, 'Ideal para el jardín, resiste los lavados.', NOW()),
((SELECT id FROM productos WHERE sku = 'INF-VES-012'), (SELECT id FROM usuarios WHERE email = 'sofia@demo.com'), 4, 'Hermoso vestido, el talle viene justo.', NOW()),
((SELECT id FROM productos WHERE sku = 'INF-CMP-015'), (SELECT id FROM usuarios WHERE email = 'martin@demo.com'), 5, 'Muy práctica y liviana, la usa todos los días.', NOW());

UPDATE productos SET
    calificacion_promedio = COALESCE((SELECT ROUND(AVG(r.calificacion), 2) FROM resenas r WHERE r.producto_id = productos.id), 0),
    total_resenas = (SELECT COUNT(*) FROM resenas r WHERE r.producto_id = productos.id);

-- ---------- Favoritos de la cuenta demo ----------
INSERT INTO favoritos (usuario_id, producto_id, fecha_creacion) VALUES
((SELECT id FROM usuarios WHERE email = 'lucia@demo.com'), (SELECT id FROM productos WHERE sku = 'MUJ-VES-001'), NOW()),
((SELECT id FROM usuarios WHERE email = 'lucia@demo.com'), (SELECT id FROM productos WHERE sku = 'HOM-REM-007'), NOW());

-- ---------- Direcciones de la cuenta demo ----------
INSERT INTO direcciones (usuario_id, alias, destinatario, telefono, calle, numero, piso_departamento, ciudad, provincia, codigo_postal, pais, predeterminada) VALUES
((SELECT id FROM usuarios WHERE email = 'lucia@demo.com'), 'Casa', 'Lucía Martínez', '+51 987 654 101', 'Av. Larco', '1234', '4° B', 'Lima', 'Lima', '15074', 'Perú', TRUE),
((SELECT id FROM usuarios WHERE email = 'lucia@demo.com'), 'Trabajo', 'Lucía Martínez', '+51 987 654 101', 'Av. Javier Prado Este', '5678', 'Piso 8', 'Lima', 'Lima', '15046', 'Perú', FALSE);
