package com.estilotienda.api;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.http.MediaType;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.MvcResult;

import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
class FlujoCompraIntegrationTest {

    @Autowired
    private MockMvc mockMvc;

    @Autowired
    private ObjectMapper objectMapper;

    @Test
    void elCatalogoPublicoTieneLasTresCategorias() throws Exception {
        mockMvc.perform(get("/api/categorias"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.length()").value(3))
                .andExpect(jsonPath("$[0].slug").value("mujer"))
                .andExpect(jsonPath("$[1].slug").value("hombre"))
                .andExpect(jsonPath("$[2].slug").value("infantil"));

        mockMvc.perform(get("/api/productos").param("tamano", "6"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.contenido.length()").value(6))
                .andExpect(jsonPath("$.totalElementos").value(21));

        mockMvc.perform(get("/api/productos/destacados").param("limite", "4"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.length()").value(4));

        mockMvc.perform(get("/api/carrito"))
                .andExpect(status().isUnauthorized());
    }

    @Test
    void flujoCompletoDeRegistroCompraYCancelacion() throws Exception {
        MvcResult catalogo = mockMvc.perform(get("/api/productos")
                        .param("tamano", "1"))
                .andExpect(status().isOk())
                .andReturn();

        JsonNode productos = objectMapper.readTree(catalogo.getResponse().getContentAsString());
        long productoId = productos.path("contenido").get(0).path("id").asLong();

        mockMvc.perform(get("/api/productos/" + productoId))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.imagenes").isArray())
                .andExpect(jsonPath("$.imagenes").isNotEmpty())
                .andExpect(jsonPath("$.categoria.nombre").isNotEmpty());

        String email = "test-" + UUID.randomUUID() + "@demo.com";

        MvcResult registro = mockMvc.perform(post("/api/auth/registro")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("""
                                {
                                  "nombre": "Juan",
                                  "apellido": "Pérez",
                                  "email": "%s",
                                  "contrasena": "Clave1234"
                                }
                                """.formatted(email)))
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.token").isNotEmpty())
                .andExpect(jsonPath("$.usuario.email").value(email))
                .andReturn();

        JsonNode auth = objectMapper.readTree(registro.getResponse().getContentAsString());
        String token = auth.path("token").asText();
        String autorizacion = "Bearer " + token;

        MvcResult adminLogin = mockMvc.perform(post("/api/auth/login")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("""
                                {"email": "admin@estilotienda.com", "contrasena": "Admin123!"}
                                """))
                .andExpect(status().isOk())
                .andReturn();
        String tokenAdmin = objectMapper.readTree(adminLogin.getResponse().getContentAsString())
                .path("token").asText();

        mockMvc.perform(get("/api/admin/pedidos").header("Authorization", autorizacion))
                .andExpect(status().isForbidden());

        mockMvc.perform(post("/api/carrito/items")
                        .header("Authorization", autorizacion)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("{\"productoId\": %d, \"cantidad\": 2}".formatted(productoId)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.items.length()").value(1))
                .andExpect(jsonPath("$.cantidadItems").value(2))
                .andExpect(jsonPath("$.subtotal").isNumber());

        MvcResult direccion = mockMvc.perform(post("/api/direcciones")
                        .header("Authorization", autorizacion)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("""
                                {
                                  "alias": "Casa",
                                  "destinatario": "Juan Pérez",
                                  "telefono": "+51 987 654 321",
                                  "calle": "Av. Siempre Viva",
                                  "numero": "742",
                                  "pisoDepartamento": "2 A",
                                  "ciudad": "Lima",
                                  "provincia": "Lima",
                                  "codigoPostal": "15001",
                                  "pais": "Perú",
                                  "predeterminada": true
                                }
                                """))
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.predeterminada").value(true))
                .andReturn();

        long direccionId = objectMapper.readTree(direccion.getResponse().getContentAsString())
                .path("id").asLong();

        MvcResult pedido = mockMvc.perform(post("/api/pedidos")
                        .header("Authorization", autorizacion)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("""
                                {
                                  "direccionId": %d,
                                  "metodoPago": "TARJETA_SIMULADA",
                                  "notas": "Entregar por la tarde"
                                }
                                """.formatted(direccionId)))
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.estado").value("CONFIRMADO"))
                .andExpect(jsonPath("$.estadoPago").value("APROBADO"))
                .andExpect(jsonPath("$.pago.estado").value("APROBADO"))
                .andExpect(jsonPath("$.pago.referencia").isNotEmpty())
                .andExpect(jsonPath("$.items.length()").value(1))
                .andExpect(jsonPath("$.numeroPedido").isNotEmpty())
                .andReturn();

        JsonNode pedidoJson = objectMapper.readTree(pedido.getResponse().getContentAsString());
        long pedidoId = pedidoJson.path("id").asLong();
        assertThat(pedidoJson.path("total").asDouble()).isGreaterThan(0);

        mockMvc.perform(get("/api/carrito").header("Authorization", autorizacion))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.cantidadItems").value(0));

        mockMvc.perform(get("/api/pedidos").header("Authorization", autorizacion))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.totalElementos").value(1))
                .andExpect(jsonPath("$.contenido[0].numeroPedido").value(pedidoJson.path("numeroPedido").asText()));

        mockMvc.perform(post("/api/pedidos/" + pedidoId + "/cancelar")
                        .header("Authorization", autorizacion))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.estado").value("CANCELADO"))
                .andExpect(jsonPath("$.estadoPago").value("REEMBOLSADO"));

        mockMvc.perform(get("/api/admin/pedidos").header("Authorization", "Bearer " + tokenAdmin))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.totalElementos").value(1));
    }
}
