package com.estilotienda.api.web;

import com.estilotienda.api.dto.MensajeDto;
import com.estilotienda.api.dto.admin.ProductoAdminDto;
import com.estilotienda.api.dto.admin.ProductoEstadoRequest;
import com.estilotienda.api.dto.admin.ProductoRequest;
import com.estilotienda.api.dto.admin.ResumenAdminDto;
import com.estilotienda.api.dto.catalogo.PaginaDto;
import com.estilotienda.api.dto.catalogo.ProductoDto;
import com.estilotienda.api.dto.pedido.ActualizarEstadoPedidoRequest;
import com.estilotienda.api.dto.pedido.PedidoDto;
import com.estilotienda.api.dto.pedido.PedidoResumenDto;
import com.estilotienda.api.servicio.PanelAdminService;
import com.estilotienda.api.servicio.PedidoService;
import com.estilotienda.api.servicio.ProductoService;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PatchMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/admin")
@RequiredArgsConstructor
@Tag(name = "Administración")
public class AdminController {

    private final ProductoService productoService;
    private final PedidoService pedidoService;
    private final PanelAdminService panelAdminService;

    @GetMapping("/resumen")
    public ResumenAdminDto resumen() {
        return panelAdminService.resumen();
    }

    @GetMapping("/productos")
    public PaginaDto<ProductoAdminDto> listarProductos(
            @RequestParam(required = false) Long categoriaId,
            @RequestParam(required = false) String buscar,
            @RequestParam(defaultValue = "todos") String estado,
            @RequestParam(defaultValue = "0") int pagina,
            @RequestParam(defaultValue = "20") int tamano) {
        return productoService.listarAdmin(categoriaId, buscar, estado, pagina, tamano);
    }

    @GetMapping("/productos/{id}")
    public ProductoAdminDto obtenerProducto(@PathVariable Long id) {
        return productoService.obtenerAdmin(id);
    }

    @PatchMapping("/productos/{id}/estado")
    public ProductoAdminDto cambiarEstadoProducto(@PathVariable Long id,
                                                  @Valid @RequestBody ProductoEstadoRequest solicitud) {
        return productoService.cambiarEstado(id, solicitud.activo());
    }

    @PostMapping("/productos")
    @ResponseStatus(HttpStatus.CREATED)
    public ProductoAdminDto crearProducto(@Valid @RequestBody ProductoRequest solicitud) {
        return productoService.crear(solicitud);
    }

    @PutMapping("/productos/{id}")
    public ProductoAdminDto actualizarProducto(@PathVariable Long id,
                                               @Valid @RequestBody ProductoRequest solicitud) {
        return productoService.actualizar(id, solicitud);
    }

    @DeleteMapping("/productos/{id}")
    public MensajeDto desactivarProducto(@PathVariable Long id) {
        productoService.desactivar(id);
        return new MensajeDto("Producto desactivado correctamente");
    }

    @GetMapping("/pedidos")
    public PaginaDto<PedidoResumenDto> listarPedidos(@RequestParam(defaultValue = "0") int pagina,
                                                     @RequestParam(defaultValue = "20") int tamano,
                                                     @RequestParam(required = false) String estado,
                                                     @RequestParam(required = false) String buscar) {
        return pedidoService.listarTodos(pagina, tamano, estado, buscar);
    }

    @GetMapping("/pedidos/{id}")
    public PedidoDto obtenerPedido(@PathVariable Long id) {
        return pedidoService.obtenerAdmin(id);
    }

    @PatchMapping("/pedidos/{id}/estado")
    public PedidoDto actualizarEstadoPedido(@PathVariable Long id,
                                            @Valid @RequestBody ActualizarEstadoPedidoRequest solicitud) {
        return pedidoService.actualizarEstado(id, solicitud.estado());
    }
}
