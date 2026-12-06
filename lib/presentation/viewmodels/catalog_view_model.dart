import 'package:flutter/foundation.dart';

import '../../domain/entities/product.dart';
import '../../domain/repositories/product_repository.dart';

/// Estado del catálogo. La vista observa y se redibuja con notifyListeners().
class CatalogViewModel extends ChangeNotifier {
  CatalogViewModel(this._repository);

  final ProductRepository _repository;

  List<Product> products = [];
  String search = '';
  String? category;
  bool isLoading = true;
  bool isSyncing = false;
  String? error;
  int _request = 0;

  /// Primer arranque: si la base está vacía, descarga el catálogo.
  Future<void> init() async {
    await load();
    if (products.isEmpty) await sync();
  }

  Future<void> load() async {
    final request = ++_request;
    try {
      final result = await _repository.getProducts(
        search: search,
        category: category,
      );
      // Se descarta la respuesta de una búsqueda anterior.
      if (request != _request) return;
      products = result;
    } catch (e) {
      error = 'No se pudo leer la base de datos.';
      debugPrint('$e');
    }
    isLoading = false;
    notifyListeners();
  }

  /// Devuelve cuántos productos nuevos llegaron, o null si falló.
  Future<int?> sync() async {
    if (isSyncing) return null;
    isSyncing = true;
    error = null;
    notifyListeners();
    int? added;
    try {
      added = await _repository.syncFromApi();
    } catch (e) {
      error = '$e';
    }
    isSyncing = false;
    await load();
    return added;
  }

  Future<void> setSearch(String value) {
    search = value;
    return load();
  }

  Future<void> setCategory(String? value) {
    category = value;
    notifyListeners();
    return load();
  }

  Future<void> save(Product product) async {
    if (product.id == null) {
      await _repository.create(product);
    } else {
      await _repository.update(product);
    }
    await load();
  }

  Future<void> delete(int id) async {
    await _repository.delete(id);
    await load();
  }

  Future<void> restore(int id) async {
    await _repository.restore(id);
    await load();
  }
}
