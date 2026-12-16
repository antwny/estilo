package com.estilotienda.api.repositorio;

import com.estilotienda.api.dominio.Producto;
import jakarta.persistence.LockModeType;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.JpaSpecificationExecutor;
import org.springframework.data.jpa.repository.Lock;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.util.List;
import java.util.Optional;

public interface ProductoRepository extends JpaRepository<Producto, Long>, JpaSpecificationExecutor<Producto> {

    @Query("""
            SELECT p FROM Producto p
            WHERE p.activo = true
              AND (:categoriaId IS NULL OR p.categoria.id = :categoriaId)
              AND (:buscar IS NULL
                   OR LOWER(p.nombre) LIKE LOWER(CONCAT('%', :buscar, '%'))
                   OR LOWER(p.descripcion) LIKE LOWER(CONCAT('%', :buscar, '%')))
            """)
    Page<Producto> buscar(@Param("categoriaId") Long categoriaId,
                          @Param("buscar") String buscar,
                          Pageable pageable);

    Optional<Producto> findByIdAndActivoTrue(Long id);

    Optional<Producto> findBySkuIgnoreCase(String sku);

    boolean existsBySkuIgnoreCase(String sku);

    List<Producto> findByDestacadoTrueAndActivoTrueOrderByFechaCreacionDesc(Pageable pageable);

    List<Producto> findByActivoTrueOrderByFechaCreacionDesc(Pageable pageable);

    List<Producto> findByCategoriaIdAndActivoTrueOrderByFechaCreacionDesc(Long categoriaId);

    long countByActivoTrue();

    long countByActivoTrueAndStockLessThanEqual(int stock);

    List<Producto> findTop6ByActivoTrueAndStockLessThanEqualOrderByStockAsc(int stock);

    @Lock(LockModeType.PESSIMISTIC_WRITE)
    @Query("SELECT p FROM Producto p WHERE p.id = :id")
    Optional<Producto> buscarParaActualizar(@Param("id") Long id);
}
