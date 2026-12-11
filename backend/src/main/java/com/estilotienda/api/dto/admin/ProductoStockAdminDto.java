package com.estilotienda.api.dto.admin;

import com.estilotienda.api.dominio.Producto;

public record ProductoStockAdminDto(
        Long id,
        String nombre,
        String sku,
        int stock,
        String imagenPrincipal,
        String categoriaNombre
) {
    public static ProductoStockAdminDto desde(Producto producto) {
        return new ProductoStockAdminDto(
                producto.getId(),
                producto.getNombre(),
                producto.getSku(),
                producto.getStock(),
                producto.imagenPrincipal(),
                producto.getCategoria().getNombre()
        );
    }
}
