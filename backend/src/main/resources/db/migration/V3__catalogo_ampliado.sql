-- ============================================================
--  Estilo Tienda · Catálogo ampliado y lenguaje neutro
--  Dos prendas nuevas por categoría con imágenes verificadas.
--  También se ajustan nombres y textos heredados al español
--  neutro / peruano (camiseta, sudadera, casaca, talla, corte).
-- ============================================================

UPDATE categorias
SET descripcion = 'Prendas con estilo para todos los días, con materiales nobles y cortes cuidados.'
WHERE slug = 'mujer';

UPDATE productos
SET nombre = 'Camiseta de algodón pesado',
    descripcion = 'Camiseta de algodón peinado de 240 g, cuello redondo reforzado y corte relajado. Suavidad y durabilidad.'
WHERE sku = 'HOM-REM-007';

UPDATE productos
SET nombre = 'Sudadera con capucha',
    descripcion = 'Sudadera de franela con capucha doble y bolsillo canguro. Interior afelpado y puños elasticados.'
WHERE sku = 'HOM-BUZ-009';

UPDATE productos
SET nombre = 'Casaca bomber',
    descripcion = 'Casaca bomber en nylon repelente al agua, con cierre metálico y puños acanalados. Abrigo liviano.'
WHERE sku = 'HOM-CMP-010';

UPDATE productos
SET descripcion = 'Conjunto de dos piezas en algodón orgánico: sudadera con capucha y jogger. Libre de tinturas agresivas.'
WHERE sku = 'INF-CON-011';

UPDATE productos
SET nombre = 'Sudadera con capucha kids',
    descripcion = 'Sudadera de franela suave con capucha y bolsillo canguro. Colores vivos que resisten los lavados.'
WHERE sku = 'INF-BUZ-013';

UPDATE productos
SET nombre = 'Casaca rompevientos',
    descripcion = 'Casaca liviana rompevientos con capucha, cierre central y bolsillos con cierre. Ideal para días de lluvia.'
WHERE sku = 'INF-CMP-015';

UPDATE productos
SET descripcion = 'Blazer de sastrería en mezcla de lana, hombros estructurados y forro interior. Ideal para looks de oficina.'
WHERE sku = 'MUJ-BLA-004';

UPDATE productos
SET descripcion = 'Jean de denim rígido con tiro alto y pierna recta. Corte favorecedor y lavado azul medio.'
WHERE sku = 'MUJ-JEA-003';

UPDATE resenas
SET comentario = 'El lino es fresco y la caída es hermosa. Compré una talla más y quedó perfecto.'
WHERE producto_id = (SELECT id FROM productos WHERE sku = 'MUJ-VES-001')
  AND usuario_id = (SELECT id FROM usuarios WHERE email = 'lucia@demo.com');

UPDATE resenas
SET comentario = 'Excelente calidad de algodón, el corte es impecable.'
WHERE producto_id = (SELECT id FROM productos WHERE sku = 'HOM-CAM-006')
  AND usuario_id = (SELECT id FROM usuarios WHERE email = 'martin@demo.com');

UPDATE resenas
SET comentario = 'Buena camiseta, tela gruesa. La talla es amplia.'
WHERE producto_id = (SELECT id FROM productos WHERE sku = 'HOM-REM-007')
  AND usuario_id = (SELECT id FROM usuarios WHERE email = 'martin@demo.com');

UPDATE resenas
SET comentario = 'Ideal para el colegio, resiste los lavados.'
WHERE producto_id = (SELECT id FROM productos WHERE sku = 'INF-CON-011')
  AND usuario_id = (SELECT id FROM usuarios WHERE email = 'sofia@demo.com');

UPDATE resenas
SET comentario = 'Hermoso vestido, la talla viene justo.'
WHERE producto_id = (SELECT id FROM productos WHERE sku = 'INF-VES-012')
  AND usuario_id = (SELECT id FROM usuarios WHERE email = 'sofia@demo.com');

