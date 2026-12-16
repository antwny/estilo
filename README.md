# Estilo Tienda

Ecommerce de ropa completo con **backend Spring Boot + MySQL** y **app iOS en SwiftUI**.
Catálogo inicial de **Mujer, Hombre e Infantil**, autenticación JWT, carrito, direcciones,
pedidos, favoritos, reseñas, **panel de administración integrado en la app** y **pagos simulados**.
Los precios se muestran en **soles peruanos (PEN)**.

> La administración se realiza desde la pestaña **Panel** de la app iOS, visible solo para
> usuarios con rol `ADMIN`. La API administrativa también está documentada en Swagger.

> **Esta Mac:** el proyecto ya está instalado y funcionando con MySQL local (sin Docker).
> Para el estado actual, los comandos exactos y la solución de problemas, usá
> [`INSTRUCCIONES.txt`](INSTRUCCIONES.txt). Este README queda como referencia completa.

## Estructura

```
estilo-main/
├── backend/                     API REST (Spring Boot 3.5.5 · Java 21)
│   ├── src/main/java/com/estilotienda/api/
│   │   ├── dominio/             Entidades JPA (tablas en español)
│   │   ├── repositorio/         Spring Data JPA
│   │   ├── dto/                 DTOs de entrada y salida
│   │   ├── servicio/            Lógica de negocio (pedidos, stock, pagos)
│   │   ├── web/                 Controladores REST
│   │   ├── security/            JWT, filtros y UserDetails
│   │   ├── config/              Seguridad, CORS y OpenAPI
│   │   └── error/               Manejo global de errores
│   ├── src/main/resources/
│   │   ├── application.yml
│   │   └── db/migration/        Flyway: V1 esquema · V2 datos iniciales · V3 catálogo ampliado
│   ├── src/test/                Tests de integración con H2
│   └── docker-compose.yml       MySQL 8.4 listo para usar
└── ios/                         App SwiftUI (iOS 17+)
    ├── project.yml              Especificación de XcodeGen
    ├── EstiloTienda.xcodeproj/   Proyecto Xcode incluido; regenerable con XcodeGen
    └── EstiloTienda/            Código fuente
```

---

## Stack

| Capa | Tecnología |
|------|------------|
| Backend | Spring Boot 3.5.5, Java 21, Maven |
| Persistencia | MySQL 8.4, Hibernate/JPA, Flyway |
| Seguridad | Spring Security, JWT (jjwt 0.12.6), BCrypt |
| Documentación | springdoc / Swagger UI |
| Tests | JUnit 5, MockMvc, H2 en modo MySQL |
| iOS | SwiftUI, iOS 17, Observation, Keychain, XcodeGen |

---

## Puesta en marcha del backend

### 1. Requisitos

- JDK 21
- Maven 3.9+
- Docker Desktop (recomendado en general) o MySQL 8 instalado localmente
- En macOS, Xcode si se va a ejecutar la app iOS; las herramientas de línea de comandos no alcanzan para `xcodebuild`

> **En esta Mac** ya están instalados Java 21, Maven, MySQL 8.4 vía Homebrew, Xcode 26.3 y
> XcodeGen. Docker no está instalado: la base de datos corre como servicio local.
> Los pasos concretos están en [`INSTRUCCIONES.txt`](INSTRUCCIONES.txt).

### 2. Base de datos

**Opción A — Docker:**

```bash
docker compose -f backend/docker-compose.yml up -d
```

Levanta MySQL en `localhost:3306` con:

- Base: `estilo_tienda`
- Usuario: `estilo`
- Contraseña: `estilo123`

**Opción B — MySQL local (Homebrew en macOS):**

```bash
brew install mysql@8.4
brew services start mysql@8.4
```

Luego creá la base y el usuario (una sola vez):

