package com.estilotienda.api.web;

import com.estilotienda.api.dto.MensajeDto;
import com.estilotienda.api.dto.direccion.DireccionDto;
import com.estilotienda.api.dto.direccion.DireccionRequest;
import com.estilotienda.api.security.UsuarioPrincipal;
import com.estilotienda.api.servicio.DireccionService;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;

@RestController
@RequestMapping("/api/direcciones")
@RequiredArgsConstructor
@Tag(name = "Direcciones")
public class DireccionController {

    private final DireccionService direccionService;

    @GetMapping
    public List<DireccionDto> listar(@AuthenticationPrincipal UsuarioPrincipal principal) {
        return direccionService.listar(principal.getId());
    }

    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    public DireccionDto crear(@AuthenticationPrincipal UsuarioPrincipal principal,
                              @Valid @RequestBody DireccionRequest solicitud) {
        return direccionService.crear(principal.getId(), solicitud);
    }

    @PutMapping("/{id}")
    public DireccionDto actualizar(@AuthenticationPrincipal UsuarioPrincipal principal,
                                   @PathVariable Long id,
                                   @Valid @RequestBody DireccionRequest solicitud) {
        return direccionService.actualizar(principal.getId(), id, solicitud);
    }

    @DeleteMapping("/{id}")
    public MensajeDto eliminar(@AuthenticationPrincipal UsuarioPrincipal principal,
                               @PathVariable Long id) {
        direccionService.eliminar(principal.getId(), id);
        return new MensajeDto("Dirección eliminada correctamente");
    }
}
