package com.estilotienda.api.web;

import com.estilotienda.api.dto.catalogo.FavoritosDto;
import com.estilotienda.api.security.UsuarioPrincipal;
import com.estilotienda.api.servicio.FavoritoService;
import io.swagger.v3.oas.annotations.tags.Tag;
import lombok.RequiredArgsConstructor;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/favoritos")
@RequiredArgsConstructor
@Tag(name = "Favoritos")
public class FavoritoController {

    private final FavoritoService favoritoService;

    @GetMapping
    public FavoritosDto listar(@AuthenticationPrincipal UsuarioPrincipal principal) {
        return favoritoService.obtener(principal.getId());
    }

    @PostMapping("/{productoId}")
    public FavoritosDto alternar(@AuthenticationPrincipal UsuarioPrincipal principal,
                                 @PathVariable Long productoId) {
        return favoritoService.alternar(principal.getId(), productoId);
    }

    @DeleteMapping("/{productoId}")
    public FavoritosDto eliminar(@AuthenticationPrincipal UsuarioPrincipal principal,
                                 @PathVariable Long productoId) {
        return favoritoService.eliminar(principal.getId(), productoId);
    }
}
