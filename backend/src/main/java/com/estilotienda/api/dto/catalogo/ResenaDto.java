package com.estilotienda.api.dto.catalogo;

import com.estilotienda.api.dominio.Resena;

import java.time.LocalDateTime;

public record ResenaDto(
        Long id,
        String autor,
        int calificacion,
        String comentario,
        LocalDateTime fechaCreacion
) {
    public static ResenaDto desde(Resena resena) {
        String nombre = resena.getUsuario().getNombre();
        String apellido = resena.getUsuario().getApellido();
        String autor = apellido == null || apellido.isBlank()
                ? nombre
                : nombre + " " + apellido.substring(0, 1).toUpperCase() + ".";
        return new ResenaDto(
                resena.getId(),
                autor,
                resena.getCalificacion(),
                resena.getComentario(),
                resena.getFechaCreacion()
        );
    }
}