```sql
CREATE DATABASE estilo_tienda CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
CREATE USER 'estilo'@'localhost' IDENTIFIED BY 'estilo123';
GRANT ALL PRIVILEGES ON estilo_tienda.* TO 'estilo'@'localhost';
FLUSH PRIVILEGES;
```

`mysql@8.4` es *keg-only*: usá `/opt/homebrew/opt/mysql@8.4/bin/mysql` o agregá esa
carpeta al `PATH`.

Flyway crea las tablas y carga los datos iniciales en el primer arranque.

### 3. Ejecutar la API

```bash
# macOS con Homebrew (esta Mac):
export JAVA_HOME=/opt/homebrew/opt/openjdk@21/libexec/openjdk.jdk/Contents/Home

# Si el JDK 21 está instalado en /Library/Java/JavaVirtualMachines:
# export JAVA_HOME=$(/usr/libexec/java_home -v 21)

mvn -f backend/pom.xml spring-boot:run
```

> Maven puede tener otro JDK configurado por defecto (en esta Mac usa Java 27).
> Exportá `JAVA_HOME` antes de arrancar para compilar con Java 21.

La API queda disponible en `http://localhost:8080/api`.

- **Swagger UI:** http://localhost:8080/swagger-ui.html
- **OpenAPI JSON:** http://localhost:8080/v3/api-docs

### 4. Variables de entorno

| Variable | Valor por defecto | Descripción |
|---|---|---|
| `DB_URL` | `jdbc:mysql://localhost:3306/estilo_tienda...` | URL JDBC |
| `DB_USER` | `estilo` | Usuario de MySQL |
| `DB_PASSWORD` | `estilo123` | Contraseña de MySQL |
| `JWT_SECRET` | secreto de desarrollo | **Cambiar en producción** (base64, ≥ 32 bytes) |
| `JWT_EXPIRACION_MINUTOS` | `10080` (7 días) | Vigencia del token |
| `PORT` | `8080` | Puerto del servidor |
| `COSTO_ENVIO` | `12` | Costo de envío en soles (PEN) |
| `ENVIO_GRATIS_DESDE` | `199` | Umbral de envío gratis en soles (PEN) |
| `CORS_ORIGENES` | `http://localhost:3000,...` | Orígenes permitidos, separados por coma |

### 5. Tests

```bash
mvn -f backend/pom.xml test
```

Los tests usan H2 en modo MySQL y no necesitan Docker. Cubren registro/login,
catálogo público, restricciones 401/403, carrito, direcciones, checkout simulado,
cancelación con reposición de stock y listado de pedidos como administrador.

---

## Credenciales de prueba

La app **no muestra accesos rápidos ni botones de cuenta demo** en la pantalla de ingreso.
Para probarla, inicia sesión manualmente con cualquiera de estas cuentas:

| Rol | Correo | Contraseña |
|---|---|---|
| Usuaria | `lucia@demo.com` | `Demo123!` |
| Usuaria | `sofia@demo.com` | `Demo123!` |
| Usuario | `martin@demo.com` | `Demo123!` |
| Administrador | `admin@estilotienda.com` | `Admin123!` |

La cuenta de Lucía incluye favoritos y dos direcciones de ejemplo.

---

## Datos iniciales

- **3 categorías:** Mujer, Hombre e Infantil.
- **21 productos** (7 por categoría) con SKU, precio, oferta, stock e imágenes.
- Imágenes de ejemplo servidas desde Unsplash (requieren conexión a internet).
- Reseñas de ejemplo y calificaciones promedio ya calculadas.
- Favoritos y direcciones de la cuenta demo.
- Moneda: **PEN (soles peruanos)**. Envío `S/ 12`; gratis desde `S/ 199`.

Las tablas y columnas están en español: `usuarios`, `categorias`, `productos`,
`imagenes_producto`, `carrito_items`, `direcciones`, `pedidos`, `pedido_items`,
`pagos`, `resenas`, `favoritos`.

---

## API principal

### Públicas

