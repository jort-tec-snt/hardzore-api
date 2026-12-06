# HardZone API

**E-commerce de hardware y accesorios en Flutter con un CRUD que pasa por un backend REST propio.**
La app Flutter consume el backend con `dio` (carpeta `backend/`, Node sin dependencias) y SQLite queda como caché local.

Tecsup · Aplicaciones Móviles Multiplataformas · Laboratorio 15-16

![CRUD con la API: pantallas de la app y consultas que recibe el backend](docs/gif/api_crud.gif)

*El GIF junta capturas reales del emulador con las consultas que registró el backend en cada paso.*

## Contenido

1. [Qué hace la app](#qué-hace-la-app)
2. [Arquitectura](#arquitectura)
3. [Endpoints consultados](#endpoints-consultados)
4. [Dónde se conecta la API](#dónde-se-conecta-la-api)
5. [Cómo ejecutarlo](#cómo-ejecutarlo)
6. [Librerías](#librerías)
7. [Pruebas](#pruebas)

## Qué hace la app

| Función | Descripción |
|---|---|
| Catálogo | Descarga laptops, smartphones, tablets y accesorios desde el backend |
| CRUD con API | Registrar, editar y eliminar productos enviando POST, PUT y DELETE (con deshacer) |
| Búsqueda y filtros | Por nombre, marca y categoría, leyendo de SQLite |
| Carrito | Se conserva al cerrar la app y respeta el stock |
| Compra | Descuenta el stock en una transacción (no hay pagos reales) |

## Arquitectura

![Arquitectura de HardZone API](docs/diagramas/arquitectura.png)

```
Pantalla -> ViewModel -> Repositorio -> ProductApiService (dio) -> backend/server.js -> db.json
                              \-> SQLite (caché local)
```

Regla: primero se llama al backend y, si responde bien, se guarda en SQLite. Si el backend falla, SQLite no cambia y la pantalla muestra el error.

```
lib/
├── core/          constantes (baseUrl) y tema
├── domain/        entidades, contratos y ApiException
├── data/          SQLite, servicio de API y repositorios concretos
├── presentation/  pantallas, widgets y ViewModels
└── main.dart      armado de dependencias
backend/           servidor REST en Node (server.js, seed.json, pruebas)
```

## Endpoints consultados

| Operación en la app | Petición | Respuesta |
|---|---|---|
| Descargar el catálogo | `GET /products/category/{categoría}` | `200` con `{ products, total }` |
| Registrar un producto | `POST /products/add` | `201` con el producto y su `id` |
| Guardar cambios | `PUT /products/{id}` | `200` con el producto actualizado |
| Eliminar | `DELETE /products/{id}` | `200` con el producto eliminado |
| Deshacer la eliminación | `POST /products/add` | `201` (se vuelve a crear) |

Ejemplos reales (`curl`):

```bash
curl localhost:3000/products/category/tablets
# {"products":[{"id":159,"title":"iPad Mini 2021 Starlight","brand":"Apple","price":499.99,"stock":47, ...}],"total":3}

curl -X POST localhost:3000/products/add -H 'Content-Type: application/json' \
  -d '{"title":"Teclado_Mecanico_API","brand":"Redragon","category":"components","price":59.9,"stock":12}'
# 201 {"id":162,"title":"Teclado_Mecanico_API","brand":"Redragon","category":"components","price":59.9,"stock":12}

curl -X PUT localhost:3000/products/162 -H 'Content-Type: application/json' -d '{"price":49.9}'
# 200 {"id":162, ..., "price":49.9, "stock":12}

curl -X DELETE localhost:3000/products/162
# 200 {"id":162, ...}

curl localhost:3000/products/162
# 404 {"message":"Product with id '162' not found"}
```

## Dónde se conecta la API

| Qué | Archivo |
|---|---|
| Rutas REST, validación y guardado en `db.json` | `backend/server.js` |
| Dirección del backend (`baseUrl`) | `lib/core/constants.dart` |
| Cliente HTTP (`dio`) con GET, POST, PUT y DELETE | `lib/data/remote/product_api_service.dart` |
| Orden: API primero, SQLite después | `lib/data/repositories/product_repository_impl.dart` |
| Se arma y se entrega al repositorio | `lib/main.dart` |

## Cómo ejecutarlo

### Requisitos

- Flutter 3.35 o superior (Dart 3.9)
- Node 20 o superior (para el backend)
- Android SDK y un emulador o un móvil Android

### Backend

```bash
cd backend
node seed.js        # solo una vez: baja el catálogo inicial (seed.json ya viene incluido)
node server.js      # http://0.0.0.0:3000  (crea db.json la primera vez)
```

El backend no tiene autenticación: es para desarrollo y demostración.

### App

```bash
git clone https://github.com/jort-tec-snt/hardzore-api.git
cd hardzore-api
flutter pub get
flutter run         # emulador de Android: usa http://10.0.2.2:3000 por defecto
```

En un celular real: `flutter run --dart-define=API_URL=http://<IP-del-PC>:3000`.

Para usar DummyJSON en lugar del backend propio: `--dart-define=API_URL=https://dummyjson.com` y `serverPersistsWrites = false` en `lib/core/constants.dart` (DummyJSON simula las escrituras).

## Librerías

| Librería | Uso |
|---|---|
| `dio` | Cliente HTTP |
| `sqflite`, `path` | Base de datos local (caché) |
| `provider` | Estado (ViewModels) |
| `cached_network_image` | Caché de imágenes |
| `shimmer`, `flutter_animate`, `lottie` | Efectos y animaciones |
| `intl` | Formato de precios |
| `connectivity_plus` | Aviso sin conexión |
| `sqflite_common_ffi`, `sqlite3` | Pruebas (desarrollo) |

## Pruebas

```bash
flutter analyze
flutter test        # CRUD local, llamadas a la API con servicio simulado y reglas del carrito
cd backend && node --test   # crear, editar, eliminar y validar en el backend
```

## Autor

Jeronimo Ortiz · Tecsup
