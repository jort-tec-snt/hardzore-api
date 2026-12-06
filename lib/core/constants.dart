/// Constantes compartidas por toda la app.
class ApiConstants {
  /// Backend propio (carpeta `backend/`). 10.0.2.2 es el PC visto desde el
  /// emulador de Android. En un celular real se indica la IP del PC:
  /// `flutter run --dart-define=API_URL=http://192.168.1.10:3000`
  static const baseUrl = String.fromEnvironment(
    'API_URL',
    defaultValue: 'http://10.0.2.2:3000',
  );

  /// El backend propio guarda los cambios. Con DummyJSON (que solo los
  /// simula) esto debe ser `false`.
  static const serverPersistsWrites = true;

  /// Categorías de la API que corresponden a la tienda.
  static const categories = [
    'laptops',
    'smartphones',
    'tablets',
    'mobile-accessories',
  ];
}

/// Nombre visible de cada categoría (clave = valor guardado en SQLite).
const categoryLabels = <String, String>{
  'laptops': 'Laptops',
  'smartphones': 'Smartphones',
  'tablets': 'Tablets',
  'mobile-accessories': 'Accesorios',
  'components': 'Componentes',
  'peripherals': 'Periféricos',
};

/// Rutas de las imágenes y animaciones (ver docs/PROMPTS.md).
class AppAssets {
  static const splashBg = 'assets/images/splash_bg.png';
  static const homeBanner = 'assets/images/home_banner.png';
  static const emptyCart = 'assets/images/empty_cart.png';
  static const emptySearch = 'assets/images/empty_search.png';
  static const placeholder = 'assets/images/product_placeholder.png';
  static const loader = 'assets/animations/loader.json';
}
