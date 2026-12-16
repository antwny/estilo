package com.estilotienda.api.dto.catalogo;

import java.util.List;

public record FavoritosDto(
        List<Long> ids,
        List<ProductoResumenDto> productos
) {
}
