package com.estilotienda.api.dto.catalogo;

import com.estilotienda.api.dominio.Categoria;

public record CategoriaDto(
        Long id,
        String nombre,
        String slug,
        String descripcion,
        String imagenUrl
) {
    public static CategoriaDto desde(Categoria categoria) {
        return new CategoriaDto(
                categoria.getId(),
                categoria.getNombre(),
                categoria.getSlug(),
                categoria.getDescripcion(),
                categoria.getImagenUrl()
        );
    }
}
