/// Constantes compartidas por toda la app.
class ApiConstants {
  static const baseUrl = 'https://dummyjson.com';

  /// DummyJSON acepta POST, PUT y DELETE pero NO guarda nada (los simula).
  /// Si algún día se apunta a un servidor real (json-server, Express...),
  /// basta con cambiar [baseUrl] y poner esto en `true`.
  static const serverPersistsWrites = false;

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
