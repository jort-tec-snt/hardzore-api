import 'package:flutter/foundation.dart';

import '../../domain/entities/cart_item.dart';
import '../../domain/repositories/cart_repository.dart';

class CartViewModel extends ChangeNotifier {
  CartViewModel(this._repository);

  final CartRepository _repository;

  List<CartItem> items = [];

  int get count => items.fold(0, (sum, item) => sum + item.quantity);
  double get total => items.fold(0, (sum, item) => sum + item.subtotal);

  Future<void> load() async {
    items = await _repository.getItems();
    notifyListeners();
  }

  Future<bool> add(int productId) async {
    final added = await _repository.add(productId);
    await load();
    return added;
  }

  Future<void> setQuantity(int productId, int quantity) async {
    await _repository.setQuantity(productId, quantity);
    await load();
  }

  Future<void> remove(int productId) async {
    await _repository.remove(productId);
    await load();
  }

  Future<void> checkout() async {
    await _repository.checkout();
    await load();
  }
}
