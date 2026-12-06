import 'package:sqflite/sqflite.dart';

import '../../domain/entities/product.dart';
import 'app_database.dart';
import 'product_mapper.dart';

/// CRUD de productos en SQLite. Los valores siempre viajan en `whereArgs`
/// para evitar inyección SQL.
class ProductLocalDataSource {
  ProductLocalDataSource(this._appDb);

  final AppDatabase _appDb;

  // READ
  Future<List<Product>> query({String search = '', String? category}) async {
    final db = await _appDb.database;
    final where = ['is_deleted = 0'];
    final args = <Object?>[];

    final term = search.trim();
    if (term.isNotEmpty) {
      where.add('(title LIKE ? OR brand LIKE ?)');
      args.addAll(['%$term%', '%$term%']);
    }
    if (category != null) {
      where.add('category = ?');
      args.add(category);
    }

    final rows = await db.query(
      AppDatabase.products,
      where: where.join(' AND '),
      whereArgs: args,
      orderBy: 'id DESC',
    );
    return rows.map(productFromRow).toList();
  }

  Future<Product?> findById(int id) async {
    final db = await _appDb.database;
    final rows = await db.query(
      AppDatabase.products,
      where: 'id = ?',
      whereArgs: [id],
    );
    return rows.isEmpty ? null : productFromRow(rows.first);
  }

  /// Guarda el id que la API asignó a un producto creado en el móvil.
  Future<void> setApiId(int id, int? apiId) async {
    final db = await _appDb.database;
    await db.update(
      AppDatabase.products,
      {'api_id': apiId},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // CREATE
  Future<int> insert(Product product) async {
    final db = await _appDb.database;
    return db.insert(AppDatabase.products, productToRow(product));
  }

  /// Inserta en lote y omite los `api_id` ya existentes, así no se pisan
  /// las ediciones ni vuelven los productos eliminados.
  Future<int> insertMissing(List<Product> products) async {
    final db = await _appDb.database;
    return db.transaction((txn) async {
      final before = await _count(txn);
      final batch = txn.batch();
      for (final product in products) {
        batch.insert(
          AppDatabase.products,
          productToRow(product),
          conflictAlgorithm: ConflictAlgorithm.ignore,
        );
      }
      await batch.commit(noResult: true);
      return await _count(txn) - before;
    });
  }

  Future<int> _count(DatabaseExecutor db) async {
    final rows = await db.rawQuery(
      'SELECT COUNT(*) FROM ${AppDatabase.products}',
    );
    return Sqflite.firstIntValue(rows) ?? 0;
  }

  // UPDATE
  Future<void> update(Product product) async {
    final db = await _appDb.database;
    await db.transaction((txn) async {
      await txn.update(
        AppDatabase.products,
        productToRow(product),
        where: 'id = ?',
        whereArgs: [product.id],
      );
      // El carrito nunca puede pedir más unidades que el nuevo stock.
      if (product.stock == 0) {
        await txn.delete(
          AppDatabase.cartItems,
          where: 'product_id = ?',
          whereArgs: [product.id],
        );
      } else {
        await txn.update(
          AppDatabase.cartItems,
          {'quantity': product.stock},
          where: 'product_id = ? AND quantity > ?',
          whereArgs: [product.id, product.stock],
        );
      }
    });
  }

  // DELETE (borrado lógico: permite deshacer)
  Future<void> softDelete(int id) async {
    final db = await _appDb.database;
    await db.transaction((txn) async {
      await txn.update(
        AppDatabase.products,
        {'is_deleted': 1},
        where: 'id = ?',
        whereArgs: [id],
      );
      await txn.delete(
        AppDatabase.cartItems,
        where: 'product_id = ?',
        whereArgs: [id],
      );
    });
  }

  Future<void> restore(int id) async {
    final db = await _appDb.database;
    await db.update(
      AppDatabase.products,
      {'is_deleted': 0},
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
