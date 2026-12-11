package com.estilotienda.api.repositorio;

import com.estilotienda.api.dominio.CarritoItem;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.util.List;
import java.util.Optional;

public interface CarritoItemRepository extends JpaRepository<CarritoItem, Long> {

    List<CarritoItem> findByUsuarioIdOrderByFechaCreacionAsc(Long usuarioId);

    Optional<CarritoItem> findByUsuarioIdAndProductoId(Long usuarioId, Long productoId);

    Optional<CarritoItem> findByIdAndUsuarioId(Long id, Long usuarioId);

    long countByUsuarioId(Long usuarioId);

    @Modifying
    @Query("DELETE FROM CarritoItem c WHERE c.usuario.id = :usuarioId")
    void vaciar(@Param("usuarioId") Long usuarioId);
}
