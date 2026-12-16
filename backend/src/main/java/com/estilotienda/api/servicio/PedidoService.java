package com.estilotienda.api.servicio;

import com.estilotienda.api.dto.catalogo.PaginaDto;
import com.estilotienda.api.dto.pedido.CrearPedidoRequest;
import com.estilotienda.api.dto.pedido.DireccionEnvioDto;
import com.estilotienda.api.dto.pedido.PagoDto;
import com.estilotienda.api.dto.pedido.PedidoDto;
import com.estilotienda.api.dto.pedido.PedidoItemDto;
import com.estilotienda.api.dto.pedido.PedidoResumenDto;
import com.estilotienda.api.dominio.CarritoItem;
import com.estilotienda.api.dominio.Direccion;
import com.estilotienda.api.dominio.EstadoPago;
import com.estilotienda.api.dominio.EstadoPedido;
import com.estilotienda.api.dominio.MetodoPago;
import com.estilotienda.api.dominio.Pago;
import com.estilotienda.api.dominio.Pedido;
import com.estilotienda.api.dominio.PedidoItem;
import com.estilotienda.api.dominio.Producto;
import com.estilotienda.api.dominio.Usuario;
import com.estilotienda.api.error.RecursoNoEncontradoException;
import com.estilotienda.api.error.ReglaNegocioException;
import com.estilotienda.api.repositorio.CarritoItemRepository;
import com.estilotienda.api.repositorio.DireccionRepository;
import com.estilotienda.api.repositorio.PedidoRepository;
import com.estilotienda.api.repositorio.ProductoRepository;
import com.estilotienda.api.repositorio.UsuarioRepository;
import jakarta.persistence.criteria.Join;
import jakarta.persistence.criteria.JoinType;
import jakarta.persistence.criteria.Predicate;
import lombok.RequiredArgsConstructor;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Pageable;
import org.springframework.data.domain.Sort;
import org.springframework.data.jpa.domain.Specification;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.format.DateTimeFormatter;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.TreeMap;
import java.util.UUID;
import java.util.concurrent.ThreadLocalRandom;

@Service
@RequiredArgsConstructor
public class PedidoService {

    private final PedidoRepository pedidoRepository;
    private final CarritoItemRepository carritoItemRepository;
    private final ProductoRepository productoRepository;
    private final DireccionRepository direccionRepository;
    private final UsuarioRepository usuarioRepository;

    @Value("${app.tienda.costo-envio}")
    private BigDecimal costoEnvio;

    @Value("${app.tienda.envio-gratis-desde}")
    private BigDecimal envioGratisDesde;

