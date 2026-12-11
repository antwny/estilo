package com.estilotienda.api.dto.auth;

public record AuthResponse(
        String token,
        String tipo,
        long expiraEnSegundos,
        UsuarioDto usuario
) {
}
