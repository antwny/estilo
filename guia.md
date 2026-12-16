---
title: Guía de sustentación de Estilo Tienda
aliases:
  - Sustentación Estilo Tienda
tags:
  - swift
  - swiftui
  - spring-boot
  - mysql
  - sustentacion
  - ecommerce
---

# 🛍️ Guía de sustentación: Estilo Tienda

> [!abstract] Propósito
> Esta nota es un guion de estudio y exposición del proyecto que existe en este repositorio. Describe lo que hace el código, los conceptos que conviene dominar, una demostración sugerida y respuestas orientativas. Está escrita para alguien que recién comienza con Swift. **Última revisión del código: diciembre de 2026.**

> [!important] Frase de apertura de 30 segundos
> «Estilo Tienda es una aplicación de comercio electrónico de ropa para iPhone. Su interfaz está desarrollada con SwiftUI; se comunica por HTTP y JSON con una API REST en Spring Boot; y la API persiste usuarios, productos y pedidos en MySQL. El sistema permite navegar un catálogo, registrarse, gestionar favoritos y carrito, crear pedidos y administrar productos y pedidos. La seguridad usa JWT y roles. El pago es una simulación explícita para probar el flujo sin una pasarela real».

## 🧭 Mapa de navegación

| Necesito preparar… | Ir a… |
|---|---|
| La idea central y el alcance | [[#🎯 Visión general]] |
| La explicación técnica global | [[#🏗️ Arquitectura de extremo a extremo]] |
| Entender Swift desde cero | [[#🦉 Swift y SwiftUI desde cero]] |
| Explicar la app | [[#📱 Arquitectura de la app iOS]] |
| Explicar el servidor | [[#☕ Arquitectura del backend]] |
| Exponer rutas y JSON | [[#🌐 API REST y contratos]] |
| Explicar las tablas | [[#🗄️ Base de datos y modelo de datos]] |
| Narrar la compra | [[#🛒 Flujos de negocio]] |
| Defender la seguridad | [[#🔐 Seguridad y límites reales]] |
| Ejecutar una demo | [[#🎬 Guion de demostración]] |
| Practicar preguntas | [[#🎓 Preguntas de sustentación y respuestas guía]] |
| Repasar vocabulario | [[#📚 Glosario esencial]] |

---

## 🎯 Visión general

**Problema que resuelve.** Una tienda de ropa necesita mostrar su catálogo, recibir pedidos y consultar su operación diaria. La app presenta productos organizados en Mujer, Hombre e Infantil. Una persona puede mirar productos antes de entrar a su cuenta; para guardar favoritos, armar un carrito o comprar necesita autenticarse. El administrador tiene un panel en la misma app para ver indicadores, gestionar el catálogo y revisar pedidos. Esta separación de acciones públicas, privadas y administrativas constituye un buen hilo conductor para toda la exposición.

**Alcance funcional comprobable.** El repositorio contiene pantallas de inicio, búsqueda, catálogo, detalle, favoritos, carrito, checkout, pedidos, perfil y administración. El backend expone los recursos correspondientes. El catálogo inicial contiene 21 productos distribuidos entre tres categorías, datos de demostración, reseñas e imágenes por URL. Los precios están expresados en soles peruanos. El envío cuesta S/ 12 y se vuelve gratuito desde un subtotal de S/ 199 con la configuración de desarrollo. El servidor calcula los importes definitivos; los valores de la app sirven para mostrar textos de referencia.

**Tecnologías y sus responsabilidades.** Swift es el lenguaje de la app; SwiftUI construye las vistas y Observation permite que la interfaz reaccione a cambios de estado. `URLSession` efectúa llamadas de red, `Codable` convierte JSON a modelos y viceversa, y Keychain guarda el token de acceso. Java 21 ejecuta Spring Boot 3.5.5; Spring MVC recibe solicitudes, Spring Security protege recursos, Spring Data JPA accede a MySQL y Flyway aplica migraciones. Maven compila y ejecuta pruebas. Swagger UI muestra la especificación OpenAPI generada por springdoc.

**Alcance de la demostración.** Se puede enseñar un ciclo completo: abrir catálogo, iniciar sesión, agregar producto, crear dirección, confirmar pedido y consultar el resultado; después, iniciar como administrador para revisar el pedido. La tarjeta es `TARJETA_SIMULADA`: el sistema marca un pago aprobado, pero no contacta un banco ni procesa dinero. El reembolso también es una transición de estado simulada. Conviene decirlo sin ambigüedad porque muestra que se conoce el límite del prototipo.

> [!tip] Tres ideas para memorizar
> 1. **La app muestra y solicita; la API decide y valida.**  
> 2. **El pedido conserva una fotografía del precio y la dirección al comprar.**  
> 3. **El JWT identifica al usuario; las reglas del backend autorizan cada operación.**

### Objetivos que puedes formular en la exposición

Un objetivo general razonable es desarrollar un prototipo móvil de comercio electrónico que permita consultar productos y gestionar pedidos de forma persistente. Como objetivos específicos, puedes mencionar el diseño de la interfaz iOS, la creación de una API de recursos, el modelado relacional de clientes y compras, el control de acceso por roles y la validación de un flujo de compra con pruebas de integración. Presenta estos puntos como descripción del proyecto, no como métricas de negocio ni logros de producción que el repositorio no pueda demostrar.

---

## 🏗️ Arquitectura de extremo a extremo

El sistema está dividido en tres piezas que se ejecutan por separado. La app iOS es el **cliente**: recibe gestos, mantiene el estado visible y envía solicitudes. La API es el **servidor**: aplica autenticación, reglas de negocio y persistencia. MySQL es la **base de datos**: guarda entidades duraderas. Esta arquitectura cliente-servidor evita que el teléfono se conecte directamente a las tablas, exponga credenciales de base de datos o decida por sí solo el total de una compra.

```mermaid
flowchart LR
    P[Persona en iPhone] --> V[SwiftUI Views]
    V --> S[AppState y modelos]
    S --> C[APIClient / URLSession]
    C -->|HTTP + JSON + Bearer JWT| F[Spring Security]
    F --> W[Controladores REST]
    W --> B[Servicios de negocio]
    B --> R[Repositorios JPA]
    R --> D[(MySQL)]
    M[Flyway] --> D
```

Una interacción concreta explica el diagrama mejor que una lista de nombres. Al tocar «Comprar», `CheckoutView` llama a `APIClient.shared.crearPedido`. `APIClient` codifica el cuerpo JSON, agrega el encabezado `Authorization: Bearer ...` si hay token y usa `URLSession` para enviar `POST /api/pedidos`. Spring Security verifica el JWT; `PedidoController` delega en `PedidoService`; el servicio obtiene dirección y carrito del usuario, bloquea los productos, vuelve a calcular precios y stock, crea el pedido y el pago, y vacía el carrito. JPA persiste el resultado en MySQL. La respuesta JSON vuelve a la app, que la decodifica como `Pedido` y presenta la confirmación.

La comunicación es **sin estado de sesión en el servidor** (`STATELESS`): cada solicitud privada incluye su token. Esto no significa que el sistema carezca de datos persistentes; los productos, usuarios y pedidos viven en la base. Significa que el servidor no guarda una sesión HTTP tradicional para recordar quién llama. En términos de arquitectura, la autenticación se transporta con cada petición y la información de negocio se consulta o actualiza en MySQL.

**Estructura del repositorio.** `backend/` agrupa el proyecto Maven, fuentes Java, migraciones y pruebas. `ios/` contiene el proyecto Xcode, la especificación `project.yml` de XcodeGen y el código Swift. `README.md` describe el alcance general y `INSTRUCCIONES.txt` contiene indicaciones de arranque de una instalación concreta. En la defensa es útil mostrar que las rutas de archivos coinciden con las responsabilidades del diagrama: `ios/EstiloTienda/Core/APIClient.swift`, `backend/src/main/java/com/estilotienda/api/web/`, `.../servicio/`, `.../repositorio/` y `backend/src/main/resources/db/migration/`.

**Decisión de diseño importante.** El panel de administración está dentro de la misma app. `RootView` elige la pestaña «Panel» cuando el usuario tiene rol `ADMIN`; para un usuario común muestra «Favoritos». Esto mejora la experiencia de navegación, pero la protección verdadera reside en `SecurityConfig`, que restringe `/api/admin/**` al rol administrativo. Si alguien modifica la interfaz para mostrar el botón, la API todavía debe impedirle acceder.

---

## 🦉 Swift y SwiftUI desde cero

### ¿Qué es Swift?

Swift es el lenguaje con el que se escribe la app iOS. Un archivo `.swift` contiene definiciones de tipos, funciones y propiedades. Es un lenguaje con tipado estático: el compilador conoce el tipo de cada valor. Por ejemplo, `var carritoCantidad = 0` infiere un entero, mientras `var usuario: Usuario?` indica que puede haber un `Usuario` o no. `let` declara una referencia que no cambia después de asignarse; `var` permite modificarla. La inferencia de tipos reduce ruido, pero conviene decir el tipo de forma explícita cuando ayuda a entender la intención.

**Optional (`?`).** En Swift, `Usuario?` no equivale a un `Usuario` seguro. Antes de usarlo hay que comprobar si contiene un valor. En `AppState`, `usuario` es opcional porque una persona puede no haber iniciado sesión; `usuario?.rol == "ADMIN"` compara el rol solo si existe. `if let` abre una rama en la que el valor ya fue comprobado. `guard let` hace la comprobación al inicio y sale pronto de una función si falta el dato. Esta disciplina evita muchas referencias nulas que en otros lenguajes provocarían errores en tiempo de ejecución.

**`struct`, `class` y `enum`.** Las vistas SwiftUI son `struct`: valores pequeños que SwiftUI puede reconstruir cuando cambia su estado. `AppState` es una `final class` porque representa un objeto compartido con identidad y cambios a lo largo de la vida de la app. `enum TabPrincipal` enumera las pestañas posibles y evita usar textos sueltos como `"inicio"` o `"carrito"`. La elección no es puramente estética: el compilador puede avisar si se olvida manejar uno de los casos de un `enum`.

**Propiedades calculadas.** `AppState.autenticado` devuelve `token != nil && usuario != nil`, y `esAdmin` evalúa `usuario?.rol == "ADMIN"`. Se calculan al consultarlas; no se guardan como columnas ni se sincronizan manualmente. En una vista, `body` también es una propiedad calculada que describe qué interfaz corresponde al estado actual. SwiftUI compara y actualiza la pantalla cuando cambian los datos observados.

**Funciones asíncronas.** Una llamada a red tarda un tiempo indeterminado. `async` permite suspender una función mientras llega la respuesta; `await` marca el punto donde ocurre esa espera. `try` indica que la operación puede lanzar un error. Por eso se ve un patrón como `do { let pedido = try await APIClient.shared.crearPedido(...) } catch { ... }`. No quiere decir que el programa entero se congele: la interfaz puede seguir respondiendo mientras la tarea espera. `Task { ... }` inicia una tarea asíncrona desde un evento de UI como un botón.

```swift
func confirmar() async {
    do {
        let pedido = try await APIClient.shared.crearPedido(
            direccionId: direccion.id,
            metodoPago: .tarjeta,
            notas: nil
        )
        pedidoCreado = pedido
    } catch {
        mensajeError = error.localizedDescription
    }
}
```

> [!note] Sobre el ejemplo
> Es un ejemplo didáctico del patrón. Los nombres exactos del estado visual en `CheckoutView.swift` pueden ser diferentes; consulta esa vista para señalar las líneas reales durante una demostración de código.

**`Codable`.** Un modelo que implementa `Decodable` puede construirse desde JSON; uno que implementa `Encodable` puede enviarse como JSON. `Codable` combina ambos. `APIClient` usa un `JSONEncoder` para los cuerpos de petición y un `JSONDecoder` para las respuestas. Los nombres de campos del servidor deben coincidir con los modelos o tener una conversión explícita. `AppConfig.swift` define además una estrategia personalizada para interpretar fechas, porque las fechas de Java pueden llegar con distintos formatos de fracciones de segundo y sin zona horaria explícita.

### Si ya conoces Java: equivalencias para leer esta app

| Java | Swift en este proyecto | Dónde verlo |
|---|---|---|
| `public static void main` | `@main` y `App` | `App/EstiloTiendaApp.swift` |
| Objeto compartido de estado | `@Observable final class AppState` | `App/AppState.swift` |
| `null` y comprobación previa | `Usuario?`, `if let`, `guard let` | `AppState.usuario` y `APIClient.solicitar` |
| DTO para JSON | `struct` con `Codable`, `Encodable` o `Decodable` | `Models/Catalogo.swift` |
| `CompletableFuture` o trabajo asíncrono | `async`, `await` y `Task` | `APIClient.solicitar`, `BuscarView` |
| Excepción declarada y propagada | `throws`, `try` y `do/catch` | `APIClient` y `CheckoutView` |
| Callback o interfaz funcional | Cierre `() -> Void` | `CheckoutView.alConfirmarCompra` |
| Clase genérica `Pagina<T>` | `struct Pagina<T: Codable>` | `Models/Catalogo.swift` |

**Tres diferencias que conviene practicar en el código.** Una `struct` se copia por valor; una `class` comparte identidad. `body` no es un método que dibuja una vez: declara la vista para el estado actual y SwiftUI la vuelve a evaluar. `$estado.tab` es un `Binding`, es decir, una vía de lectura y escritura entre `TabView` y `AppState`; `estado.tab` solo lee o asigna directamente.

**Ejercicio de lectura.** Sigue este recorrido con el editor abierto: `EstiloTiendaApp` crea e inyecta `AppState`; `RootView` obtiene ese estado con `@Environment`; `BuscarView` inicia una tarea al cambiar el texto; `APIClient+Endpoints.productos` elige la ruta; `APIClient.solicitar` envía HTTP y decodifica una `Pagina<Producto>`; la vista asigna `respuesta.contenido` a `@State` y SwiftUI actualiza la cuadrícula. En cada paso identifica qué valor es `Optional`, dónde puede lanzarse un error y qué tarea puede cancelarse.

### ¿Qué aporta SwiftUI?

SwiftUI describe la interfaz de manera declarativa. En vez de decir «crea un botón, ubícalo, luego cambia su texto», una vista declara cómo debe verse según sus datos. Si `cargando` es verdadero, puede mostrar un `ProgressView`; cuando llegan productos, muestra la lista. Los modificadores como `.task`, `.sheet`, `.tint` y `.badge` transforman o conectan el comportamiento de la vista. `TabView` en `RootView` arma la navegación principal; las vistas de cada funcionalidad están en `Features/`.

En este proyecto se usan dos niveles de estado. `@State` guarda datos propios de una pantalla, como `texto` en búsqueda o `direcciones` en checkout. `@Environment(AppState.self)` obtiene el estado compartido: sesión, pestaña seleccionada, favoritos y contador del carrito. `@Observable` hace observable `AppState`, y `@Bindable` permite crear bindings a sus propiedades para controles que necesitan leer y escribir, como la selección de `TabView` o la presentación de una hoja. `@MainActor` expresa que los cambios de ese estado se coordinan en el actor principal, donde se actualiza la UI.

**Ejemplo real de concurrencia.** `InicioView` solicita categorías, destacados y novedades con `async let`, de modo que se pueden esperar tres resultados independientes. `BuscarView` usa `.task(id: texto)` y espera 350 milisegundos antes de consultar: al cambiar el texto, la tarea anterior se cancela y se reduce la cantidad de búsquedas innecesarias. Esto se llama *debounce*. No es una funcionalidad del servidor; es una estrategia de la interfaz para mejorar respuesta y uso de red.

**Recorrido de lectura recomendado.** Empieza por `EstiloTiendaApp.swift`, que crea un `AppState`, instala `RootView` e intenta restaurar la sesión. Sigue por `RootView.swift` para comprender las pestañas. Luego lee `AppState.swift`, `APIClient.swift`, `APIClient+Endpoints.swift` y los modelos en `Models/`. Termina con una vista concreta, por ejemplo `CarritoView` y `CheckoutView`. No necesitas memorizar cada modificador visual; sí poder narrar dónde se guarda un dato, quién llama a la API y quién actualiza la pantalla.

---

## 📱 Arquitectura de la app iOS

La organización de la app se parece a una separación por funcionalidades. `App/` contiene el punto de entrada y el estado global. `Core/` concentra configuración, red y Keychain. `Models/` define las formas de los datos. `Features/` agrupa pantallas por tema: autenticación, inicio, búsqueda, catálogo, detalle, favoritos, carrito, pedidos, perfil y administración. `Components/` reúne controles reutilizables; `Theme/` contiene colores y tipografía. Esta estructura permite localizar un cambio: un nuevo endpoint va en la extensión de `APIClient`, y una nueva pantalla de pedidos va en `Features/Pedidos/`.

`APIClient` es una instancia compartida (`shared`) que construye URLs desde `AppConfig.baseURL`. Acepta una ruta y parámetros de consulta, decide el método HTTP, codifica el cuerpo y agrega `Accept: application/json`. Cuando existe un token, agrega `Authorization: Bearer <token>`. Luego `URLSession` envía la solicitud. Una respuesta 2xx se decodifica al tipo esperado; un 401 se convierte en `APIError.noAutorizado`; otros códigos se empaquetan con el mensaje y los detalles enviados por la API. Esta centralización evita copiar la misma lógica HTTP en cada vista.

`APIClient+Endpoints.swift` asigna nombres cercanos al negocio a las rutas: `iniciarSesion`, `productos`, `agregarAlCarrito`, `crearPedido`, `resumenAdmin`, etc. Es una capa de conveniencia. No contiene las reglas decisivas de stock o cobro; esas viven en el servidor. La app tiene tipos de dominio como `Carrito`, `Pedido`, `Producto` y `Pagina<T>`, que permiten que una vista trabaje con propiedades en vez de buscar claves de un diccionario JSON a mano.

El token JWT se guarda con `Llavero.swift` mediante las API de Keychain. El registro usa la clase `kSecClassGenericPassword`, el servicio `com.estilotienda.app` y `kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly`. Al cerrar sesión, se borra la entrada del Keychain y los datos cacheados. El usuario de la sesión se serializa en `UserDefaults` para mostrar datos de forma rápida al abrir; la app llama a `/api/auth/perfil` para intentar refrescarlo. Si la respuesta es 401, cierra sesión. Si falla la red por otro motivo, conserva la sesión cacheada hasta poder reconectar. Por ello, una pantalla que muestre «Panel» a partir del caché no garantiza acceso real: la API sigue controlando sus endpoints.

La URL de la API se puede suministrar como variable de entorno del esquema de Xcode, como clave `API_BASE_URL` del `Info.plist` o, finalmente, usar `http://localhost:8080/api`. `ios/project.yml` declara iOS 17, Swift 5, el identificador del paquete, el recurso de fuente Manrope y una excepción ATS para comunicación HTTP local. En el simulador, `localhost` corresponde al equipo que ejecuta el simulador. En un iPhone físico hay que usar una dirección accesible de la máquina servidora y configurar transporte seguro o una excepción de desarrollo adecuada.

> [!warning] Punto honesto para defender
> La interfaz puede ocultar una acción o mostrar un error amable, pero cualquier cliente podría invocar la API con otra herramienta. La autorización siempre debe verificarse del lado del servidor. Tampoco se debe considerar al caché de `UserDefaults` como fuente de verdad del rol.

---

## ☕ Arquitectura del backend

El backend es una aplicación Spring Boot organizada en capas. En `web/` hay controladores REST con anotaciones como `@RestController`, `@GetMapping`, `@PostMapping` y `@RequestBody`. Su trabajo es interpretar HTTP, validar DTOs y llamar servicios. En `servicio/` están las reglas: cuándo puede crearse un pedido, cómo se calcula el total, quién puede editar una dirección, qué pasa al cancelar. En `repositorio/` hay interfaces Spring Data JPA para consultar o guardar entidades. `dominio/` contiene las clases que se mapean a tablas. `dto/` define mensajes de entrada y salida. `security/`, `config/` y `error/` cubren autenticación, configuración y errores.

Una **entidad JPA** representa datos persistentes y relaciones. Un **DTO** es la forma pública de una solicitud o respuesta. La distinción evita que el API exponga directamente todos los campos de una entidad, por ejemplo `contrasena_hash`. Los DTOs también pueden añadir campos calculados o limitar la información según el caso. `ProductoResumenDto` sirve al listado, mientras `ProductoDto` aporta un detalle mayor; `PedidoResumenDto` sirve al historial y `PedidoDto` al detalle de una compra.

Los servicios usan `@Transactional` en operaciones que deben completarse como una unidad. En `PedidoService.crear`, la creación de pedido, el descuento de stock y el vaciado del carrito están en la misma transacción. Si ocurre una excepción antes de completar la operación, la base puede revertir los cambios de esa transacción. En métodos de consulta se usa `@Transactional(readOnly = true)`, que comunica la intención de no modificar datos y ayuda a manejar el contexto de persistencia. Para exponerlo con sencillez: una transacción mantiene consistentes varios cambios que pertenecen al mismo evento de negocio.

Spring Data JPA convierte métodos de repositorio en consultas y permite consultas explícitas. `ProductoRepository.buscar` combina categoría, texto y paginación. También ofrece `buscarParaActualizar` con `PESSIMISTIC_WRITE`, un bloqueo de fila usado durante el checkout. El servicio bloquea los productos ordenados por identificador para reducir el riesgo de interbloqueos, valida el stock actualizado y solo después descuenta cantidades. Esto importa cuando dos compradores intentan adquirir las últimas unidades al mismo tiempo. No es una prueba formal de escalabilidad, pero sí una medida concreta de consistencia concurrente.

El manejo de errores está centralizado en `GlobalExceptionHandler`. Un recurso inexistente produce 404; una regla de negocio incumplida produce 409; un cuerpo mal formado o una validación fallida produce 400. Autenticación y permisos responden 401 y 403 respectivamente. Un error inesperado devuelve 500 con un texto genérico mientras el detalle técnico queda en el registro del servidor. `APIClient` lee esa estructura y puede mostrar un mensaje comprensible. Esta separación permite explicar que los errores también forman parte del contrato de la API.

Springdoc genera `/v3/api-docs` y Swagger UI en `/swagger-ui.html`. Es útil para explorar y probar rutas, pero la especificación no reemplaza el conocimiento de las reglas internas. Un endpoint `POST /api/pedidos` puede parecer sencillo en Swagger; la parte importante para defender es la validación de dirección propia, la transacción, el bloqueo de inventario y el cálculo del precio.

---

## 🌐 API REST y contratos

**REST en este proyecto** significa que se ofrecen recursos mediante rutas y métodos HTTP. `GET` consulta, `POST` crea o ejecuta una acción, `PUT` actualiza una representación, `PATCH` cambia parte de un recurso y `DELETE` elimina o desactiva según el recurso. El prefijo de la aplicación es `/api`. Las solicitudes y respuestas usan JSON. Los nombres exactos importan: el login recibe `email` y `contrasena`, no `correo` ni `password`. Los identificadores se incluyen en rutas o cuerpos según la operación.

### Endpoints públicos

| Método | Ruta | Uso |
|---|---|---|
| `POST` | `/api/auth/registro` | Crear cuenta de usuario y obtener token. |
| `POST` | `/api/auth/login` | Validar credenciales y obtener token. |
| `GET` | `/api/categorias` | Obtener categorías activas. |
| `GET` | `/api/categorias/{slug}` | Consultar una categoría. |
| `GET` | `/api/productos` | Listar catálogo con filtros y paginación. |
| `GET` | `/api/productos/destacados` | Obtener destacados. |
| `GET` | `/api/productos/novedades` | Obtener novedades. |
| `GET` | `/api/productos/{id}` | Obtener detalle. |
| `GET` | `/api/productos/{id}/resenas` | Leer reseñas. |

`GET /api/productos` admite `categoriaId`, `buscar`, `orden`, `pagina` y `tamano`. El orden puede ser `relevancia`, `nuevos`, `precio_asc`, `precio_desc` o `mejor_valorados`. La página comienza en cero. La respuesta envolvente `PaginaDto<T>` contiene `contenido`, `pagina`, `tamano`, `totalElementos`, `totalPaginas` y `ultima`. Este contrato permite que la app cargue un subconjunto en vez de descargar siempre el catálogo entero.

### Endpoints que requieren usuario autenticado

| Método | Ruta | Uso |
|---|---|---|
| `GET`, `PUT` | `/api/auth/perfil` | Consultar o editar el perfil. |
| `PUT` | `/api/auth/contrasena` | Cambiar contraseña. |
| `GET` | `/api/favoritos` | Ver productos favoritos. |
| `POST`, `DELETE` | `/api/favoritos/{productoId}` | Alternar o quitar favorito. |
| `GET`, `DELETE` | `/api/carrito` | Ver o vaciar carrito. |
| `POST` | `/api/carrito/items` | Agregar producto y cantidad. |
| `PUT`, `DELETE` | `/api/carrito/items/{itemId}` | Cambiar cantidad o retirar ítem. |
| `GET`, `POST` | `/api/direcciones` | Listar o crear direcciones. |
| `PUT`, `DELETE` | `/api/direcciones/{id}` | Modificar o borrar dirección propia. |
| `POST`, `GET` | `/api/pedidos` | Comprar o listar historial. |
| `GET` | `/api/pedidos/{id}` | Ver pedido propio. |
| `POST` | `/api/pedidos/{id}/cancelar` | Solicitar cancelación permitida. |
| `POST` | `/api/productos/{id}/resenas` | Publicar una reseña. |

### Endpoints administrativos

| Método | Ruta | Uso |
|---|---|---|
| `GET` | `/api/admin/resumen` | Métricas, serie de ventas, recientes y stock bajo. |
| `GET`, `POST` | `/api/admin/productos` | Listar catálogo administrativo o crear producto. |
| `GET`, `PUT`, `DELETE` | `/api/admin/productos/{id}` | Consultar, editar o desactivar producto. |
| `PATCH` | `/api/admin/productos/{id}/estado` | Activar o desactivar. |
| `GET` | `/api/admin/pedidos` | Listar pedidos de clientes. |
| `GET` | `/api/admin/pedidos/{id}` | Ver detalle de cualquier pedido. |
| `PATCH` | `/api/admin/pedidos/{id}/estado` | Actualizar estado. |

`/api/admin/**` exige `ROLE_ADMIN` en `SecurityConfig`. La administración de productos usa **desactivación lógica**: `DELETE` marca el producto como inactivo en lugar de borrar necesariamente su fila. Esto conserva referencias históricas de pedidos. Los indicadores del panel incluyen ventas totales, ventas de siete días y los siete anteriores, pedidos totales y pendientes, clientes, productos activos y stock bajo. La serie de siete días y las alertas se preparan en `PanelAdminService`.

### Ejemplo de conversación HTTP

```bash
curl -X POST http://localhost:8080/api/auth/login \
  -H 'Content-Type: application/json' \
  -d '{"email":"lucia@demo.com","contrasena":"Demo123!"}'
```

La respuesta de autenticación incluye `token`, `tipo`, `expiraEnSegundos` y `usuario` según `AuthResponse`. El siguiente ejemplo usa el token obtenido; reemplaza el marcador por su valor real:

```bash
curl http://localhost:8080/api/carrito \
  -H 'Authorization: Bearer <TOKEN>'
```

```json
{
  "direccionId": 1,
  "metodoPago": "TARJETA_SIMULADA",
  "notas": "Entregar por la tarde"
}
```

El último bloque es un cuerpo válido para `POST /api/pedidos` si la dirección `1` pertenece al usuario y el carrito no está vacío. Es una ilustración, no una promesa de que el identificador `1` corresponda a tu sesión. Las rutas privadas dependen del token; una llamada sin autenticación recibe 401, y un usuario autenticado sin rol suficiente recibe 403 al intentar entrar a administración. Una validación incorrecta, como un correo mal formado, recibe 400 con detalles. Un carrito vacío o stock insuficiente devuelve 409. Una ruta a un recurso inexistente o ajeno puede devolver 404, con lo que tampoco se revela fácilmente la existencia de datos de otra persona.

---

## 🗄️ Base de datos y modelo de datos

La persistencia usa MySQL y un modelo relacional. Las tablas están definidas explícitamente en `V1__crear_esquema.sql`; JPA mapea clases Java a esas tablas, pero **no** crea el esquema automáticamente porque `spring.jpa.hibernate.ddl-auto` es `none`. Flyway ejecuta migraciones versionadas al iniciar: V1 crea tablas y restricciones, V2 inserta datos iniciales y V3 amplía el catálogo. Esta elección permite reproducir el esquema en otras instalaciones y conservar el historial de cambios. El servidor registra qué migraciones ya aplicó en la tabla que administra Flyway.

### Mapa de entidades

| Tabla | Qué guarda | Relación o restricción clave |
|---|---|---|
| `usuarios` | Identidad, correo, hash de contraseña, rol y estado. | `email` único. |
| `categorias` | Grupos como Mujer, Hombre e Infantil. | `slug` único. |
| `productos` | Descripción, SKU, precios, stock, destacado y estado. | Pertenece a una categoría; `sku` único. |
| `imagenes_producto` | URL y orden de imágenes. | Muchas imágenes pueden pertenecer a un producto. |
| `direcciones` | Domicilios guardados por clientes. | Cada dirección pertenece a un usuario. |
| `carrito_items` | Producto y cantidad provisional de una compra. | Combinación usuario-producto única. |
| `pedidos` | Cabecera, importes, estados y copia de dirección de envío. | Pertenece a un usuario; número de pedido único. |
| `pedido_items` | Productos comprados con nombre, SKU, precio y cantidad históricos. | Muchos ítems pertenecen a un pedido. |
| `pagos` | Método, estado, monto y referencia del pago simulado. | Un pago por pedido. |
| `resenas` | Calificación y comentario de un usuario sobre un producto. | Combinación producto-usuario única; calificación entre 1 y 5. |
| `favoritos` | Productos marcados por usuarios. | Combinación usuario-producto única. |

```mermaid
erDiagram
    USUARIOS ||--o{ DIRECCIONES : guarda
    USUARIOS ||--o{ CARRITO_ITEMS : agrega
    USUARIOS ||--o{ PEDIDOS : realiza
    USUARIOS ||--o{ RESENAS : escribe
    USUARIOS ||--o{ FAVORITOS : marca
    CATEGORIAS ||--o{ PRODUCTOS : clasifica
    PRODUCTOS ||--o{ IMAGENES_PRODUCTO : muestra
    PRODUCTOS ||--o{ CARRITO_ITEMS : aparece_en
    PRODUCTOS ||--o{ PEDIDO_ITEMS : referencia
    PRODUCTOS ||--o{ RESENAS : recibe
    PRODUCTOS ||--o{ FAVORITOS : recibe
    PEDIDOS ||--|{ PEDIDO_ITEMS : contiene
    PEDIDOS ||--|| PAGOS : registra
```

Las **claves primarias** (`id`) identifican una fila. Las **claves foráneas** conectan tablas e impiden referencias inválidas; por ejemplo, `productos.categoria_id` señala `categorias.id`. Las restricciones `UNIQUE` previenen duplicados de correo, SKU, slug, favorito y reseña por persona. Los índices sobre categorías, estado activo, pedidos por usuario y reseñas ayudan a consultas frecuentes. La existencia de una clave foránea no reemplaza las verificaciones de autorización: el servidor todavía debe comprobar que una dirección y un pedido pertenecen a quien hace la solicitud.

Los precios y totales usan `DECIMAL(12,2)` en la base y `BigDecimal` en Java. Esto evita errores típicos de los números binarios de coma flotante al sumar dinero. En Swift se representan importes como `Decimal` y se muestran con `Locale(identifier: "es_PE")`, símbolo `S/` y formato de moneda. La UI redondea la presentación a cero decimales mediante su `NumberFormatter`; la base conserva dos decimales. En una defensa puedes separar claramente **valor almacenado** de **valor mostrado**.

Una decisión especialmente importante es la **fotografía histórica** del pedido. `pedidos` copia los datos de envío y `pedido_items` copia nombre, SKU y precio unitario. Si después cambia el precio de una prenda o el cliente edita su dirección guardada, el comprobante del pedido conserva los datos que se usaron al confirmar. El `producto_id` todavía permite relacionarlo con el producto cuando existe, pero los campos copiados sostienen la historia comercial. Esto explica por qué no se debe calcular el total de un pedido antiguo usando el precio actual del catálogo.

La tabla `carrito_items` es distinta de `pedido_items`: el carrito es una intención editable; el pedido es un registro confirmado. Agregar al carrito **no reserva stock**. El stock se revisa al agregar o cambiar cantidad para dar una respuesta útil, pero se vuelve a verificar bajo bloqueo durante el checkout. Si otra compra consume las unidades mientras tanto, el checkout informa que ya no hay cantidad suficiente. Las migraciones contienen también cuentas y productos demo; esas credenciales son solo para pruebas y deben cambiarse si se despliega el sistema fuera de un entorno de demostración.

---

## 🛒 Flujos de negocio

### 1. Registro, login y restauración

El registro acepta nombre, apellido, correo y contraseña. Las anotaciones de validación revisan que los campos obligatorios existan, que el correo tenga formato válido y que la contraseña tenga entre 8 y 72 caracteres. `AuthService` normaliza el correo a minúsculas, evita duplicados, cifra la contraseña con BCrypt, asigna `USUARIO` y guarda el registro. Luego crea un JWT. El login usa `AuthenticationManager`, que comprueba las credenciales mediante el servicio de usuarios y el codificador de contraseñas. Una respuesta de autenticación devuelve el token, su tipo, duración en segundos y un DTO del usuario.

La app guarda el token en Keychain y una copia ligera del usuario en `UserDefaults`. Al abrir, `EstiloTiendaApp` llama a `restaurarSesion`, que consulta `/api/auth/perfil` si hay token. Si el servidor responde 401, la app borra la sesión. Si el servidor no está disponible, conserva la copia local. Durante una exposición, puedes mostrar la sesión persistente cerrando y reabriendo la app, pero aclara que el acceso a recursos privados depende siempre de que la API valide el token.

### 2. Descubrimiento, búsqueda y reseñas

Inicio solicita categorías, destacados y novedades. El catálogo filtra por categoría, texto y orden. La búsqueda espera brevemente después de teclear para evitar una consulta por cada letra. El detalle muestra imágenes, disponibilidad y reseñas. Un usuario autenticado puede publicar una calificación de 1 a 5; el servicio impide una segunda reseña del mismo usuario para el mismo producto y recalcula promedio y cantidad de reseñas. El código actual no exige demostrar una compra previa para publicar una reseña; si el jurado pregunta por «compradores verificados», responde que sería una ampliación posible.

### 3. Favoritos, carrito y direcciones

Un favorito guarda la relación usuario-producto. `AppState` mantiene un conjunto de IDs para reflejar rápidamente los corazones de la interfaz, y la API conserva la lista real. Al agregar un producto al carrito, el servidor verifica que esté activo, que haya stock y que la cantidad final quede entre 1 y 20 unidades por producto. Si ya existe el mismo producto en el carrito, suma la cantidad. El servicio calcula subtotal, costo de envío, total y cuánto falta para alcanzar envío gratis. Los ítems pertenecen al usuario autenticado; las operaciones sobre un ID de ítem incluyen el ID del usuario al consultar.

Las direcciones también se guardan por usuario. El checkout permite seleccionar una existente o crear una nueva. Al confirmar, `PedidoService` busca la dirección con `findByIdAndUsuarioId`: pasar el ID de una dirección ajena no basta para usarla. La dirección elegida se copia al pedido para conservarla. Esto es una defensa concreta contra acceso horizontal indebido: un usuario no puede obtener un pedido o una dirección de otro solo por conocer el número de ID.

### 4. Checkout y cálculo del total

El checkout exige una dirección propia y un carrito con al menos un ítem. El servidor obtiene los IDs de productos, los ordena y bloquea las filas con `PESSIMISTIC_WRITE`. Revisa que cada producto siga activo y que haya suficiente inventario. Calcula cada línea con `precioEfectivo() × cantidad`; suma el subtotal, aplica envío gratuito desde S/ 199 o S/ 12 en el otro caso, y obtiene el total. Después crea `pedido_items` con precios históricos, descuenta stock, crea el pago y vacía el carrito. Todo ocurre dentro de `@Transactional`. La app no puede imponer un precio alterando el JSON porque el endpoint recibe dirección, método y notas; el precio se consulta del servidor.

```mermaid
sequenceDiagram
    actor Cliente
    participant App as App iOS
    participant API as PedidoService
    participant BD as MySQL
    Cliente->>App: Confirma compra
    App->>API: POST /api/pedidos + JWT
    API->>BD: Busca dirección propia y carrito
    API->>BD: Bloquea productos y consulta stock
    API->>API: Calcula subtotal, envío y total
    API->>BD: Guarda pedido/pago, descuenta stock, vacía carrito
    BD-->>API: Transacción confirmada
    API-->>App: Pedido con número y estado
    App-->>Cliente: Confirmación
```

### 5. Pago, estados, cancelación y panel

Si el método es `TARJETA_SIMULADA`, el pedido nace `CONFIRMADO` y el pago `APROBADO`, con una referencia generada. Si es `EFECTIVO`, ambos comienzan `PENDIENTE`; cuando un administrador marca el pedido `ENTREGADO`, el pago pasa a `APROBADO` y se registra un mensaje de pago recibido. Los estados de pedido posibles son `PENDIENTE`, `CONFIRMADO`, `ENVIADO`, `ENTREGADO` y `CANCELADO`; los estados de pago son `PENDIENTE`, `APROBADO`, `RECHAZADO` y `REEMBOLSADO`. El enum incluye `RECHAZADO`, aunque el flujo de pago simulado mostrado no genera rechazos de tarjeta.

El cliente puede cancelar un pedido pendiente o confirmado; no puede cancelar si ya está enviado, entregado o cancelado. La cancelación devuelve stock, marca `CANCELADO` y, si el pago estaba aprobado, marca `REEMBOLSADO`. El administrador también puede pasar un pedido a `CANCELADO`, con reposición de stock y el mismo cambio de pago aprobado. El código impide volver a cambiar un pedido ya cancelado. Para otros cambios administrativos, `actualizarEstado` no implementa una matriz completa de transiciones secuenciales: no conviene afirmar que obliga a seguir siempre `PENDIENTE → CONFIRMADO → ENVIADO → ENTREGADO`. Esta es una limitación real a mencionar si se pregunta por reglas operativas.

El panel consulta `/api/admin/resumen` y las rutas administrativas. Resume ventas y pedidos, muestra una serie de los últimos siete días y hasta seis productos de stock bajo; el umbral de stock bajo es cinco unidades. También permite crear y editar productos, marcar destacados, gestionar imágenes por URL, activar o desactivar productos y actualizar pedidos. Los indicadores de ventas se calculan sobre pedidos no cancelados; como el pago es simulado, son métricas de la simulación, no ingresos bancarios comprobados.

---

## 🔐 Seguridad y límites reales

**Autenticación.** Las contraseñas se guardan como hash BCrypt, no como texto legible. Al iniciar sesión se emite un JWT firmado con una clave HMAC configurada en `application.yml` o mediante `JWT_SECRET`. El token contiene asunto (`email`), ID de usuario (`uid`), rol, nombre, fecha de emisión y expiración. Por defecto expira en 10 080 minutos, es decir, siete días. La app manda el token en cada solicitud privada. `JwtAuthenticationFilter` valida firma y expiración y construye el principal de Spring Security a partir de los claims; si el token es inválido, limpia el contexto y la ruta protegida acaba respondiendo como no autenticada.

**Autorización.** `SecurityConfig` permite consultar categorías y productos con `GET` y permite registro y login sin token. Las rutas `/api/admin/**` exigen `hasRole("ADMIN")`. El resto requiere autenticación. Los servicios usan el ID del principal para restringir carrito, direcciones y pedidos al dueño. El rol en el JWT lo firma el servidor; un cliente no puede editarlo sin romper la firma. Hay un límite: este filtro no vuelve a consultar la base en cada solicitud para comprobar cambios de rol o desactivación posteriores a la emisión. Por ello, una revocación inmediata de tokens no está implementada. Un despliegue de mayor exigencia podría reducir vigencia, consultar estado actual del usuario o agregar un mecanismo de revocación.

**Validación.** Los DTOs de entrada usan Bean Validation para tamaños, obligatoriedad, límites numéricos y correos. Además, los servicios verifican reglas dependientes del estado: disponibilidad, stock, unicidad de correo, propiedad de recursos y si una cancelación es legal. La base añade claves únicas, claves foráneas y un `CHECK` para calificación de reseñas. Estas capas se complementan: la validación del formulario ayuda a la persona, pero la API y la base mantienen la integridad aunque un cliente envíe una solicitud fabricada.

**Transporte y entorno.** En desarrollo, la API usa HTTP local y `ios/project.yml` permite tráfico local para `localhost`. En producción haría falta HTTPS, retirar excepciones innecesarias, establecer una clave JWT propia y secreta, cambiar cuentas demo y restringir los orígenes CORS. CORS limita peticiones de navegadores desde orígenes configurados; no es un sustituto de JWT ni una barrera para clientes móviles. La configuración deshabilita CSRF porque usa solicitudes sin sesión HTTP tradicional con token Bearer. Los tokens siguen siendo credenciales sensibles y Keychain es el lugar elegido para guardarlos en iOS.

**Qué no afirmar.** No hay pasarela bancaria, cobro, webhook ni reembolso monetario real. Tampoco hay una consola de auditoría, segundo factor, cierre de sesión remoto o pruebas automatizadas de la interfaz iOS en el repositorio. Las imágenes de catálogo de demostración son URLs externas y dependen de conectividad. Exponer estos límites con claridad hace más sólida la defensa: son decisiones de alcance observables, y se pueden proponer como trabajo futuro.

---

## 🧪 Pruebas y evidencia técnica

Hay una clase de integración `FlujoCompraIntegrationTest` con dos pruebas. Ejecuta Spring Boot y MockMvc usando el perfil `test`; este perfil configura H2 en memoria en modo compatible con MySQL y aplica las migraciones Flyway. La primera prueba comprueba tres categorías, 21 productos, destacados y el 401 al consultar carrito sin token. La segunda recorre registro, lectura de producto, login de administrador, rechazo 403 para usuario común en administración, carrito, dirección, pedido de tarjeta simulada, carrito vacío tras comprar, historial, cancelación con estado `REEMBOLSADO` y consulta administrativa.

Para ejecutarlas desde la raíz del proyecto:

```bash
mvn -f backend/pom.xml test
```

En una instalación macOS donde Maven elige otro JDK, configura `JAVA_HOME` para Java 21 antes de ejecutar. Si la prueba pasa, demuestra los comportamientos codificados en ese entorno H2. No demuestra por sí sola rendimiento bajo miles de usuarios, integración bancaria ni que toda pantalla iOS funcione. Para una defensa, usa la prueba como evidencia de la API y una demostración manual de la app como evidencia de la experiencia de usuario.

---

## 🎬 Guion de demostración

1. **Preparación.** Comprueba que MySQL y la API estén activos. Abre `http://localhost:8080/swagger-ui.html` y el simulador iOS. Consulta `/api/categorias` para demostrar que el servidor responde. Revisa que `API_BASE_URL` apunte al servidor correcto.
2. **Exploración pública.** En la app, muestra Inicio, categorías, catálogo, búsqueda y detalle de un producto. Explica que estas lecturas no requieren cuenta y que el contenido viene de la API.
3. **Autenticación.** Entra con `lucia@demo.com` / `Demo123!`. Muestra que la app conserva sesión y que el servidor devuelve un JWT. No proyectes el token completo si la demostración usa credenciales reales.
4. **Carrito y dirección.** Agrega un producto, cambia su cantidad y muestra el subtotal y el umbral de envío gratis. Selecciona o crea una dirección. Señala que todavía no se ha descontado stock por añadir al carrito.
5. **Pedido.** Confirma con tarjeta simulada. Muestra número de pedido, estado confirmado y pago aprobado. Explica el recálculo de importes, el bloqueo de stock, la transacción y el vaciado del carrito.
6. **Administración.** Cierra sesión e ingresa con `admin@estilotienda.com` / `Admin123!`. Abre «Panel», revisa métricas, productos y pedidos. Señala que el rol se verifica también en la API.
7. **Cierre.** Muestra la prueba de integración o una respuesta 403 al usar el token de usuario en `/api/admin/pedidos`. Termina explicando pagos simulados y mejoras futuras.

> [!tip] Si falla la red durante la demo
> Verifica primero `GET /api/categorias` con `curl`; después la URL de `AppConfig` y el estado de MySQL. Si la app conserva un token viejo, cierra sesión y entra de nuevo. Tener esta secuencia memorizada evita confundir un fallo de conectividad con una regla de negocio.

---

## 🎓 Preguntas de sustentación y respuestas guía

> [!note] Cómo usar estas respuestas
> Practica el razonamiento y adapta las frases a tu manera. Si te piden «muéstralo», abre el archivo indicado por el concepto o usa Swagger; la defensa gana fuerza cuando puedes conectar una afirmación con una ruta o una prueba.

**1. ¿Cuál es el problema que resuelve el sistema?** Centraliza la consulta del catálogo y el registro de pedidos de una tienda de ropa en una app móvil. También permite a un administrador consultar ventas simuladas, gestionar productos y hacer seguimiento de pedidos. La información se mantiene en una base persistente y se expone mediante una API.

**2. ¿Por qué separar app, API y base de datos?** Cada pieza tiene una responsabilidad: la app muestra y recoge decisiones; la API aplica reglas y permisos; la base conserva datos. Así se evita poner credenciales de MySQL y lógica crítica de precios en el iPhone. También permite que otro cliente use la API respetando el mismo contrato.

**3. ¿Qué significa que la API sea REST?** Trabaja con recursos identificados por rutas, métodos HTTP y representaciones JSON. Por ejemplo, `GET /api/productos` consulta productos y `POST /api/pedidos` crea un pedido. Los códigos HTTP distinguen éxito, validación, autenticación, permisos y conflictos.

**4. ¿Qué es SwiftUI?** Es el framework declarativo de interfaz de Apple usado aquí. Una vista describe qué se muestra según su estado. Cuando cambia una propiedad observada, SwiftUI actualiza la parte necesaria de la pantalla.

**5. ¿Para qué sirven `@State`, `@Observable` y `@Environment`?** `@State` guarda datos locales de una vista; `@Observable` permite que `AppState` publique cambios a la UI; `@Environment(AppState.self)` entrega ese objeto compartido a las vistas. Así el contador del carrito o el usuario activo se reflejan en distintas pantallas.

**6. ¿Qué significa `async/await`?** Permite esperar una operación lenta, como una llamada HTTP, sin escribir una cadena de callbacks. `await` señala la suspensión y `try` que puede fallar. La vista puede mostrar carga y luego éxito o error.

**7. ¿Por qué usar `Codable`?** Da una conversión tipada entre modelos Swift y JSON. Reduce el manejo manual de diccionarios y hace que los errores de formato sean explícitos. `APIClient` usa `JSONEncoder` al enviar y `JSONDecoder` al recibir.

**8. ¿Dónde se guarda el token y por qué?** En Keychain, mediante `Llavero.swift`, porque es una API del sistema diseñada para secretos. Los datos visibles del usuario se cachean en `UserDefaults`, pero el token se guarda por separado. El servidor valida el JWT en cada ruta protegida.

**9. ¿Qué diferencia hay entre autenticación y autorización?** La autenticación determina quién realiza la solicitud; login y JWT cumplen ese papel. La autorización determina qué puede hacer; `/api/admin/**` requiere `ADMIN` y los servicios restringen pedidos y direcciones al dueño.

**10. ¿Cómo se protegen las contraseñas?** Se almacenan como hash BCrypt. En login se compara la contraseña enviada con el hash, no se recupera una contraseña original de la base. Los DTOs de respuesta no exponen el campo `contrasena_hash`.

**11. ¿Se puede comprar sin iniciar sesión?** Se puede explorar el catálogo, pero comprar requiere token. `POST /api/pedidos` no está entre las rutas públicas de `SecurityConfig`; una solicitud sin sesión válida recibe 401.

**12. ¿Qué evita que un cliente envíe un precio falso?** `CrearPedidoRequest` no acepta precios. `PedidoService` consulta el producto, obtiene su precio efectivo, multiplica por la cantidad y calcula envío y total en el servidor. El importe de la interfaz es informativo hasta confirmar.

**13. ¿Cuándo se descuenta el stock?** Durante la creación del pedido, dentro de una transacción. Agregar al carrito verifica disponibilidad en ese momento, pero no reserva unidades. Al comprar se vuelve a comprobar y se bloquean filas para evitar ventas simultáneas por encima del stock.

**14. ¿Qué es una transacción y dónde se usa?** Es una unidad de cambios que se confirma completa o se revierte ante un fallo. `PedidoService.crear` une creación de pedido, creación de pago, descuento de inventario y vaciado del carrito en una transacción.

**15. ¿Para qué se usa un bloqueo pesimista?** Para que dos compras concurrentes no lean a la vez el mismo stock como disponible y ambas lo descuenten. `ProductoRepository.buscarParaActualizar` aplica `PESSIMISTIC_WRITE`; los productos se bloquean en orden de ID para reducir interbloqueos.

**16. ¿Por qué guardar el precio en `pedido_items` si ya existe en `productos`?** Porque el precio del catálogo puede cambiar. El pedido necesita conservar el precio efectivamente aceptado al comprar para que un historial posterior sea consistente. La dirección se copia por una razón similar.

**17. ¿Qué relación hay entre carrito y pedido?** El carrito es editable y pertenece a un usuario; un pedido es el resultado persistente de confirmar esa intención. El servidor convierte líneas de carrito en líneas de pedido, descuenta stock y vacía el carrito al finalizar.

**18. ¿Cómo funcionan los pagos?** Son simulados. La tarjeta marca pago aprobado y pedido confirmado sin banco; el efectivo queda pendiente hasta que el administrador marca la entrega. Una cancelación de un pago aprobado cambia el estado a reembolsado, sin transferencia real de fondos.

**19. ¿Qué pasa si se cancela una compra?** Si la cancelación está permitida, el servicio repone stock y marca el pedido cancelado. Si había pago aprobado, marca el pago como reembolsado. Un cliente no puede cancelar después de envío o entrega.

**20. ¿Cómo se impide ver pedidos ajenos?** Las consultas de detalle del usuario usan `pedidoId` junto con `usuarioId`. La dirección de checkout también se consulta con ambos criterios. La API no confía en que el cliente haya escondido un ID ajeno.

**21. ¿Qué es una migración Flyway?** Un archivo SQL versionado que cambia el esquema o los datos de forma controlada. V1 crea el esquema, V2 carga datos iniciales y V3 amplía el catálogo. `ddl-auto: none` evita que Hibernate modifique tablas de forma automática.

**22. ¿Por qué usar DTOs?** Definen exactamente qué entra y sale de la API. Permiten validar campos, ocultar datos sensibles y dar respuestas distintas para resumen y detalle sin acoplar al cliente a toda la entidad JPA.

**23. ¿Cuál es la diferencia entre 401, 403 y 409?** 401 significa que falta autenticación válida; 403 que el usuario sí está autenticado pero carece de permisos; 409 señala un conflicto de negocio o integridad, como carrito vacío o stock insuficiente.

**24. ¿Qué pruebas automatizadas existen?** Dos pruebas de integración con Spring Boot, MockMvc, Flyway y H2. Cubren catálogo público, seguridad básica y un recorrido de compra y cancelación. No sustituyen pruebas de carga ni pruebas de UI de iOS.

**25. ¿Qué limitación técnica reconoces?** El pago y reembolso no son reales; los JWT no tienen revocación inmediata; el flujo administrativo de estados no impone una secuencia completa; las imágenes demo dependen de URLs externas. Estas son mejoras identificadas, no funcionalidades que deba presentarse como terminadas.

**26. ¿Cómo llevarías el proyecto a producción?** Configuraría HTTPS y secretos fuera del repositorio, retiraría cuentas demo, restringiría CORS, integraría una pasarela con confirmación por webhook, agregaría manejo de idempotencia para compras y pagos, endurecería transiciones de estado y ampliaría pruebas y observabilidad. Antes habría que validar requisitos comerciales y de seguridad reales.

---

## 📚 Glosario esencial

| Concepto | Explicación breve aplicada al proyecto |
|---|---|
| API | Puerta HTTP que ofrece operaciones sobre productos, usuarios y pedidos. |
| Endpoint | Combinación de método y ruta, como `GET /api/productos`. |
| JSON | Formato de texto con claves y valores intercambiado entre app y servidor. |
| HTTP 2xx / 4xx / 5xx | Éxito / problema del cliente o regla / error del servidor. |
| JWT | Token firmado que declara identidad, rol y expiración. |
| Bearer | Esquema del encabezado `Authorization` usado para enviar el JWT. |
| Hash | Resultado unidireccional usado para verificar contraseñas sin guardarlas en claro. |
| CORS | Política del navegador sobre qué orígenes web pueden llamar a la API. |
| DTO | Objeto que define datos de una solicitud o una respuesta. |
| Entidad JPA | Clase Java vinculada a una tabla persistente. |
| Repositorio | Interfaz que realiza consultas y escrituras sobre entidades. |
| Transacción | Grupo de cambios que se confirma o revierte como unidad. |
| Migración | Cambio versionado del esquema o de datos mediante Flyway. |
| Clave foránea | Referencia de una tabla a la clave primaria de otra. |
| Índice | Estructura que acelera ciertas consultas, con costo de almacenamiento y escritura. |
| Paginación | Entrega resultados por bloques con página y tamaño. |
| Concurrencia | Ejecución simultánea de operaciones, relevante al competir por stock. |
| `Optional` | Tipo Swift que puede contener un valor o `nil`. |
| `@State` | Almacenamiento local reactivo de una vista SwiftUI. |
| `@Observable` | Hace observable el estado compartido de la app. |
| `async/await` | Sintaxis Swift para esperar operaciones asíncronas. |
| Keychain | Almacenamiento del sistema iOS usado para el JWT. |
| Debounce | Espera breve para agrupar cambios de búsqueda antes de llamar a la API. |
| Pago simulado | Cambio de estados de prueba sin procesar dinero real. |

---

## ✅ Repaso final para antes de entrar

> [!check] Debes poder explicar sin leer
> - El recorrido **SwiftUI → APIClient → Spring Security → Controller → Service → Repository → MySQL**.
> - Por qué el precio y el stock se vuelven a consultar en `PedidoService`.
> - Por qué `pedido_items` copia nombre, SKU y precio, y `pedidos` copia la dirección.
> - Diferencia entre una ruta pública, una ruta autenticada y una ruta de administrador.
> - Qué demuestra la prueba de integración y qué permanece simulado.

**Archivos para abrir durante la sustentación:** `ios/EstiloTienda/App/AppState.swift`, `ios/EstiloTienda/Core/APIClient.swift`, `ios/EstiloTienda/Features/Carrito/CheckoutView.swift`, `backend/src/main/java/com/estilotienda/api/config/SecurityConfig.java`, `backend/src/main/java/com/estilotienda/api/servicio/PedidoService.java`, `backend/src/main/java/com/estilotienda/api/repositorio/ProductoRepository.java`, `backend/src/main/resources/db/migration/V1__crear_esquema.sql` y `backend/src/test/java/com/estilotienda/api/FlujoCompraIntegrationTest.java`.

> [!success] Cierre sugerido
> «La demostración prueba que una compra recorre la interfaz, una API autenticada y una base persistente. Las reglas críticas, como propiedad de datos, precio y stock, se aplican en el servidor. El alcance actual permite estudiar y validar el comercio electrónico de extremo a extremo, con pagos claramente simulados. El siguiente paso sería integrar un proveedor de pagos y reforzar los controles necesarios para un entorno productivo».
