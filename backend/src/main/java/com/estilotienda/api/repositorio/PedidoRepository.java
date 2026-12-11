package com.estilotienda.api.repositorio;

import com.estilotienda.api.dominio.EstadoPedido;
import com.estilotienda.api.dominio.Pedido;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.JpaSpecificationExecutor;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.Collection;
import java.util.List;
import java.util.Optional;

public interface PedidoRepository extends JpaRepository<Pedido, Long>, JpaSpecificationExecutor<Pedido> {

    Page<Pedido> findByUsuarioId(Long usuarioId, Pageable pageable);

    Optional<Pedido> findByIdAndUsuarioId(Long id, Long usuarioId);

    Optional<Pedido> findByNumeroPedido(String numeroPedido);

    boolean existsByNumeroPedido(String numeroPedido);

    long countByEstadoIn(Collection<EstadoPedido> estados);

    long countByFechaCreacionGreaterThanEqual(LocalDateTime fecha);

    @Query("""
            SELECT COALESCE(SUM(p.total), 0) FROM Pedido p
            WHERE p.estado <> :excluido
            """)
    BigDecimal sumarVentas(@Param("excluido") EstadoPedido excluido);

    @Query("""
            SELECT p.fechaCreacion, p.total FROM Pedido p
            WHERE p.fechaCreacion >= :desde AND p.estado <> :excluido
            ORDER BY p.fechaCreacion ASC
            """)
    List<Object[]> ventasDesde(@Param("desde") LocalDateTime desde,
                               @Param("excluido") EstadoPedido excluido);
}