| Método | Ruta | Descripción |
|---|---|---|
| `POST` | `/api/auth/registro` | Crear cuenta |
| `POST` | `/api/auth/login` | Iniciar sesión (devuelve JWT) |
| `GET` | `/api/categorias` | Listar categorías activas |
| `GET` | `/api/categorias/{slug}` | Detalle de categoría |
| `GET` | `/api/productos` | Catálogo con `categoriaId`, `buscar`, `orden`, `pagina`, `tamano` |
| `GET` | `/api/productos/destacados` | Productos destacados |
| `GET` | `/api/productos/novedades` | Últimos productos |
| `GET` | `/api/productos/{id}` | Detalle de producto |
| `GET` | `/api/productos/{id}/resenas` | Reseñas del producto |

Órdenes disponibles: `relevancia`, `nuevos`, `precio_asc`, `precio_desc`, `mejor_valorados`.

Ejemplo de login (el campo se llama `email`):

```bash
curl -X POST http://localhost:8080/api/auth/login \
  -H 'Content-Type: application/json' \
  -d '{"email":"lucia@demo.com","contrasena":"Demo123!"}'
```

### Requieren JWT (`Authorization: Bearer <token>`)

| Método | Ruta | Descripción |
|---|---|---|
| `GET` | `/api/auth/perfil` | Datos del usuario |
| `PUT` | `/api/auth/perfil` | Actualizar nombre, apellido y teléfono |
| `PUT` | `/api/auth/contrasena` | Cambiar contraseña |
| `GET` | `/api/favoritos` | Listar favoritos |
| `POST` | `/api/favoritos/{productoId}` | Alternar favorito |
| `DELETE` | `/api/favoritos/{productoId}` | Quitar favorito |
| `GET` | `/api/carrito` | Ver carrito |
| `POST` | `/api/carrito/items` | Agregar producto |
| `PUT` | `/api/carrito/items/{itemId}` | Cambiar cantidad |
| `DELETE` | `/api/carrito/items/{itemId}` | Quitar ítem |
| `DELETE` | `/api/carrito` | Vaciar carrito |
| `GET` | `/api/direcciones` | Listar direcciones |
| `POST` | `/api/direcciones` | Crear dirección |
| `PUT` | `/api/direcciones/{id}` | Editar dirección |
| `DELETE` | `/api/direcciones/{id}` | Eliminar dirección |
| `POST` | `/api/pedidos` | Checkout y creación del pedido |
| `GET` | `/api/pedidos` | Historial paginado |
| `GET` | `/api/pedidos/{id}` | Detalle del pedido |
| `POST` | `/api/pedidos/{id}/cancelar` | Cancelar y reponer stock |
| `POST` | `/api/productos/{id}/resenas` | Publicar reseña |

### Administrador (`ROLE_ADMIN`)

| Método | Ruta | Descripción |
|---|---|---|
| `GET` | `/api/admin/resumen` | Métricas del panel: ventas, pedidos, clientes y stock bajo |
| `GET` | `/api/admin/productos` | Catálogo completo con `buscar`, `categoriaId`, `estado`, `pagina`, `tamano` |
| `GET` | `/api/admin/productos/{id}` | Ficha completa de un producto, incluido su estado |
| `POST` | `/api/admin/productos` | Crear producto |
| `PUT` | `/api/admin/productos/{id}` | Editar producto |
| `PATCH` | `/api/admin/productos/{id}/estado` | Activar o desactivar un producto |
| `DELETE` | `/api/admin/productos/{id}` | Desactivar producto |
| `GET` | `/api/admin/pedidos` | Ver todos los pedidos con `estado`, `buscar`, `pagina`, `tamano` |
| `GET` | `/api/admin/pedidos/{id}` | Detalle de cualquier pedido |
| `PATCH` | `/api/admin/pedidos/{id}/estado` | Cambiar estado del pedido |

