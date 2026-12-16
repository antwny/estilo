package com.estilotienda.api.servicio;

import com.estilotienda.api.dto.admin.ProductoAdminDto;
import com.estilotienda.api.dto.admin.ProductoRequest;
import com.estilotienda.api.dto.catalogo.PaginaDto;
import com.estilotienda.api.dto.catalogo.ProductoDto;
import com.estilotienda.api.dto.catalogo.ProductoResumenDto;
import com.estilotienda.api.dominio.Categoria;
import com.estilotienda.api.dominio.ImagenProducto;
import com.estilotienda.api.dominio.Producto;
import com.estilotienda.api.error.RecursoNoEncontradoException;
import com.estilotienda.api.error.ReglaNegocioException;
import com.estilotienda.api.repositorio.CategoriaRepository;
import com.estilotienda.api.repositorio.ProductoRepository;
import jakarta.persistence.criteria.Predicate;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Pageable;
import org.springframework.data.domain.Sort;
import org.springframework.data.jpa.domain.Specification;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.List;
import java.util.Locale;

@Service
@RequiredArgsConstructor
public class ProductoService {

    public static final int UMBRAL_STOCK_BAJO = 5;

    private final ProductoRepository productoRepository;
    private final CategoriaRepository categoriaRepository;

    @Transactional(readOnly = true)
    public PaginaDto<ProductoResumenDto> listar(Long categoriaId,
                                                String buscar,
                                                String orden,
                                                int pagina,
                                                int tamano) {
        int paginaSegura = Math.max(pagina, 0);
        int tamanoSeguro = Math.min(Math.max(tamano, 1), 50);
        String filtro = buscar == null || buscar.isBlank() ? null : buscar.trim();

        Pageable paginacion = PageRequest.of(paginaSegura, tamanoSeguro, resolverOrden(orden));
        Page<Producto> resultados = productoRepository.buscar(categoriaId, filtro, paginacion);

        List<ProductoResumenDto> contenido = resultados.getContent().stream()
                .map(ProductoResumenDto::desde)
                .toList();

        return PaginaDto.desde(resultados, contenido);
    }

    @Transactional(readOnly = true)
    public List<ProductoResumenDto> destacados(int limite) {
        int cantidad = Math.min(Math.max(limite, 1), 24);
        return productoRepository
                .findByDestacadoTrueAndActivoTrueOrderByFechaCreacionDesc(PageRequest.of(0, cantidad))
                .stream()
                .map(ProductoResumenDto::desde)
                .toList();
    }

    @Transactional(readOnly = true)
    public List<ProductoResumenDto> novedades(int limite) {
        int cantidad = Math.min(Math.max(limite, 1), 24);
        return productoRepository
                .findByActivoTrueOrderByFechaCreacionDesc(PageRequest.of(0, cantidad))
                .stream()
                .map(ProductoResumenDto::desde)
                .toList();
    }

    @Transactional(readOnly = true)
    public ProductoDto obtener(Long id) {
        Producto producto = productoRepository.findByIdAndActivoTrue(id)
                .orElseThrow(() -> new RecursoNoEncontradoException("Producto no encontrado"));
        return ProductoDto.desde(producto);
    }

    @Transactional
    public ProductoAdminDto crear(ProductoRequest solicitud) {
        if (productoRepository.existsBySkuIgnoreCase(solicitud.sku().trim())) {
            throw new ReglaNegocioException("Ya existe un producto con ese SKU");
        }

        Producto producto = new Producto();
        aplicarDatos(producto, solicitud);
        productoRepository.save(producto);
        return ProductoAdminDto.desde(producto);
    }

    @Transactional
    public ProductoAdminDto actualizar(Long id, ProductoRequest solicitud) {
        Producto producto = productoRepository.findById(id)
                .orElseThrow(() -> new RecursoNoEncontradoException("Producto no encontrado"));

        if (!producto.getSku().equalsIgnoreCase(solicitud.sku().trim())
                && productoRepository.existsBySkuIgnoreCase(solicitud.sku().trim())) {
            throw new ReglaNegocioException("Ya existe un producto con ese SKU");
        }

        aplicarDatos(producto, solicitud);
        return ProductoAdminDto.desde(producto);
    }

    @Transactional
    public void desactivar(Long id) {
        Producto producto = productoRepository.findById(id)
                .orElseThrow(() -> new RecursoNoEncontradoException("Producto no encontrado"));
        producto.setActivo(false);
    }

