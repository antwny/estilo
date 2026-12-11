package com.estilotienda.api.dto.carrito;

import java.math.BigDecimal;

public record CarritoItemDto(
        Long id,
        Long productoId,
        String nombre,
        String sku,
        String imagen,
        BigDecimal precioUnitario,
        BigDecimal precioAnterior,
        int cantidad,
        int stockDisponible,
        BigDecimal subtotal
) {
}
