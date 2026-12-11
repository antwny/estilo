package com.estilotienda.api.dto.admin;

import java.math.BigDecimal;
import java.time.LocalDate;

public record VentaDiaAdminDto(
        LocalDate fecha,
        String etiqueta,
        BigDecimal total,
        long pedidos
) {
}
