package com.estilotienda.api.web;

import com.estilotienda.api.dto.catalogo.PaginaDto;
import com.estilotienda.api.dto.pedido.CrearPedidoRequest;
import com.estilotienda.api.dto.pedido.PedidoDto;
import com.estilotienda.api.dto.pedido.PedidoResumenDto;
import com.estilotienda.api.security.UsuarioPrincipal;
import com.estilotienda.api.servicio.PedidoService;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/pedidos")
@RequiredArgsConstructor
@Tag(name = "Pedidos")
public class PedidoController {

    private final PedidoService pedidoService;

    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    public PedidoDto crear(@AuthenticationPrincipal UsuarioPrincipal principal,
                           @Valid @RequestBody CrearPedidoRequest solicitud) {
        return pedidoService.crear(principal.getId(), solicitud);
    }

    @GetMapping
    public PaginaDto<PedidoResumenDto> listar(@AuthenticationPrincipal UsuarioPrincipal principal,
                                              @RequestParam(defaultValue = "0") int pagina,
                                              @RequestParam(defaultValue = "10") int tamano) {
        return pedidoService.listar(principal.getId(), pagina, tamano);
    }

    @GetMapping("/{id}")
    public PedidoDto obtener(@AuthenticationPrincipal UsuarioPrincipal principal,
                             @PathVariable Long id) {
        return pedidoService.obtener(principal.getId(), id);
    }

    @PostMapping("/{id}/cancelar")
    public PedidoDto cancelar(@AuthenticationPrincipal UsuarioPrincipal principal,
                              @PathVariable Long id) {
        return pedidoService.cancelar(principal.getId(), id);
    }
}
