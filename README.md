# OrionTek Clientes

App de iOS para administrar clientes y sus direcciones.
Usa una API propia hecha con Spring Boot y PostgreSQL.

| Lista | Detalle | Cliente | Dirección |
|---|---|---|---|
| <img src="docs/capturas/lista.png" width="200" alt="Lista de clientes"> | <img src="docs/capturas/detalle.png" width="200" alt="Detalle de un cliente"> | <img src="docs/capturas/formulario-cliente.png" width="200" alt="Formulario de cliente"> | <img src="docs/capturas/formulario-direccion.png" width="200" alt="Formulario de dirección"> |

[Ver el video de la demo](https://drive.google.com/file/d/1182Rv4S9sCiqJrQoJ6Zh4_AeJ_Mm7Y_Y/view?usp=sharing)

## Correr la app

Probado con Xcode 26. Requiere Xcode 16 o superior.

1. Clona el repositorio: `git clone https://github.com/DavidSuriel/oriontek-clientes.git`
2. Abre `ios/OrionTekClientes.xcodeproj`.
3. Elige un simulador de iPhone.
4. Presiona **Cmd+R**.

Antes de correr la app, abre la [API publicada](https://oriontek-clientes.onrender.com/api/clientes) y refréscala hasta que salgan los clientes. El servidor puede tardar 1 minuto o más en encender.

## API

<https://oriontek-clientes.onrender.com/api/clientes>

| Método | Ruta | Qué hace |
|---|---|---|
| GET | `/api/clientes?buscar=texto` | Lista o busca clientes |
| POST | `/api/clientes` | Crea un cliente |
| GET, PUT, DELETE | `/api/clientes/{id}` | Consulta, edita o borra un cliente |
| GET, POST | `/api/clientes/{clienteId}/direcciones` | Lista o agrega direcciones |
| PUT, DELETE | `/api/clientes/{clienteId}/direcciones/{id}` | Edita o borra una dirección |

## API local

Requiere Docker.

```bash
docker compose up --build
```

Para usarla desde el simulador, cambia esta línea en `ios/OrionTekClientes/Servicios/ClienteService.swift`:

```swift
private let urlClientes = URL(string: "http://localhost:8080/api/clientes")!
```

## Pruebas

App: **Cmd+U** en Xcode.

Backend, con Java 21 y Docker:

```bash
docker run -d --rm --name clientes-pruebas -p 5432:5432 \
  -e POSTGRES_DB=oriontek -e POSTGRES_USER=oriontek -e POSTGRES_PASSWORD=dev123 postgres:17
cd backend
sh mvnw test
docker stop clientes-pruebas
```

## Decisiones

- **MVVM:** un ViewModel por pantalla, que se prueba sin abrir la interfaz.
- **UIKit dentro de SwiftUI:** el formulario de dirección se integra con `UIViewControllerRepresentable`.
- **Protocolo del servicio:** permite cambiar la API por datos en memoria en las pruebas.
- **Flyway:** crea las tablas y los datos de ejemplo.
- **Una sola dirección principal:** el servidor la controla y la app recarga después de cada cambio.

## Con más tiempo

- Inicio de sesión.
- Paginación de la lista.
- Uso sin conexión.

Prueba técnica. El símbolo pertenece a OrionTek.
