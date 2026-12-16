package com.estilotienda.api.dto.pedido;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.List;

public record PedidoDto(
        Long id,
        String numeroPedido,
        String estado,
        String metodoPago,
        String estadoPago,
        LocalDateTime fechaCreacion,
        BigDecimal subtotal,
        BigDecimal costoEnvio,
        BigDecimal total,
        DireccionEnvioDto envio,
        List<PedidoItemDto> items,
        PagoDto pago,
        String notas,
        String clienteNombre,
        String clienteEmail
) {
}
