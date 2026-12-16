package com.estilotienda.api.dto.pedido;

import java.math.BigDecimal;

public record PedidoItemDto(
        Long id,
        Long productoId,
        String nombreProducto,
        String sku,
        String imagen,
        BigDecimal precioUnitario,
        int cantidad,
        BigDecimal subtotal
) {
}
