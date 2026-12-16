package com.estilotienda.api.dto.carrito;

import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;

public record ActualizarCantidadRequest(
        @Min(value = 1, message = "La cantidad mínima es 1")
        @Max(value = 20, message = "La cantidad máxima es 20")
        int cantidad
) {
}
