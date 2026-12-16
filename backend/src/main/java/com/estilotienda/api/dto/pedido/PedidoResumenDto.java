package com.estilotienda.api.dto.pedido;

import java.math.BigDecimal;
import java.time.LocalDateTime;

public record PedidoResumenDto(
        Long id,
        String numeroPedido,
        String estado,
        String estadoPago,
        String metodoPago,
        LocalDateTime fechaCreacion,
        int cantidadItems,
        BigDecimal total,
        String imagenPrincipal,
        String clienteNombre
) {
}
