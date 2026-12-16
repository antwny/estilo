package com.estilotienda.api.web;

import com.estilotienda.api.dto.carrito.ActualizarCantidadRequest;
import com.estilotienda.api.dto.carrito.AgregarItemRequest;
import com.estilotienda.api.dto.carrito.CarritoDto;
import com.estilotienda.api.security.UsuarioPrincipal;
import com.estilotienda.api.servicio.CarritoService;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/carrito")
@RequiredArgsConstructor
@Tag(name = "Carrito")
public class CarritoController {

    private final CarritoService carritoService;

    @GetMapping
    public CarritoDto obtener(@AuthenticationPrincipal UsuarioPrincipal principal) {
        return carritoService.obtener(principal.getId());
    }

    @PostMapping("/items")
    public CarritoDto agregar(@AuthenticationPrincipal UsuarioPrincipal principal,
                              @Valid @RequestBody AgregarItemRequest solicitud) {
        return carritoService.agregar(principal.getId(), solicitud);
    }

    @PutMapping("/items/{itemId}")
    public CarritoDto actualizar(@AuthenticationPrincipal UsuarioPrincipal principal,
                                 @PathVariable Long itemId,
                                 @Valid @RequestBody ActualizarCantidadRequest solicitud) {
        return carritoService.actualizarCantidad(principal.getId(), itemId, solicitud);
    }

    @DeleteMapping("/items/{itemId}")
    public CarritoDto eliminar(@AuthenticationPrincipal UsuarioPrincipal principal,
                               @PathVariable Long itemId) {
        return carritoService.eliminarItem(principal.getId(), itemId);
    }

    @DeleteMapping
    public CarritoDto vaciar(@AuthenticationPrincipal UsuarioPrincipal principal) {
        return carritoService.vaciar(principal.getId());
    }
}
