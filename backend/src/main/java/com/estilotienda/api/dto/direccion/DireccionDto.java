package com.estilotienda.api.dto.direccion;

import com.estilotienda.api.dominio.Direccion;

public record DireccionDto(
        Long id,
        String alias,
        String destinatario,
        String telefono,
        String calle,
        String numero,
        String pisoDepartamento,
        String ciudad,
        String provincia,
        String codigoPostal,
        String pais,
        boolean predeterminada
) {
    public static DireccionDto desde(Direccion direccion) {
        return new DireccionDto(
                direccion.getId(),
                direccion.getAlias(),
                direccion.getDestinatario(),
                direccion.getTelefono(),
                direccion.getCalle(),
                direccion.getNumero(),
                direccion.getPisoDepartamento(),
                direccion.getCiudad(),
                direccion.getProvincia(),
                direccion.getCodigoPostal(),
                direccion.getPais(),
                direccion.isPredeterminada()
        );
    }
}