    @Transactional
    public PedidoDto crear(Long usuarioId, CrearPedidoRequest solicitud) {
        Direccion direccion = direccionRepository.findByIdAndUsuarioId(solicitud.direccionId(), usuarioId)
                .orElseThrow(() -> new RecursoNoEncontradoException("Dirección de envío no encontrada"));

        List<CarritoItem> carrito = carritoItemRepository.findByUsuarioIdOrderByFechaCreacionAsc(usuarioId);
        if (carrito.isEmpty()) {
            throw new ReglaNegocioException("Tu carrito está vacío");
        }

        MetodoPago metodoPago = solicitud.metodoPago() == null
                ? MetodoPago.TARJETA_SIMULADA
                : solicitud.metodoPago();

        // Bloqueamos los productos en orden de id para evitar interbloqueos.
        Map<Long, Producto> productosBloqueados = new HashMap<>();
        List<Long> productoIds = carrito.stream()
                .map(item -> item.getProducto().getId())
                .distinct()
                .sorted()
                .toList();

        for (Long productoId : productoIds) {
            Producto producto = productoRepository.buscarParaActualizar(productoId)
                    .orElseThrow(() -> new RecursoNoEncontradoException("Producto no encontrado"));
            productosBloqueados.put(productoId, producto);
        }

        BigDecimal subtotal = BigDecimal.ZERO;
        for (CarritoItem item : carrito) {
            Producto producto = productosBloqueados.get(item.getProducto().getId());
            if (!producto.isActivo()) {
                throw new ReglaNegocioException("El producto " + producto.getNombre() + " ya no está disponible");
            }
            if (item.getCantidad() > producto.getStock()) {
                throw new ReglaNegocioException("No hay stock suficiente de " + producto.getNombre()
                        + ". Quedan " + producto.getStock() + " unidades");
            }
            subtotal = subtotal.add(producto.precioEfectivo()
                    .multiply(BigDecimal.valueOf(item.getCantidad())));
        }

        BigDecimal envio = subtotal.compareTo(envioGratisDesde) >= 0 ? BigDecimal.ZERO : costoEnvio;
        BigDecimal total = subtotal.add(envio);

        Pedido pedido = new Pedido();
        pedido.setNumeroPedido(generarNumeroPedido());
        pedido.setUsuario(usuarioRepository.getReferenceById(usuarioId));
        pedido.setMetodoPago(metodoPago);
        pedido.setSubtotal(subtotal);
        pedido.setCostoEnvio(envio);
        pedido.setTotal(total);
        pedido.setNotas(solicitud.notas() == null || solicitud.notas().isBlank()
                ? null
                : solicitud.notas().trim());
        pedido.setEnvioNombre(direccion.getDestinatario());
        pedido.setEnvioTelefono(direccion.getTelefono());
        pedido.setEnvioCalle(direccion.getCalle());
        pedido.setEnvioNumero(direccion.getNumero());
        pedido.setEnvioPisoDepartamento(direccion.getPisoDepartamento());
        pedido.setEnvioCiudad(direccion.getCiudad());
        pedido.setEnvioProvincia(direccion.getProvincia());
        pedido.setEnvioCodigoPostal(direccion.getCodigoPostal());
        pedido.setEnvioPais(direccion.getPais());

        for (CarritoItem itemCarrito : carrito) {
            Producto producto = productosBloqueados.get(itemCarrito.getProducto().getId());
            BigDecimal precioUnitario = producto.precioEfectivo();

            PedidoItem item = new PedidoItem();
            item.setProducto(producto);
            item.setNombreProducto(producto.getNombre());
            item.setSku(producto.getSku());
            item.setPrecioUnitario(precioUnitario);
            item.setCantidad(itemCarrito.getCantidad());
            item.setSubtotal(precioUnitario.multiply(BigDecimal.valueOf(itemCarrito.getCantidad())));
            pedido.agregarItem(item);

            producto.setStock(producto.getStock() - itemCarrito.getCantidad());
        }

        Pago pago = new Pago();
        pago.setReferencia(generarReferenciaPago());
        pago.setMetodo(metodoPago);
        pago.setMonto(total);

        if (metodoPago == MetodoPago.TARJETA_SIMULADA) {
            pedido.setEstado(EstadoPedido.CONFIRMADO);
            pedido.setEstadoPago(EstadoPago.APROBADO);
            pago.setEstado(EstadoPago.APROBADO);
            pago.setMensaje("Pago aprobado.");
        } else {
            pedido.setEstado(EstadoPedido.PENDIENTE);
            pedido.setEstadoPago(EstadoPago.PENDIENTE);
            pago.setEstado(EstadoPago.PENDIENTE);
            pago.setMensaje("Pago a coordinar al recibir el pedido.");
        }

        pedido.asignarPago(pago);
        pedidoRepository.save(pedido);
        carritoItemRepository.vaciar(usuarioId);

        return mapearDetalle(pedido);
    }

    @Transactional(readOnly = true)
    public PaginaDto<PedidoResumenDto> listar(Long usuarioId, int pagina, int tamano) {
        Page<Pedido> pedidos = pedidoRepository.findByUsuarioId(
                usuarioId,
                paginacion(pagina, tamano)
        );

        List<PedidoResumenDto> contenido = pedidos.getContent().stream()
                .map(this::mapearResumen)
                .toList();

        return PaginaDto.desde(pedidos, contenido);
    }

    @Transactional(readOnly = true)
    public PedidoDto obtener(Long usuarioId, Long pedidoId) {
        Pedido pedido = pedidoRepository.findByIdAndUsuarioId(pedidoId, usuarioId)
                .orElseThrow(() -> new RecursoNoEncontradoException("Pedido no encontrado"));
        return mapearDetalle(pedido);
    }

    @Transactional
    public PedidoDto cancelar(Long usuarioId, Long pedidoId) {
        Pedido pedido = pedidoRepository.findByIdAndUsuarioId(pedidoId, usuarioId)
                .orElseThrow(() -> new RecursoNoEncontradoException("Pedido no encontrado"));

        if (pedido.getEstado() == EstadoPedido.CANCELADO) {
            throw new ReglaNegocioException("El pedido ya está cancelado");
        }
        if (pedido.getEstado() == EstadoPedido.ENVIADO || pedido.getEstado() == EstadoPedido.ENTREGADO) {
            throw new ReglaNegocioException("No puedes cancelar un pedido que ya fue enviado");
        }

        devolverStock(pedido);
        pedido.setEstado(EstadoPedido.CANCELADO);

        if (pedido.getEstadoPago() == EstadoPago.APROBADO) {
            pedido.setEstadoPago(EstadoPago.REEMBOLSADO);
            if (pedido.getPago() != null) {
                pedido.getPago().setEstado(EstadoPago.REEMBOLSADO);
                pedido.getPago().setMensaje("Reembolso procesado.");
            }
        }

        return mapearDetalle(pedido);
    }

