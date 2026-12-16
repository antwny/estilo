package com.estilotienda.api.servicio;

import com.estilotienda.api.dto.carrito.ActualizarCantidadRequest;
import com.estilotienda.api.dto.carrito.AgregarItemRequest;
import com.estilotienda.api.dto.carrito.CarritoDto;
import com.estilotienda.api.dto.carrito.CarritoItemDto;
import com.estilotienda.api.dominio.CarritoItem;
import com.estilotienda.api.dominio.Producto;
import com.estilotienda.api.error.RecursoNoEncontradoException;
import com.estilotienda.api.error.ReglaNegocioException;
import com.estilotienda.api.repositorio.CarritoItemRepository;
import com.estilotienda.api.repositorio.ProductoRepository;
import com.estilotienda.api.repositorio.UsuarioRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.util.List;

@Service
@RequiredArgsConstructor
public class CarritoService {

    private static final int CANTIDAD_MAXIMA_POR_ITEM = 20;

    private final CarritoItemRepository carritoItemRepository;
    private final ProductoRepository productoRepository;
    private final UsuarioRepository usuarioRepository;

    @Value("${app.tienda.costo-envio}")
    private BigDecimal costoEnvio;

    @Value("${app.tienda.envio-gratis-desde}")
    private BigDecimal envioGratisDesde;

    @Transactional(readOnly = true)
    public CarritoDto obtener(Long usuarioId) {
        return construirCarrito(carritoItemRepository.findByUsuarioIdOrderByFechaCreacionAsc(usuarioId));
    }

    @Transactional
    public CarritoDto agregar(Long usuarioId, AgregarItemRequest solicitud) {
        Producto producto = productoRepository.findByIdAndActivoTrue(solicitud.productoId())
                .orElseThrow(() -> new RecursoNoEncontradoException("Producto no encontrado"));

        CarritoItem item = carritoItemRepository
                .findByUsuarioIdAndProductoId(usuarioId, producto.getId())
                .orElse(null);

        int cantidadActual = item == null ? 0 : item.getCantidad();
        int nuevaCantidad = cantidadActual + solicitud.cantidad();
        validarCantidad(producto, nuevaCantidad);

        if (item == null) {
            item = new CarritoItem();
            item.setUsuario(usuarioRepository.findById(usuarioId)
                    .orElseThrow(() -> new RecursoNoEncontradoException("Usuario no encontrado")));
            item.setProducto(producto);
        }

        item.setCantidad(nuevaCantidad);
        carritoItemRepository.save(item);

        return obtener(usuarioId);
    }

    @Transactional
    public CarritoDto actualizarCantidad(Long usuarioId, Long itemId, ActualizarCantidadRequest solicitud) {
        CarritoItem item = carritoItemRepository.findByIdAndUsuarioId(itemId, usuarioId)
                .orElseThrow(() -> new RecursoNoEncontradoException("Ítem del carrito no encontrado"));

        validarCantidad(item.getProducto(), solicitud.cantidad());
        item.setCantidad(solicitud.cantidad());

        return obtener(usuarioId);
    }

    @Transactional
    public CarritoDto eliminarItem(Long usuarioId, Long itemId) {
        CarritoItem item = carritoItemRepository.findByIdAndUsuarioId(itemId, usuarioId)
                .orElseThrow(() -> new RecursoNoEncontradoException("Ítem del carrito no encontrado"));

        carritoItemRepository.delete(item);
        return construirCarrito(carritoItemRepository.findByUsuarioIdOrderByFechaCreacionAsc(usuarioId));
    }

    @Transactional
    public CarritoDto vaciar(Long usuarioId) {
        carritoItemRepository.vaciar(usuarioId);
        return construirCarrito(List.of());
    }

    private void validarCantidad(Producto producto, int cantidad) {
        if (cantidad < 1) {
            throw new ReglaNegocioException("La cantidad mínima es 1");
        }
        if (cantidad > CANTIDAD_MAXIMA_POR_ITEM) {
            throw new ReglaNegocioException("Puedes agregar hasta " + CANTIDAD_MAXIMA_POR_ITEM + " unidades por producto");
        }
        if (producto.getStock() <= 0) {
            throw new ReglaNegocioException("El producto no tiene stock disponible");
        }
        if (cantidad > producto.getStock()) {
            throw new ReglaNegocioException("Solo quedan " + producto.getStock() + " unidades de este producto");
        }
    }

    private CarritoDto construirCarrito(List<CarritoItem> items) {
        BigDecimal subtotal = BigDecimal.ZERO;
        int cantidadTotal = 0;

        List<CarritoItemDto> itemsDto = new java.util.ArrayList<>();
        for (CarritoItem item : items) {
            Producto producto = item.getProducto();
            BigDecimal precio = producto.precioEfectivo();
            BigDecimal subtotalItem = precio.multiply(BigDecimal.valueOf(item.getCantidad()));

            subtotal = subtotal.add(subtotalItem);
            cantidadTotal += item.getCantidad();

            itemsDto.add(new CarritoItemDto(
                    item.getId(),
                    producto.getId(),
                    producto.getNombre(),
                    producto.getSku(),
                    producto.imagenPrincipal(),
                    precio,
                    producto.enOferta() ? producto.getPrecio() : null,
                    item.getCantidad(),
                    producto.getStock(),
                    subtotalItem
            ));
        }

        BigDecimal envio = items.isEmpty() || subtotal.compareTo(envioGratisDesde) >= 0
                ? BigDecimal.ZERO
                : costoEnvio;
        BigDecimal faltante = subtotal.compareTo(envioGratisDesde) >= 0
                ? BigDecimal.ZERO
                : envioGratisDesde.subtract(subtotal);

        return new CarritoDto(
                itemsDto,
                cantidadTotal,
                subtotal,
                envio,
                subtotal.add(envio),
                envioGratisDesde,
                faltante
        );
    }
}
