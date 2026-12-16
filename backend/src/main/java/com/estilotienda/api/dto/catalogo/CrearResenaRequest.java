package com.estilotienda.api.dto.catalogo;

import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.Size;

public record CrearResenaRequest(
        @Min(value = 1, message = "La calificación mínima es 1")
        @Max(value = 5, message = "La calificación máxima es 5")
        int calificacion,

        @Size(max = 1000, message = "El comentario no puede superar los 1000 caracteres")
        String comentario
) {
}
