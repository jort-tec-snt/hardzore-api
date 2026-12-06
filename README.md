# HardZone API

Versión de HardZone donde el **CRUD pasa por un backend REST propio** (`backend/`, Node sin dependencias) y la app lo consume con `dio`. SQLite queda como caché local.

```
Pantalla -> ViewModel -> Repositorio -> ProductApiService (dio) -> backend/server.js -> db.json
                              \-> SQLite (caché local)
```

| Operación | Petición | Luego |
|---|---|---|
| Listar | `GET /products/category/{c}` | se guardan en SQLite; la UI lee de SQLite |
| Crear | `POST /products/add` | se inserta en SQLite con el id del servidor |
| Editar | `PUT /products/{id}` | se actualiza SQLite |
| Eliminar | `DELETE /products/{id}` | borrado lógico en SQLite (con deshacer) |

Si el backend falla, SQLite no se modifica y se muestra el error.

## Cómo ejecutarlo

```bash
cd backend
node seed.js        # solo una vez: baja el catálogo inicial (seed.json ya viene incluido)
node server.js      # http://0.0.0.0:3000  (crea db.json la primera vez)
node --test         # pruebas del backend
```

App (emulador de Android, usa `http://10.0.2.2:3000` por defecto):

```bash
flutter run
```

En un celular real: `flutter run --dart-define=API_URL=http://<IP-del-PC>:3000`.

Para usar DummyJSON en lugar del backend propio: `--dart-define=API_URL=https://dummyjson.com` y `serverPersistsWrites = false` en `lib/core/constants.dart` (DummyJSON simula las escrituras).


<div align="center">

# HardZone

**E-commerce de hardware y accesorios en Flutter**<br>
CRUD en SQLite · Consumo de API REST · Funciona sin Internet

Tecsup · Aplicaciones Móviles Multiplataforma · Laboratorio 13-14

<img src="docs/gif/01-inicio.gif" width="280" alt="Inicio de la aplicación">

</div>

## Contenido

