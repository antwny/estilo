package com.estilotienda.api.servicio;

import com.estilotienda.api.dto.catalogo.CategoriaDto;
import com.estilotienda.api.error.RecursoNoEncontradoException;
import com.estilotienda.api.repositorio.CategoriaRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

@Service
@RequiredArgsConstructor
public class CategoriaService {

    private final CategoriaRepository categoriaRepository;

    @Transactional(readOnly = true)
    public List<CategoriaDto> listar() {
        return categoriaRepository.findByActivaTrueOrderByOrdenAscIdAsc().stream()
                .map(CategoriaDto::desde)
                .toList();
    }

    @Transactional(readOnly = true)
    public CategoriaDto obtenerPorSlug(String slug) {
        return categoriaRepository.findBySlugAndActivaTrue(slug)
                .map(CategoriaDto::desde)
                .orElseThrow(() -> new RecursoNoEncontradoException("Categoría no encontrada"));
    }
}
