package com.estilotienda.api.dto.pedido;

public record DireccionEnvioDto(
        String destinatario,
        String telefono,
        String calle,
        String numero,
        String pisoDepartamento,
        String ciudad,
        String provincia,
        String codigoPostal,
        String pais
) {
}
