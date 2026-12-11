package com.estilotienda.api.repositorio;

import com.estilotienda.api.dominio.Favorito;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.util.List;
import java.util.Optional;

public interface FavoritoRepository extends JpaRepository<Favorito, Long> {

    List<Favorito> findByUsuarioIdOrderByFechaCreacionDesc(Long usuarioId);

    Optional<Favorito> findByUsuarioIdAndProductoId(Long usuarioId, Long productoId);

    boolean existsByUsuarioIdAndProductoId(Long usuarioId, Long productoId);

    long countByUsuarioId(Long usuarioId);

    @Query("SELECT f.producto.id FROM Favorito f WHERE f.usuario.id = :usuarioId")
    List<Long> buscarIdsProductos(@Param("usuarioId") Long usuarioId);
}
