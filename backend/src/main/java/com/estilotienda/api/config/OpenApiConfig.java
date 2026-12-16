package com.estilotienda.api.config;

import io.swagger.v3.oas.models.Components;
import io.swagger.v3.oas.models.OpenAPI;
import io.swagger.v3.oas.models.info.Contact;
import io.swagger.v3.oas.models.info.Info;
import io.swagger.v3.oas.models.security.SecurityRequirement;
import io.swagger.v3.oas.models.security.SecurityScheme;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;

@Configuration
public class OpenApiConfig {

    @Bean
    public OpenAPI estiloTiendaOpenAPI() {
        final String esquema = "bearerAuth";

        return new OpenAPI()
                .info(new Info()
                        .title("Estilo Tienda API")
                        .description("API REST del ecommerce de ropa Estilo Tienda. "
                                + "Catálogo Mujer, Hombre e Infantil, carrito y pedidos.")
                        .version("1.0.0")
                        .contact(new Contact().name("Estilo Tienda").email("hola@estilotienda.com")))
                .addSecurityItem(new SecurityRequirement().addList(esquema))
                .components(new Components().addSecuritySchemes(esquema,
                        new SecurityScheme()
                                .name(esquema)
                                .type(SecurityScheme.Type.HTTP)
                                .scheme("bearer")
                                .bearerFormat("JWT")));
    }
}
