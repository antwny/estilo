package com.estilotienda.api.dto.pedido;

import java.math.BigDecimal;
import java.time.LocalDateTime;

public record PagoDto(
        Long id,
        String referencia,
        String metodo,
        String estado,
        BigDecimal monto,
        String mensaje,
        LocalDateTime fechaCreacion
) {
}