    @Transactional(readOnly = true)
    public PaginaDto<ProductoAdminDto> listarAdmin(Long categoriaId,
                                                   String buscar,
                                                   String estado,
                                                   int pagina,
                                                   int tamano) {
        int paginaSegura = Math.max(pagina, 0);
        int tamanoSeguro = Math.min(Math.max(tamano, 1), 100);
        String filtro = buscar == null || buscar.isBlank() ? null : buscar.trim().toLowerCase(Locale.ROOT);
        String estadoSeguro = estado == null ? "todos" : estado.trim().toLowerCase(Locale.ROOT);

        Specification<Producto> especificacion = (root, query, cb) -> {
            List<Predicate> condiciones = new ArrayList<>();

            if (categoriaId != null) {
                condiciones.add(cb.equal(root.get("categoria").get("id"), categoriaId));
            }
            if (filtro != null) {
                String patron = "%" + filtro + "%";
                condiciones.add(cb.or(
                        cb.like(cb.lower(root.get("nombre")), patron),
                        cb.like(cb.lower(root.get("sku")), patron)
                ));
            }

            switch (estadoSeguro) {
                case "activos" -> condiciones.add(cb.isTrue(root.get("activo")));
                case "inactivos" -> condiciones.add(cb.isFalse(root.get("activo")));
                case "bajo_stock", "bajo-stock" -> {
                    condiciones.add(cb.isTrue(root.get("activo")));
                    condiciones.add(cb.lessThanOrEqualTo(root.get("stock"), UMBRAL_STOCK_BAJO));
                }
                default -> {
                    // "todos" no agrega filtros de estado.
                }
            }

            return cb.and(condiciones.toArray(new Predicate[0]));
        };

        Pageable paginacion = PageRequest.of(
                paginaSegura,
                tamanoSeguro,
                Sort.by(Sort.Order.desc("activo"), Sort.Order.desc("fechaCreacion"))
        );

        Page<Producto> resultados = productoRepository.findAll(especificacion, paginacion);
        List<ProductoAdminDto> contenido = resultados.getContent().stream()
                .map(ProductoAdminDto::desde)
                .toList();

        return PaginaDto.desde(resultados, contenido);
    }

    @Transactional(readOnly = true)
    public ProductoAdminDto obtenerAdmin(Long id) {
        Producto producto = productoRepository.findById(id)
                .orElseThrow(() -> new RecursoNoEncontradoException("Producto no encontrado"));
        return ProductoAdminDto.desde(producto);
    }

    @Transactional
    public ProductoAdminDto cambiarEstado(Long id, boolean activo) {
        Producto producto = productoRepository.findById(id)
                .orElseThrow(() -> new RecursoNoEncontradoException("Producto no encontrado"));
        producto.setActivo(activo);
        return ProductoAdminDto.desde(producto);
    }

    private void aplicarDatos(Producto producto, ProductoRequest solicitud) {
        Categoria categoria = categoriaRepository.findById(solicitud.categoriaId())
                .orElseThrow(() -> new RecursoNoEncontradoException("Categoría no encontrada"));

        if (!categoria.isActiva()) {
            throw new ReglaNegocioException("La categoría seleccionada está inactiva");
        }

        validarPrecios(solicitud.precio(), solicitud.precioOferta());

        producto.setCategoria(categoria);
        producto.setNombre(solicitud.nombre().trim());
        producto.setDescripcion(solicitud.descripcion().trim());
        producto.setSku(solicitud.sku().trim().toUpperCase());
        producto.setPrecio(solicitud.precio());
        producto.setPrecioOferta(solicitud.precioOferta());
        producto.setStock(solicitud.stock());
        producto.setDestacado(solicitud.destacado());

        producto.getImagenes().clear();
        int orden = 0;
        for (String url : solicitud.imagenes()) {
            if (url != null && !url.isBlank()) {
                producto.agregarImagen(new ImagenProducto(url.trim(), orden++));
            }
        }

        if (producto.getImagenes().isEmpty()) {
            throw new ReglaNegocioException("El producto debe tener al menos una imagen");
        }
    }

    private void validarPrecios(BigDecimal precio, BigDecimal precioOferta) {
        if (precio == null || precio.compareTo(BigDecimal.ZERO) <= 0) {
            throw new ReglaNegocioException("El precio debe ser mayor a cero");
        }
        if (precioOferta != null && precioOferta.compareTo(precio) >= 0) {
            throw new ReglaNegocioException("El precio de oferta debe ser menor al precio original");
        }
    }

    private Sort resolverOrden(String orden) {
        if (orden == null) {
            return Sort.by(Sort.Order.desc("destacado"), Sort.Order.desc("fechaCreacion"));
        }
        return switch (orden) {
            case "precio_asc" -> Sort.by(Sort.Order.asc("precio"));
            case "precio_desc" -> Sort.by(Sort.Order.desc("precio"));
            case "nuevos" -> Sort.by(Sort.Order.desc("fechaCreacion"));
            case "mejor_valorados" -> Sort.by(Sort.Order.desc("calificacionPromedio"), Sort.Order.desc("totalResenas"));
            default -> Sort.by(Sort.Order.desc("destacado"), Sort.Order.desc("fechaCreacion"));
        };
    }
}
