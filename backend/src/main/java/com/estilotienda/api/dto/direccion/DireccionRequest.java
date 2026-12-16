package com.estilotienda.api.dto.direccion;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;

public record DireccionRequest(
        @NotBlank(message = "El alias es obligatorio")
        @Size(max = 60, message = "El alias no puede superar los 60 caracteres")
        String alias,

        @NotBlank(message = "El destinatario es obligatorio")
        @Size(max = 120, message = "El destinatario no puede superar los 120 caracteres")
        String destinatario,

        @NotBlank(message = "El teléfono es obligatorio")
        @Size(max = 40, message = "El teléfono no puede superar los 40 caracteres")
        String telefono,

        @NotBlank(message = "La calle es obligatoria")
        @Size(max = 160, message = "La calle no puede superar los 160 caracteres")
        String calle,

        @NotBlank(message = "El número es obligatorio")
        @Size(max = 20, message = "El número no puede superar los 20 caracteres")
        String numero,

        @Size(max = 60, message = "El piso o departamento no puede superar los 60 caracteres")
        String pisoDepartamento,

        @NotBlank(message = "La ciudad es obligatoria")
        @Size(max = 100, message = "La ciudad no puede superar los 100 caracteres")
        String ciudad,

        @NotBlank(message = "La provincia es obligatoria")
        @Size(max = 100, message = "La provincia no puede superar los 100 caracteres")
        String provincia,

        @NotBlank(message = "El código postal es obligatorio")
        @Size(max = 20, message = "El código postal no puede superar los 20 caracteres")
        String codigoPostal,

        @NotBlank(message = "El país es obligatorio")
        @Size(max = 80, message = "El país no puede superar los 80 caracteres")
        String pais,

        boolean predeterminada
) {
}
