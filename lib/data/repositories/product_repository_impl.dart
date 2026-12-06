import '../../core/constants.dart';
import '../../domain/api_exception.dart';
import '../../domain/entities/product.dart';
import '../../domain/repositories/product_repository.dart';
import '../local/product_local_datasource.dart';
import '../remote/product_api_service.dart';

/// El CRUD pasa primero por la API REST; SQLite funciona como caché local.
///
/// Regla: si la API falla, SQLite NO se modifica y el error llega a la
/// pantalla. Así el móvil nunca muestra algo que el servidor rechazó.
class ProductRepositoryImpl implements ProductRepository {
  ProductRepositoryImpl(this._local, this._api);

  final ProductLocalDataSource _local;
  final ProductApiService _api;

  /// Lectura siempre desde la caché local (rápida y funciona sin conexión).
  @override
  Future<List<Product>> getProducts({String search = '', String? category}) =>
      _local.query(search: search, category: category);

  // CREATE: POST a la API y luego se guarda en SQLite.
  @override
  Future<Product> create(Product product) async {
    final remoteId = await _api.create(product);
    // DummyJSON devuelve siempre el mismo id y no lo guarda: usarlo
    // chocaría con el UNIQUE de api_id y luego daría 404.
    final apiId = ApiConstants.serverPersistsWrites ? remoteId : null;
    final id = await _local.insert(product.copyWith(apiId: apiId));
    return product.copyWith(id: id, apiId: apiId);
  }

  // UPDATE: PUT a la API (si el producto existe allá) y luego SQLite.
  @override
  Future<void> update(Product product) async {
    final apiId = product.apiId;
    if (apiId != null) {
      await _tolerateSimulated404(() => _api.update(apiId, product));
    }
    await _local.update(product);
  }

  // DELETE: DELETE a la API y luego borrado lógico local (permite deshacer).
  @override
  Future<void> delete(int id) async {
    final product = await _local.findById(id);
    final apiId = product?.apiId;
    if (apiId != null) await _tolerateSimulated404(() => _api.delete(apiId));
    await _local.softDelete(id);
  }

  @override
  Future<void> restore(int id) async {
    final product = await _local.findById(id);
    // En un servidor real el DELETE sí se aplicó: hay que volver a crearlo.
    if (product != null && ApiConstants.serverPersistsWrites) {
      final newId = await _api.create(product);
      await _local.setApiId(id, newId);
    }
    await _local.restore(id);
  }

  @override
  Future<int> syncFromApi() async {
    final remote = await _api.fetchCatalog();
    return _local.insertMissing(remote);
  }

  /// Un servidor que simula (DummyJSON) responde 404 al tocar algo que
  /// "creamos" antes, porque nunca lo guardó. Eso no es un error real.
  Future<void> _tolerateSimulated404(Future<void> Function() call) async {
    try {
      await call();
    } on ApiException catch (e) {
      if (ApiConstants.serverPersistsWrites || e.statusCode != 404) rethrow;
    }
  }
}
