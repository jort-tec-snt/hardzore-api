import '../entities/cart_item.dart';

abstract class CartRepository {
  Future<List<CartItem>> getItems();

  /// Suma una unidad. Devuelve false si ya no hay más stock.
  Future<bool> add(int productId);
  Future<void> setQuantity(int productId, int quantity);
  Future<void> remove(int productId);

  /// Descuenta el stock y vacía el carrito en una sola transacción.
  Future<void> checkout();
}
