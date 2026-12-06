import '../../domain/entities/cart_item.dart';
import 'app_database.dart';
import 'product_mapper.dart';

class CartLocalDataSource {
  CartLocalDataSource(this._appDb);

  final AppDatabase _appDb;

  /// Une el carrito con los productos mediante un JOIN.
  Future<List<CartItem>> getItems() async {
    final db = await _appDb.database;
    final rows = await db.rawQuery('''
      SELECT p.*, c.quantity
      FROM ${AppDatabase.cartItems} c
      JOIN ${AppDatabase.products} p ON p.id = c.product_id
      WHERE p.is_deleted = 0
      ORDER BY p.title
    ''');
    return [
      for (final row in rows)
        CartItem(
          product: productFromRow(row),
          quantity: row['quantity'] as int,
        ),
    ];
  }

  Future<bool> add(int productId) async {
    final db = await _appDb.database;
    return db.transaction((txn) async {
      final product = await txn.query(
        AppDatabase.products,
        columns: ['stock'],
        where: 'id = ? AND is_deleted = 0',
        whereArgs: [productId],
      );
      if (product.isEmpty) return false;
      final stock = product.first['stock'] as int;

      final current = await txn.query(
        AppDatabase.cartItems,
        where: 'product_id = ?',
        whereArgs: [productId],
      );
      final quantity = current.isEmpty ? 0 : current.first['quantity'] as int;
      if (quantity >= stock) return false;

      if (quantity == 0) {
        await txn.insert(AppDatabase.cartItems, {
          'product_id': productId,
          'quantity': 1,
        });
      } else {
        await txn.update(
          AppDatabase.cartItems,
          {'quantity': quantity + 1},
          where: 'product_id = ?',
          whereArgs: [productId],
        );
      }
      return true;
    });
  }

  Future<void> setQuantity(int productId, int quantity) async {
    if (quantity <= 0) return remove(productId);
    final db = await _appDb.database;
    await db.rawUpdate(
      '''
      UPDATE ${AppDatabase.cartItems}
      SET quantity = MIN(?, (SELECT stock FROM ${AppDatabase.products}
                             WHERE id = ?))
      WHERE product_id = ?
      ''',
      [quantity, productId, productId],
    );
  }

  Future<void> remove(int productId) async {
    final db = await _appDb.database;
    await db.delete(
      AppDatabase.cartItems,
      where: 'product_id = ?',
      whereArgs: [productId],
    );
  }

  /// Si algo falla, la transacción deshace todos los cambios.
  Future<void> checkout() async {
    final db = await _appDb.database;
    await db.transaction((txn) async {
      await txn.rawUpdate('''
        UPDATE ${AppDatabase.products}
        SET stock = stock - (SELECT quantity FROM ${AppDatabase.cartItems}
                             WHERE product_id = ${AppDatabase.products}.id)
        WHERE id IN (SELECT product_id FROM ${AppDatabase.cartItems})
      ''');
      await txn.delete(AppDatabase.cartItems);
    });
  }
}