1. [Qué hace la app](#qué-hace-la-app)
2. [Instalación](#instalación)
3. [Manual de usuario](#manual-de-usuario)
4. [Solución de problemas](#solución-de-problemas)
5. [Arquitectura](#arquitectura)
6. [Base de datos y API](#base-de-datos-y-api)
7. [Librerías](#librerías)
8. [Pruebas](#pruebas)

## Qué hace la app

| Función | Descripción |
|---|---|
| Catálogo | Descarga laptops, smartphones, tablets y accesorios desde una API |
| CRUD | Registrar, consultar, editar y eliminar productos (con deshacer) |
| Búsqueda y filtros | Por nombre, marca y categoría |
| Carrito | Se conserva al cerrar la app y respeta el stock |
| Compra | Descuenta el stock en una transacción (no hay pagos reales) |
| Sin conexión | Los datos se guardan en SQLite dentro del móvil |

## Instalación

### Requisitos

- Flutter 3.35 o superior (Dart 3.9)
- Android SDK y un emulador o un móvil Android con depuración USB
- Internet para la primera descarga del catálogo

### Pasos

```bash
git clone https://github.com/jort-tec-snt/lab1314-multipl-hardzone.git
cd lab1314-multipl-hardzone
flutter pub get
flutter devices                 # comprueba que aparezca tu móvil o emulador
flutter run
```

Para abrir un emulador ya creado: `flutter emulators` y luego
`flutter emulators --launch <id>`.

### Instalar el APK en un móvil

```bash
flutter build apk --release
flutter install                 # con el móvil conectado por USB
```

El archivo queda en `build/app/outputs/flutter-apk/app-release.apk`. Está firmado con la
clave de depuración: sirve para la demostración, no para publicarlo en una tienda.

## Manual de usuario

### 1. Primer inicio y catálogo

<img src="docs/gif/01-inicio.gif" width="280" align="right" alt="Primer inicio">

1. Abre **HardZone**. Aparece la pantalla de inicio durante unos segundos.
2. La primera vez, la app descarga el catálogo y lo guarda en el móvil.
3. Desliza hacia arriba para recorrer los productos.

Cada tarjeta muestra imagen, marca, nombre, precio y una etiqueta de stock:

| Etiqueta | Significado |
|---|---|
| Verde `Stock N` | 10 unidades o más |
| Ámbar `Quedan N` | Entre 1 y 9 unidades |
| Rojo `Agotado` | Sin unidades; no se puede agregar al carrito |

<br clear="right">

### 2. Registrar un producto

<img src="docs/gif/02-crear.gif" width="280" align="right" alt="Registrar un producto">

1. En el catálogo toca el botón **+ Nuevo**.
2. Completa el formulario.
3. Toca **REGISTRAR**. El producto aparece primero en la lista.

| Campo | Regla |
|---|---|
| Nombre | Obligatorio |
| Marca | Obligatoria |
| Categoría | Se elige de la lista |
| Precio (US$) | Mayor que 0; admite punto o coma decimal |
| Stock | Número entero de 0 en adelante |
| URL de imagen | Opcional; debe empezar con `https://` |
| Descripción | Opcional |

Si un dato falta o es inválido, el campo se marca en rojo. Un producto sin URL muestra una
imagen genérica de hardware.

<br clear="right">

### 3. Ver y editar un producto

<img src="docs/gif/03-editar.gif" width="280" align="right" alt="Ver y editar">

1. Toca una tarjeta para abrir el **detalle**.
2. Toca el ícono del **lápiz** en la parte superior.
3. Cambia los datos que necesites.
4. Toca **GUARDAR CAMBIOS**.

Si reduces el stock, las cantidades del carrito se ajustan automáticamente.

<br clear="right">

### 4. Eliminar y deshacer

<img src="docs/gif/04-eliminar.gif" width="280" align="right" alt="Eliminar y deshacer">

1. Abre el detalle del producto.
2. Toca el ícono del **tacho** rojo.
3. Confirma con **Eliminar**.
4. Para recuperarlo, toca **Deshacer** en el aviso inferior (dura unos segundos).

Un producto eliminado no vuelve a aparecer al sincronizar y se quita del carrito.

<br clear="right">

### 5. Buscar y filtrar

<img src="docs/gif/05-buscar.gif" width="280" align="right" alt="Buscar y filtrar">

1. Toca una categoría (**Laptops**, **Smartphones**, etc.). Desliza la fila para ver más.
2. Vuelve a **Todos** para quitar el filtro.
3. Escribe en el buscador un nombre o una marca.
4. Si nada coincide, se muestra "No hay productos con ese filtro".

La búsqueda y la categoría se pueden combinar.

<br clear="right">

### 6. Carrito y compra

<img src="docs/gif/06-carrito.gif" width="280" align="right" alt="Carrito y compra">

1. Toca el ícono de carrito de una tarjeta, o **AGREGAR AL CARRITO** en el detalle.
2. Abre la pestaña **Carrito**; el número indica las unidades.
3. Usa **+** y **−** para cambiar la cantidad.
4. Desliza un producto hacia la izquierda para quitarlo.
5. Toca **FINALIZAR COMPRA**. Se descuenta el stock y el carrito queda vacío.

<br clear="right">

### 7. Sin conexión y sincronización

<img src="docs/gif/07-sin-conexion.gif" width="280" align="right" alt="Modo sin conexión">

- Sin red aparece una franja ámbar y la app sigue funcionando con los datos locales.
- El botón de la **nube** (o deslizar la lista hacia abajo) sincroniza con la API.
- Sin Internet se muestra "Sin conexión a Internet".
- Al sincronizar solo se agregan los productos que faltan: tus cambios se respetan.

<br clear="right">

## Solución de problemas

| Problema | Solución |
|---|---|
| El catálogo está vacío | Conéctate a Internet y toca **Reintentar** |
| Faltan imágenes sin conexión | Solo quedan en caché las que ya se vieron |
| `flutter run` no encuentra dispositivo | Abre el emulador o activa la depuración USB |
| Error al compilar tras clonar | `flutter clean && flutter pub get` |
| Quiero empezar de cero | Ajustes de Android → Apps → HardZone → Borrar datos |

## Arquitectura

Arquitectura por capas con **MVVM** y patrón **Repositorio**.

![Arquitectura](docs/diagramas/arquitectura.png)

```
lib/
├── core/          constantes, formato de moneda y tema
├── domain/        entidades y contratos
├── data/          SQLite, API y repositorios concretos
├── presentation/  pantallas, widgets y ViewModels
└── main.dart      armado de dependencias
```

La pantalla siempre lee de SQLite y la API solo alimenta la base local (*offline-first*).

<details>
<summary>Diagramas de flujo</summary>

**Primer arranque y sincronización**

![Sincronización](docs/diagramas/flujo_sync.png)

**Registro de un producto**

![Registro](docs/diagramas/flujo_crear.png)

</details>

## Base de datos y API

![Modelo de datos](docs/diagramas/base_datos.png)

La base `hardzone.db` se crea sola. La eliminación es lógica (`is_deleted`) y las consultas
son parametrizadas.

Se consume [DummyJSON](https://dummyjson.com/docs/products) solo con peticiones `GET`:

```
https://dummyjson.com/products/category/{laptops|smartphones|tablets|mobile-accessories}?limit=0
```

## Librerías

| Librería | Uso |
|---|---|
| `sqflite`, `path` | Base de datos local |
| `dio` | Cliente HTTP |
| `provider` | Estado (ViewModels) |
| `cached_network_image` | Caché de imágenes |
| `shimmer`, `flutter_animate`, `lottie` | Efectos y animaciones |
| `intl` | Formato de precios |
| `connectivity_plus` | Aviso sin conexión |
| `sqflite_common_ffi`, `sqlite3` | Pruebas (desarrollo) |

## Pruebas

```bash
flutter analyze
flutter test
```

Cubren el CRUD, la búsqueda, la sincronización sin duplicados y las reglas del carrito.

## Autor

Jeronimo Ortiz · Tecsup
