package com.estilotienda.api.dto.catalogo;

import com.estilotienda.api.dominio.ImagenProducto;

public record ImagenDto(String url, int orden) {
    public static ImagenDto desde(ImagenProducto imagen) {
        return new ImagenDto(imagen.getUrl(), imagen.getOrden());
    }
}
