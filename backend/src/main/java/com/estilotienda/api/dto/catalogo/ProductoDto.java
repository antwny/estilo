package com.estilotienda.api.dto.catalogo;

import com.estilotienda.api.dominio.Producto;

import java.math.BigDecimal;
import java.util.List;

public record ProductoDto(
        Long id,
        String nombre,
        String descripcion,
        String sku,
        BigDecimal precio,
        BigDecimal precioOferta,
        BigDecimal precioEfectivo,
        boolean enOferta,
        int stock,
        boolean destacado,
        BigDecimal calificacionPromedio,
        int totalResenas,
        CategoriaDto categoria,
        List<ImagenDto> imagenes
) {
    public static ProductoDto desde(Producto producto) {
        return new ProductoDto(
                producto.getId(),
                producto.getNombre(),
                producto.getDescripcion(),
                producto.getSku(),
                producto.getPrecio(),
                producto.getPrecioOferta(),
                producto.precioEfectivo(),
                producto.enOferta(),
                producto.getStock(),
                producto.isDestacado(),
                producto.getCalificacionPromedio(),
                producto.getTotalResenas(),
                CategoriaDto.desde(producto.getCategoria()),
                producto.getImagenes().stream().map(ImagenDto::desde).toList()
        );
    }
}
