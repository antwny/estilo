package com.estilotienda.api.dto.admin;

import jakarta.validation.constraints.NotNull;

public record ProductoEstadoRequest(
        @NotNull(message = "El estado del producto es obligatorio")
        Boolean activo
) {
}