    @Transactional(readOnly = true)
    public PaginaDto<PedidoResumenDto> listarTodos(int pagina,
                                                   int tamano,
                                                   String estado,
                                                   String buscar) {
        EstadoPedido estadoFiltro = parsearEstado(estado);
        String filtro = buscar == null || buscar.isBlank() ? null : buscar.trim().toLowerCase(Locale.ROOT);

        Specification<Pedido> especificacion = (root, query, cb) -> {
            List<Predicate> condiciones = new ArrayList<>();

            if (estadoFiltro != null) {
                condiciones.add(cb.equal(root.get("estado"), estadoFiltro));
            }
            if (filtro != null) {
                String patron = "%" + filtro + "%";
                Join<Pedido, Usuario> usuario = root.join("usuario", JoinType.LEFT);
                condiciones.add(cb.or(
                        cb.like(cb.lower(root.get("numeroPedido")), patron),
                        cb.like(cb.lower(usuario.get("nombre")), patron),
                        cb.like(cb.lower(usuario.get("apellido")), patron),
                        cb.like(cb.lower(usuario.get("email")), patron)
                ));
            }

            return cb.and(condiciones.toArray(new Predicate[0]));
        };

        Page<Pedido> pedidos = pedidoRepository.findAll(especificacion, paginacion(pagina, tamano));
        List<PedidoResumenDto> contenido = pedidos.getContent().stream()
                .map(this::mapearResumen)
                .toList();
        return PaginaDto.desde(pedidos, contenido);
    }

    @Transactional(readOnly = true)
    public List<PedidoResumenDto> recientes(int limite) {
        int cantidad = Math.min(Math.max(limite, 1), 20);
        return pedidoRepository.findAll(
                        PageRequest.of(0, cantidad, Sort.by(Sort.Order.desc("fechaCreacion")))
                ).getContent().stream()
                .map(this::mapearResumen)
                .toList();
    }

    private EstadoPedido parsearEstado(String estado) {
        if (estado == null || estado.isBlank() || "todos".equalsIgnoreCase(estado.trim())) {
            return null;
        }
        try {
            return EstadoPedido.valueOf(estado.trim().toUpperCase(Locale.ROOT));
        } catch (IllegalArgumentException ex) {
            throw new ReglaNegocioException("El estado del pedido no es válido");
        }
    }

    @Transactional(readOnly = true)
    public PedidoDto obtenerAdmin(Long pedidoId) {
        Pedido pedido = pedidoRepository.findById(pedidoId)
                .orElseThrow(() -> new RecursoNoEncontradoException("Pedido no encontrado"));
        return mapearDetalle(pedido);
    }

    @Transactional
    public PedidoDto actualizarEstado(Long pedidoId, EstadoPedido nuevoEstado) {
        Pedido pedido = pedidoRepository.findById(pedidoId)
                .orElseThrow(() -> new RecursoNoEncontradoException("Pedido no encontrado"));

        if (pedido.getEstado() == nuevoEstado) {
            return mapearDetalle(pedido);
        }
        if (pedido.getEstado() == EstadoPedido.CANCELADO) {
            throw new ReglaNegocioException("Un pedido cancelado no puede cambiar de estado");
        }

        if (nuevoEstado == EstadoPedido.CANCELADO) {
            devolverStock(pedido);
            if (pedido.getEstadoPago() == EstadoPago.APROBADO) {
                pedido.setEstadoPago(EstadoPago.REEMBOLSADO);
                if (pedido.getPago() != null) {
                    pedido.getPago().setEstado(EstadoPago.REEMBOLSADO);
                    pedido.getPago().setMensaje("Reembolso procesado.");
                }
            }
        }

        if (nuevoEstado == EstadoPedido.ENTREGADO
                && pedido.getMetodoPago() == MetodoPago.EFECTIVO
                && pedido.getEstadoPago() == EstadoPago.PENDIENTE) {
            pedido.setEstadoPago(EstadoPago.APROBADO);
            if (pedido.getPago() != null) {
                pedido.getPago().setEstado(EstadoPago.APROBADO);
                pedido.getPago().setMensaje("Pago recibido al entregar el pedido.");
            }
        }

        pedido.setEstado(nuevoEstado);
        return mapearDetalle(pedido);
    }

