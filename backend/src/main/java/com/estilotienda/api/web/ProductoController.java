package com.estilotienda.api.web;

import com.estilotienda.api.dto.catalogo.CrearResenaRequest;
import com.estilotienda.api.dto.catalogo.PaginaDto;
import com.estilotienda.api.dto.catalogo.ProductoDto;
import com.estilotienda.api.dto.catalogo.ProductoResumenDto;
import com.estilotienda.api.dto.catalogo.ResenaDto;
import com.estilotienda.api.security.UsuarioPrincipal;
import com.estilotienda.api.servicio.ProductoService;
import com.estilotienda.api.servicio.ResenaService;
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

import java.util.List;

@RestController
@RequestMapping("/api/productos")
@RequiredArgsConstructor
@Tag(name = "Catálogo")
public class ProductoController {

    private final ProductoService productoService;
    private final ResenaService resenaService;

    @GetMapping
    public PaginaDto<ProductoResumenDto> listar(
            @RequestParam(required = false) Long categoriaId,
            @RequestParam(required = false) String buscar,
            @RequestParam(required = false, defaultValue = "relevancia") String orden,
            @RequestParam(defaultValue = "0") int pagina,
            @RequestParam(defaultValue = "12") int tamano) {
        return productoService.listar(categoriaId, buscar, orden, pagina, tamano);
    }

    @GetMapping("/destacados")
    public List<ProductoResumenDto> destacados(@RequestParam(defaultValue = "8") int limite) {
        return productoService.destacados(limite);
    }

    @GetMapping("/novedades")
    public List<ProductoResumenDto> novedades(@RequestParam(defaultValue = "8") int limite) {
        return productoService.novedades(limite);
    }

    @GetMapping("/{id}")
    public ProductoDto obtener(@PathVariable Long id) {
        return productoService.obtener(id);
    }

    @GetMapping("/{id}/resenas")
    public List<ResenaDto> resenas(@PathVariable Long id) {
        return resenaService.listar(id);
    }

    @PostMapping("/{id}/resenas")
    @ResponseStatus(HttpStatus.CREATED)
    public ResenaDto crearResena(@AuthenticationPrincipal UsuarioPrincipal principal,
                                 @PathVariable Long id,
                                 @Valid @RequestBody CrearResenaRequest solicitud) {
        return resenaService.crear(principal.getId(), id, solicitud);
    }
}
