package com.estilotienda.api.repositorio;

import com.estilotienda.api.dominio.Categoria;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;
import java.util.Optional;

public interface CategoriaRepository extends JpaRepository<Categoria, Long> {

    List<Categoria> findByActivaTrueOrderByOrdenAscIdAsc();

    Optional<Categoria> findBySlugAndActivaTrue(String slug);

    boolean existsBySlug(String slug);
}
