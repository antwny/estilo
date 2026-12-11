package com.estilotienda.api.dto.pedido;

import com.estilotienda.api.dominio.MetodoPago;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;

public record CrearPedidoRequest(
        @NotNull(message = "La dirección de envío es obligatoria")
        Long direccionId,

        MetodoPago metodoPago,

        @Size(max = 500, message = "Las notas no pueden superar los 500 caracteres")
        String notas
) {
}
