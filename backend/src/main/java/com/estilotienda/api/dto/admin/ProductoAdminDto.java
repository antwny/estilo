package com.estilotienda.api.dto.admin;

import com.estilotienda.api.dominio.ImagenProducto;
import com.estilotienda.api.dominio.Producto;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.List;

public record ProductoAdminDto(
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
        boolean activo,
        Long categoriaId,
        String categoriaNombre,
        List<String> imagenes,
        BigDecimal calificacionPromedio,
        int totalResenas,
        LocalDateTime fechaCreacion
) {
    public static ProductoAdminDto desde(Producto producto) {
        return new ProductoAdminDto(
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
                producto.isActivo(),
                producto.getCategoria().getId(),
                producto.getCategoria().getNombre(),
                producto.getImagenes().stream().map(ImagenProducto::getUrl).toList(),
                producto.getCalificacionPromedio(),
                producto.getTotalResenas(),
                producto.getFechaCreacion()
        );
    }
}
