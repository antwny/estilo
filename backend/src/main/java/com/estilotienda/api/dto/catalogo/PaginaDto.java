package com.estilotienda.api.dto.catalogo;

import org.springframework.data.domain.Page;

import java.util.List;

public record PaginaDto<T>(
        List<T> contenido,
        int pagina,
        int tamano,
        long totalElementos,
        int totalPaginas,
        boolean ultima
) {
    public static <T> PaginaDto<T> desde(Page<?> pagina, List<T> contenido) {
        return new PaginaDto<>(
                contenido,
                pagina.getNumber(),
                pagina.getSize(),
                pagina.getTotalElements(),
                pagina.getTotalPages(),
                pagina.isLast()
        );
    }
}
