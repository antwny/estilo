package com.estilotienda.api.dto.auth;

import com.estilotienda.api.dominio.Usuario;

public record UsuarioDto(
        Long id,
        String nombre,
        String apellido,
        String email,
        String telefono,
        String rol
) {
    public static UsuarioDto desde(Usuario usuario) {
        return new UsuarioDto(
                usuario.getId(),
                usuario.getNombre(),
                usuario.getApellido(),
                usuario.getEmail(),
                usuario.getTelefono(),
                usuario.getRol().name()
        );
    }
}
