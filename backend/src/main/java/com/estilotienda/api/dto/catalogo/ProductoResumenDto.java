package com.estilotienda.api.dto.catalogo;

import com.estilotienda.api.dominio.Producto;

import java.math.BigDecimal;

public record ProductoResumenDto(
        Long id,
        String nombre,
        String sku,
        BigDecimal precio,
        BigDecimal precioOferta,
        BigDecimal precioEfectivo,
        boolean enOferta,
        String imagenPrincipal,
        BigDecimal calificacionPromedio,
        int totalResenas,
        boolean destacado,
        int stock
) {
    public static ProductoResumenDto desde(Producto producto) {
        return new ProductoResumenDto(
                producto.getId(),
                producto.getNombre(),
                producto.getSku(),
                producto.getPrecio(),
                producto.getPrecioOferta(),
                producto.precioEfectivo(),
                producto.enOferta(),
                producto.imagenPrincipal(),
                producto.getCalificacionPromedio(),
                producto.getTotalResenas(),
                producto.isDestacado(),
                producto.getStock()
        );
    }
}
