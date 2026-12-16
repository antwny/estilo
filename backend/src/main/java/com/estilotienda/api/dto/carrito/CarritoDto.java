package com.estilotienda.api.dto.carrito;

import java.math.BigDecimal;
import java.util.List;

public record CarritoDto(
        List<CarritoItemDto> items,
        int cantidadItems,
        BigDecimal subtotal,
        BigDecimal costoEnvio,
        BigDecimal total,
        BigDecimal envioGratisDesde,
        BigDecimal montoParaEnvioGratis
) {
}
