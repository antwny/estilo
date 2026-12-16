package com.estilotienda.api.error;

import java.time.LocalDateTime;
import java.util.List;

public record ErrorResponse(
        LocalDateTime fecha,
        int estado,
        String mensaje,
        List<String> detalles
) {
    public static ErrorResponse de(int estado, String mensaje) {
        return new ErrorResponse(LocalDateTime.now(), estado, mensaje, List.of());
    }

    public static ErrorResponse de(int estado, String mensaje, List<String> detalles) {
        return new ErrorResponse(LocalDateTime.now(), estado, mensaje, detalles);
    }
}
