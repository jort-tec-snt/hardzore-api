import '../entities/product.dart';

/// Contrato que usa la capa de presentación.
abstract class ProductRepository {
  Future<List<Product>> getProducts({String search = '', String? category});
  Future<Product> create(Product product);
  Future<void> update(Product product);
  Future<void> delete(int id);
  Future<void> restore(int id);

  /// Descarga el catálogo de la API e inserta solo lo que falta.
  /// Devuelve la cantidad de productos nuevos.
  Future<int> syncFromApi();
}
