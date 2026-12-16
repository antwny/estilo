package com.estilotienda.api.web;

import com.estilotienda.api.dto.MensajeDto;
import com.estilotienda.api.dto.auth.ActualizarPerfilRequest;
import com.estilotienda.api.dto.auth.AuthResponse;
import com.estilotienda.api.dto.auth.CambiarContrasenaRequest;
import com.estilotienda.api.dto.auth.LoginRequest;
import com.estilotienda.api.dto.auth.RegistroRequest;
import com.estilotienda.api.dto.auth.UsuarioDto;
import com.estilotienda.api.security.UsuarioPrincipal;
import com.estilotienda.api.servicio.AuthService;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/auth")
@RequiredArgsConstructor
@Tag(name = "Autenticación")
public class AuthController {

    private final AuthService authService;

    @PostMapping("/registro")
    public ResponseEntity<AuthResponse> registro(@Valid @RequestBody RegistroRequest solicitud) {
        return ResponseEntity.status(HttpStatus.CREATED).body(authService.registrar(solicitud));
    }

    @PostMapping("/login")
    public AuthResponse login(@Valid @RequestBody LoginRequest solicitud) {
        return authService.login(solicitud);
    }

    @GetMapping("/perfil")
    public UsuarioDto perfil(@AuthenticationPrincipal UsuarioPrincipal principal) {
        return authService.perfil(principal.getId());
    }

    @PutMapping("/perfil")
    public UsuarioDto actualizarPerfil(@AuthenticationPrincipal UsuarioPrincipal principal,
                                       @Valid @RequestBody ActualizarPerfilRequest solicitud) {
        return authService.actualizarPerfil(principal.getId(), solicitud);
    }

    @PutMapping("/contrasena")
    public MensajeDto cambiarContrasena(@AuthenticationPrincipal UsuarioPrincipal principal,
                                        @Valid @RequestBody CambiarContrasenaRequest solicitud) {
        authService.cambiarContrasena(principal.getId(), solicitud);
        return new MensajeDto("Contraseña actualizada correctamente");
    }
}
