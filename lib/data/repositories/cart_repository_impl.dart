import '../../domain/entities/cart_item.dart';
import '../../domain/repositories/cart_repository.dart';
import '../local/cart_local_datasource.dart';

class CartRepositoryImpl implements CartRepository {
  CartRepositoryImpl(this._local);

  final CartLocalDataSource _local;

  @override
  Future<List<CartItem>> getItems() => _local.getItems();

  @override
  Future<bool> add(int productId) => _local.add(productId);

  @override
  Future<void> setQuantity(int productId, int quantity) =>
      _local.setQuantity(productId, quantity);

  @override
  Future<void> remove(int productId) => _local.remove(productId);

  @override
  Future<void> checkout() => _local.checkout();
}