-- ---------- Mujer ----------
INSERT INTO productos (categoria_id, nombre, descripcion, sku, precio, precio_oferta, stock, destacado, activo, calificacion_promedio, total_resenas, fecha_creacion, fecha_actualizacion) VALUES
((SELECT id FROM categorias WHERE slug = 'mujer'), 'Vestido floral midi', 'Vestido midi de algodón con estampado floral, escote cruzado, manga corta y falda con vuelo. Fresco, femenino y fácil de combinar.', 'MUJ-VES-016', 179.00, 149.00, 18, TRUE, TRUE, 0, 0, NOW(), NOW()),
((SELECT id FROM categorias WHERE slug = 'mujer'), 'Casaca de jean', 'Casaca de denim de algodón rígido, corte relajado, bolsillos frontales y botones metálicos. Un clásico que combina con todo.', 'MUJ-CAS-017', 229.00, NULL, 14, FALSE, TRUE, 0, 0, NOW(), NOW());

-- ---------- Hombre ----------
INSERT INTO productos (categoria_id, nombre, descripcion, sku, precio, precio_oferta, stock, destacado, activo, calificacion_promedio, total_resenas, fecha_creacion, fecha_actualizacion) VALUES
((SELECT id FROM categorias WHERE slug = 'hombre'), 'Casaca de denim', 'Casaca de denim azul medio, corte regular, cuello camisero y bolsillos con solapa. Resistente y versátil para todo el año.', 'HOM-CAS-018', 259.00, NULL, 16, TRUE, TRUE, 0, 0, NOW(), NOW()),
((SELECT id FROM categorias WHERE slug = 'hombre'), 'Polo piqué', 'Polo de piqué de algodón, cuello con botones y corte entallado. Un básico fresco para el día a día.', 'HOM-POL-019', 89.00, NULL, 36, FALSE, TRUE, 0, 0, NOW(), NOW());

-- ---------- Infantil ----------
INSERT INTO productos (categoria_id, nombre, descripcion, sku, precio, precio_oferta, stock, destacado, activo, calificacion_promedio, total_resenas, fecha_creacion, fecha_actualizacion) VALUES
((SELECT id FROM categorias WHERE slug = 'infantil'), 'Polo piqué infantil', 'Polo de piqué suave para niños, cuello con botones y manga corta. Cómodo para el colegio y los juegos.', 'INF-POL-020', 59.00, NULL, 30, FALSE, TRUE, 0, 0, NOW(), NOW()),
((SELECT id FROM categorias WHERE slug = 'infantil'), 'Conjunto de sudadera y short', 'Conjunto de dos piezas con sudadera de capucha y short de algodón. Suave, liviano y pensado para moverse sin límites.', 'INF-CON-021', 99.00, 79.00, 24, TRUE, TRUE, 0, 0, NOW(), NOW());

-- ---------- Imágenes de las prendas nuevas ----------
INSERT INTO imagenes_producto (producto_id, url, orden) VALUES
((SELECT id FROM productos WHERE sku = 'MUJ-VES-016'), 'https://images.unsplash.com/photo-1602010069450-0a62034f235c?auto=format&fit=crop&w=900&q=80', 0),

((SELECT id FROM productos WHERE sku = 'MUJ-CAS-017'), 'https://images.unsplash.com/photo-1517841905240-472988babdf9?auto=format&fit=crop&w=900&q=80', 0),

((SELECT id FROM productos WHERE sku = 'HOM-CAS-018'), 'https://images.unsplash.com/photo-1555583743-991174c11425?auto=format&fit=crop&w=900&q=80', 0),
((SELECT id FROM productos WHERE sku = 'HOM-CAS-018'), 'https://images.unsplash.com/photo-1611312449408-fcece27cdbb7?auto=format&fit=crop&w=900&q=80', 1),

((SELECT id FROM productos WHERE sku = 'HOM-POL-019'), 'https://images.unsplash.com/photo-1625910513399-c9fcba54338c?auto=format&fit=crop&w=900&q=80', 0),
((SELECT id FROM productos WHERE sku = 'HOM-POL-019'), 'https://images.unsplash.com/photo-1625910513413-c23b8bb81cba?auto=format&fit=crop&w=900&q=80', 1),

((SELECT id FROM productos WHERE sku = 'INF-POL-020'), 'https://images.unsplash.com/photo-1603792273674-543a44863980?auto=format&fit=crop&w=900&q=80', 0),

((SELECT id FROM productos WHERE sku = 'INF-CON-021'), 'https://images.unsplash.com/photo-1608093602519-ccd31f515f83?auto=format&fit=crop&w=900&q=80', 0);