    private void devolverStock(Pedido pedido) {
        Map<Long, Integer> cantidades = new TreeMap<>();
        for (PedidoItem item : pedido.getItems()) {
            if (item.getProducto() != null) {
                cantidades.merge(item.getProducto().getId(), item.getCantidad(), Integer::sum);
            }
        }

        for (Map.Entry<Long, Integer> entrada : cantidades.entrySet()) {
            productoRepository.buscarParaActualizar(entrada.getKey()).ifPresent(producto ->
                    producto.setStock(producto.getStock() + entrada.getValue()));
        }
    }

    private PedidoResumenDto mapearResumen(Pedido pedido) {
        String imagen = pedido.getItems().stream()
                .map(PedidoItem::getProducto)
                .filter(producto -> producto != null && producto.imagenPrincipal() != null)
                .map(Producto::imagenPrincipal)
                .findFirst()
                .orElse(null);

        return new PedidoResumenDto(
                pedido.getId(),
                pedido.getNumeroPedido(),
                pedido.getEstado().name(),
                pedido.getEstadoPago().name(),
                pedido.getMetodoPago().name(),
                pedido.getFechaCreacion(),
                pedido.cantidadItems(),
                pedido.getTotal(),
                imagen,
                pedido.getUsuario() == null
                        ? null
                        : pedido.getUsuario().getNombre() + " " + pedido.getUsuario().getApellido()
        );
    }

    private PedidoDto mapearDetalle(Pedido pedido) {
        DireccionEnvioDto envio = new DireccionEnvioDto(
                pedido.getEnvioNombre(),
                pedido.getEnvioTelefono(),
                pedido.getEnvioCalle(),
                pedido.getEnvioNumero(),
                pedido.getEnvioPisoDepartamento(),
                pedido.getEnvioCiudad(),
                pedido.getEnvioProvincia(),
                pedido.getEnvioCodigoPostal(),
                pedido.getEnvioPais()
        );

        List<PedidoItemDto> items = pedido.getItems().stream()
                .map(item -> new PedidoItemDto(
                        item.getId(),
                        item.getProducto() == null ? null : item.getProducto().getId(),
                        item.getNombreProducto(),
                        item.getSku(),
                        item.getProducto() == null ? null : item.getProducto().imagenPrincipal(),
                        item.getPrecioUnitario(),
                        item.getCantidad(),
                        item.getSubtotal()
                ))
                .toList();

        PagoDto pagoDto = null;
        if (pedido.getPago() != null) {
            Pago pago = pedido.getPago();
            pagoDto = new PagoDto(
                    pago.getId(),
                    pago.getReferencia(),
                    pago.getMetodo().name(),
                    pago.getEstado().name(),
                    pago.getMonto(),
                    pago.getMensaje(),
                    pago.getFechaCreacion()
            );
        }

        String clienteNombre = pedido.getUsuario() == null
                ? null
                : pedido.getUsuario().getNombre() + " " + pedido.getUsuario().getApellido();
        String clienteEmail = pedido.getUsuario() == null ? null : pedido.getUsuario().getEmail();

        return new PedidoDto(
                pedido.getId(),
                pedido.getNumeroPedido(),
                pedido.getEstado().name(),
                pedido.getMetodoPago().name(),
                pedido.getEstadoPago().name(),
                pedido.getFechaCreacion(),
                pedido.getSubtotal(),
                pedido.getCostoEnvio(),
                pedido.getTotal(),
                envio,
                items,
                pagoDto,
                pedido.getNotas(),
                clienteNombre,
                clienteEmail
        );
    }

    private Pageable paginacion(int pagina, int tamano) {
        return PageRequest.of(
                Math.max(pagina, 0),
                Math.min(Math.max(tamano, 1), 50),
                Sort.by(Sort.Order.desc("fechaCreacion"))
        );
    }

    private String generarNumeroPedido() {
        String fecha = LocalDate.now().format(DateTimeFormatter.BASIC_ISO_DATE);
        for (int intento = 0; intento < 5; intento++) {
            String numero = "ET-" + fecha + "-" + ThreadLocalRandom.current().nextInt(1000, 9999);
            if (!pedidoRepository.existsByNumeroPedido(numero)) {
                return numero;
            }
        }
        return "ET-" + fecha + "-" + UUID.randomUUID().toString().substring(0, 6).toUpperCase();
    }

    private String generarReferenciaPago() {
        return "ET-" + UUID.randomUUID().toString().replace("-", "").substring(0, 12).toUpperCase();
    }
}
