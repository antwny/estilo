package com.estilotienda.api.repositorio;

import com.estilotienda.api.dominio.Resena;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.util.List;

public interface ResenaRepository extends JpaRepository<Resena, Long> {

    List<Resena> findByProductoIdOrderByFechaCreacionDesc(Long productoId);

    boolean existsByProductoIdAndUsuarioId(Long productoId, Long usuarioId);

    long countByProductoId(Long productoId);

    @Query("SELECT AVG(r.calificacion) FROM Resena r WHERE r.producto.id = :productoId")
    Double promedioPorProducto(@Param("productoId") Long productoId);
}