El panel iOS usa estos endpoints para mostrar indicadores, gráfico de ventas de los
últimos 7 días, pedidos recientes, alertas de stock, gestión del catálogo y seguimiento
de pedidos con cambio de estado y cancelación con reposición de stock.

Estados de pedido: `PENDIENTE`, `CONFIRMADO`, `ENVIADO`, `ENTREGADO`, `CANCELADO`.
Estados de pago: `PENDIENTE`, `APROBADO`, `RECHAZADO`, `REEMBOLSADO`.

---

## Pagos simulados

No se integra una pasarela real. El comportamiento es:

- **Tarjeta de crédito o débito:** el pedido se crea `CONFIRMADO` y el pago `APROBADO` de inmediato,
  con una referencia `ET-...`. No se realiza ningún cobro.
- **Efectivo al recibir:** el pedido queda `PENDIENTE` y el pago `PENDIENTE` hasta que el
  administrador marca el pedido como `ENTREGADO`.
- **Cancelación:** si el pago estaba aprobado, pasa a `REEMBOLSADO` (reembolso simulado) y
  el stock se repone automáticamente.

La lógica está centralizada en `PedidoService`, pensada para reemplazar la simulación por
Stripe o MercadoPago sin modificar los controladores.

---

## App iOS

### Requisitos

- macOS con **Xcode 15 o superior** (iOS 17 SDK; en esta Mac hay Xcode 26.3)
- [XcodeGen](https://github.com/yonaskolb/XcodeGen) (`brew install xcodegen`)

Si `xcodebuild` o `simctl` responden que no encuentran Xcode, seleccioná la app en
**Xcode > Settings > Locations > Command Line Tools** o ejecutá una sola vez:

```bash
sudo xcode-select --switch /Applications/Xcode.app/Contents/Developer
```

Como alternativa temporal por terminal: `export DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer`.

### Generar y abrir

```bash
cd ios
xcodegen generate
open EstiloTienda.xcodeproj
```

En Xcode elige un simulador de iPhone y ejecuta. El backend debe estar corriendo en
`http://localhost:8080/api` (el simulador comparte la red del Mac).

### Pantallas incluidas

- Splash y sesión persistente con JWT en **Keychain**
- Inicio editorial con categorías, destacados y novedades
- Catálogo con filtros, orden y paginación
- Búsqueda con debounce
- Detalle de producto con galería, stock, reseñas y publicación de reseñas
- Favoritos sincronizados
- Carrito con cantidades, progreso de envío gratis y resumen
- Checkout con direcciones y pago con tarjeta o efectivo al recibir
- Confirmación de compra y detalle de pedido con cancelación
- Perfil: pedidos, direcciones, edición de datos y cambio de contraseña
- Panel de administración (solo rol `ADMIN`): métricas, ventas de 7 días, pedidos recientes,
  alertas de stock, CRUD de catálogo y gestión de pedidos con cambio de estado

### Configurar la URL de la API

El valor por defecto está en `ios/project.yml` (`API_BASE_URL`) y se copia al `Info.plist`
al generar el proyecto. También se puede sobrescribir con una variable de entorno del
esquema de Xcode:

```
API_BASE_URL = http://192.168.1.50:8080/api
```

**Para probar en un iPhone físico**, usa la IP local de tu Mac y agrega esa IP como
excepción ATS en `Info.plist` (o sirve la API por HTTPS). El simulador no necesita cambios.

---

## Notas para producción

- Definir `JWT_SECRET` con un secreto propio y rotarlo periódicamente.
- Cambiar las contraseñas demo y desactivar las cuentas de ejemplo.
- Restringir CORS a los orígenes reales.
- Configurar HTTPS y quitar las excepciones ATS de desarrollo.
- Reemplazar el pago simulado por una pasarela real y agregar webhooks.
- Evaluar un backoffice web si se necesita gestión masiva de catálogo e inventario.
