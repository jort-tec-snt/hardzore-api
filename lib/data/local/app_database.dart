import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

/// Abre (y crea la primera vez) la base de datos local `hardzone.db`.
class AppDatabase {
  AppDatabase({DatabaseFactory? factory, this.path}) : _factory = factory;

  static const version = 1;
  static const products = 'products';
  static const cartItems = 'cart_items';

  final DatabaseFactory? _factory;

  /// Solo se indica en las pruebas (base en memoria).
  final String? path;
  Future<Database>? _db;

  /// Se guarda el Future para que la base se abra una sola vez.
  Future<Database> get database => _db ??= _open();

  Future<Database> _open() async {
    final factory = _factory ?? databaseFactory;
    final dbPath =
        path ?? p.join(await factory.getDatabasesPath(), 'hardzone.db');
    return factory.openDatabase(
      dbPath,
      options: OpenDatabaseOptions(
        version: version,
        onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
        onCreate: _create,
      ),
    );
  }

  Future<void> _create(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $products (
        id          INTEGER PRIMARY KEY AUTOINCREMENT,
        api_id      INTEGER UNIQUE,
        title       TEXT    NOT NULL,
        description TEXT    NOT NULL DEFAULT '',
        brand       TEXT    NOT NULL DEFAULT '',
        category    TEXT    NOT NULL,
        price       REAL    NOT NULL CHECK (price >= 0),
        stock       INTEGER NOT NULL CHECK (stock >= 0),
        rating      REAL    NOT NULL DEFAULT 0,
        image_url   TEXT    NOT NULL DEFAULT '',
        is_deleted  INTEGER NOT NULL DEFAULT 0,
        updated_at  TEXT    NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE $cartItems (
        product_id INTEGER PRIMARY KEY
                   REFERENCES $products (id) ON DELETE CASCADE,
        quantity   INTEGER NOT NULL CHECK (quantity > 0)
      )
    ''');
  }

  Future<void> close() async {
    final db = await _db;
    await db?.close();
    _db = null;
  }
}
