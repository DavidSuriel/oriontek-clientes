# OrionTek Clientes

App de iOS para administrar clientes y sus direcciones, con una API propia en Spring Boot. Cada cliente puede tener varias direcciones y una de ellas es la principal.

Desde la app se puede:

- Ver la lista de clientes y buscar por nombre o correo.
- Crear, editar y borrar clientes.
- Agregar, editar y borrar las direcciones de cada cliente.

| Lista | Detalle | Formulario de cliente | Formulario de dirección |
|---|---|---|---|
| <img src="docs/capturas/lista.png" width="200" alt="Lista de clientes"> | <img src="docs/capturas/detalle.png" width="200" alt="Detalle de un cliente con sus direcciones"> | <img src="docs/capturas/formulario-cliente.png" width="200" alt="Formulario para crear un cliente"> | <img src="docs/capturas/formulario-direccion.png" width="200" alt="Formulario para agregar una dirección"> |

## Video de la demo

[Ver el video](PENDIENTE_VIDEO)

## Correr la app

Necesitas una Mac con **Xcode 16 o superior** y un simulador con iOS 17 o superior. El proyecto se compila y se prueba con Xcode 26.6; 16 es el mínimo que exige el formato del proyecto, pero no lo he probado con esa versión.

La app no está en la App Store. Usa la API publicada, así que no hay que instalar nada más.

1. Clona el repositorio:

   ```bash
   git clone https://github.com/DavidSuriel/oriontek-clientes.git
   ```

2. Abre `ios/OrionTekClientes.xcodeproj`.
3. Elige un simulador de iPhone en la barra superior.
4. Presiona **Cmd+R**.

> **La primera carga puede tardar 1 minuto o más.** El servidor gratuito se apaga cuando no se usa. La app espera hasta 150 segundos; si aun así falla, toca **Reintentar**.

## API publicada

<https://oriontek-clientes.onrender.com/api/clientes>

Las rutas parten de `/api/clientes`:

| Método | Ruta | Qué hace |
|---|---|---|
| GET | `/api/clientes` | Lista los clientes. Con `?buscar=texto` filtra por nombre o correo |
| GET | `/api/clientes/{id}` | Devuelve un cliente con sus direcciones |
| POST | `/api/clientes` | Crea un cliente |
| PUT | `/api/clientes/{id}` | Actualiza un cliente |
| DELETE | `/api/clientes/{id}` | Borra un cliente y sus direcciones |
| GET | `/api/clientes/{clienteId}/direcciones` | Lista las direcciones de un cliente |
| POST | `/api/clientes/{clienteId}/direcciones` | Agrega una dirección |
| PUT | `/api/clientes/{clienteId}/direcciones/{id}` | Actualiza una dirección |
| DELETE | `/api/clientes/{clienteId}/direcciones/{id}` | Borra una dirección |

Ejemplo para crear un cliente:

```bash
curl -X POST https://oriontek-clientes.onrender.com/api/clientes \
  -H "Content-Type: application/json" \
  -d '{"nombre":"Carla Méndez","correo":"carla@ejemplo.com","telefono":"809-555-0199","activo":true}'
```

Los errores incluyen un mensaje en `detail`: 400 si hay datos inválidos, 404 si no existe el registro y 409 si el correo ya está en uso.

La API es pública y no pide usuario, así que no guardes datos reales. Los clientes de ejemplo son ficticios.

## API local

Necesitas Docker. Desde la raíz del repositorio:

```bash
docker compose up --build
```

Esto levanta PostgreSQL y la API en <http://localhost:8080/api/clientes>, con datos de ejemplo. Si el puerto 8080 está ocupado, define `API_PORT` con otro.

Para que la app la use, cambia esta línea en `ios/OrionTekClientes/Servicios/ClienteService.swift`:

```swift
private let urlClientes = URL(string: "http://localhost:8080/api/clientes")!
```

Esto sirve para el simulador en la misma Mac. En un iPhone físico, `localhost` es el propio teléfono.

## Pruebas

### App

Abre el proyecto en Xcode y presiona **Cmd+U**. Usan datos de prueba en memoria, sin conectarse a la API.

- **19 unitarias:** lectura de las respuestas de la API, lista y validación de los dos formularios.
- **2 de interfaz:** abrir un detalle, y crear un cliente y agregarle una dirección.

También corren en GitHub Actions con cada push que cambie `ios/`. De ahí salen las capturas de este README.

### Backend

Necesitas Java 21 y Docker. Las 12 pruebas usan un PostgreSQL real en el puerto 5432, separado del de `docker compose`:

```bash
docker run -d --rm --name clientes-pruebas -p 5432:5432 \
  -e POSTGRES_DB=oriontek -e POSTGRES_USER=oriontek -e POSTGRES_PASSWORD=dev123 postgres:17

cd backend
sh mvnw test

docker stop clientes-pruebas
```

En Windows usa `mvnw.cmd test`. Si el puerto 5432 está ocupado, publica otro y define `DB_URL`, por ejemplo `jdbc:postgresql://localhost:5433/oriontek`.

## Arquitectura

```
ios/       App: Vistas → ViewModels → ClienteService → API
backend/   API: controller → service → repository → PostgreSQL
```

### App

- **SwiftUI con MVVM.** Hay un ViewModel por pantalla. Las vistas muestran datos y el ViewModel carga, valida y guarda, por lo que se puede probar sin abrir la interfaz.
- **UIKit dentro de SwiftUI.** El formulario de dirección es un `UIViewController` con Auto Layout por código, para mostrar cómo conviven los dos frameworks. `UIViewControllerRepresentable` lo integra y dos closures avisan cuando se guarda o se cancela. `keyboardLayoutGuide` evita que el teclado tape los campos. El resto es SwiftUI porque requiere menos código.
- **Un protocolo para el servicio.** `ClienteServiceProtocol` tiene dos versiones: la real y una en memoria para pruebas y vistas previas.
- **`URLSession`, `Codable` y async/await.** Bastan para esta API, así que no hay librerías externas.
- **Validación en la app y en la API.** La app avisa al instante, pero la API decide. Si rechaza algo, se muestra su mensaje sin perder lo escrito.
- **Volver a pedir los datos después de cada cambio.** El servidor puede cambiar cuál es la dirección principal; recargar evita repetir esa lógica en la app.
- **XcodeGen.** Desarrollé en Windows, y `project.yml` permite generar el proyecto en GitHub Actions. El `.xcodeproj` está incluido para que no tengas que instalar nada. Si agregas archivos, ejecuta `xcodegen generate` dentro de `ios/`.

### Backend

- **Java 21, Spring Boot y PostgreSQL**, separados por capas. Los DTO evitan exponer las entidades.
- **Flyway** crea las tablas y los datos de ejemplo. Hibernate solo comprueba que coincidan con las entidades.
- **Una sola dirección principal.** La primera siempre lo es. Al marcar otra, la anterior deja de serlo; al borrar la principal, se elige otra. Por eso la app bloquea el interruptor cuando no se puede apagar.
- **Pruebas con PostgreSQL real**, para usar la misma base y las mismas migraciones que la aplicación.

## Qué mejoraría con más tiempo

- Agregar inicio de sesión: hoy cualquiera puede modificar los datos.
- Paginar la lista, que ahora se carga completa.
- Elegir la API local o la publicada sin editar código.
- Garantizar también en la base de datos que haya una sola dirección principal. Hoy lo controla solo el servicio.
- Evitar duplicados si se corta la conexión al guardar una dirección y se intenta de nuevo.
- Probar el borrado de direcciones desde la app y correr las pruebas del backend en GitHub Actions.
- Guardar los datos en el teléfono para consultarlos sin conexión.

## Notas

- Es una prueba técnica, no una aplicación oficial de OrionTek.
- El símbolo que aparece al cargar pertenece a OrionTek y se tomó de su sitio web. El ícono de la app es propio.
