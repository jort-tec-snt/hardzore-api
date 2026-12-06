import 'dart:ffi';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hardzone_api/data/local/app_database.dart';
import 'package:hardzone_api/data/local/cart_local_datasource.dart';
import 'package:hardzone_api/data/local/product_local_datasource.dart';
import 'package:hardzone_api/data/remote/product_api_service.dart';
import 'package:hardzone_api/domain/api_exception.dart';
import 'package:hardzone_api/data/repositories/product_repository_impl.dart';
import 'package:hardzone_api/domain/entities/product.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:sqlite3/open.dart';

/// API falsa: las pruebas no dependen de Internet.
class FakeApi extends ProductApiService {
  /// Llamadas recibidas, para comprobar que el CRUD pasa por la API.
  final calls = <String>[];

  /// Si es true, toda escritura falla como si no hubiera Internet.
  bool offline = false;

  void _write(String call) {
    if (offline) throw const ApiException('Sin conexión a Internet.');
    calls.add(call);
  }

  @override
  Future<int> create(Product product) async {
    _write('POST');
    return 195;
  }

  @override
  Future<void> update(int apiId, Product product) async => _write('PUT $apiId');

  @override
  Future<void> delete(int apiId) async => _write('DELETE $apiId');

  @override
  Future<List<Product>> fetchCatalog() async => [
    productFromJson({
      'id': 78,
      'title': 'Laptop de prueba',
      'category': 'laptops',
      'price': 999,
      'stock': 3,
    }),
  ];
}

const mouse = Product(
  title: 'Mouse gamer',
  description: '',
  brand: 'Logitech',
  category: 'peripherals',
  price: 25.5,
  stock: 2,
);

/// Algunas distribuciones Linux solo traen `libsqlite3.so.0`.
void useSystemSqlite() {
  if (!Platform.isLinux) return;
  open.overrideFor(OperatingSystem.linux, () {
    try {
      return DynamicLibrary.open('libsqlite3.so');
    } on ArgumentError {
      return DynamicLibrary.open('libsqlite3.so.0');
    }
  });
}

void main() {
  final factory = createDatabaseFactoryFfi(ffiInit: useSystemSqlite);

  late AppDatabase database;
  late FakeApi api;
  late ProductRepositoryImpl products;
  late CartLocalDataSource cart;

  setUp(() {
    database = AppDatabase(factory: factory, path: inMemoryDatabasePath);
    api = FakeApi();
    products = ProductRepositoryImpl(ProductLocalDataSource(database), api);
    cart = CartLocalDataSource(database);
  });

  tearDown(() => database.close());

  test('crea, lee, actualiza y elimina un producto', () async {
    final created = await products.create(mouse);
    expect((await products.getProducts()).single.title, 'Mouse gamer');

    await products.update(created.copyWith(price: 30));
    expect((await products.getProducts()).single.price, 30);

    await products.delete(created.id!);
    expect(await products.getProducts(), isEmpty);

    await products.restore(created.id!);
    expect(await products.getProducts(), hasLength(1));
  });

  test('busca por texto y categoría sin permitir inyección SQL', () async {
    await products.create(mouse);

    expect(await products.getProducts(search: 'logi'), hasLength(1));
    expect(await products.getProducts(category: 'laptops'), isEmpty);
    expect(await products.getProducts(search: "' OR 1=1 --"), isEmpty);
  });

  test('sincronizar no duplica, no pisa cambios ni revive borrados', () async {
    expect(await products.syncFromApi(), 1);
    final laptop = (await products.getProducts()).single;
    await products.update(laptop.copyWith(price: 500));

    expect(await products.syncFromApi(), 0);
    expect((await products.getProducts()).single.price, 500);

    await products.delete(laptop.id!);
    expect(await products.syncFromApi(), 0);
    expect(await products.getProducts(), isEmpty);
  });

  test('el carrito respeta el stock y la compra lo descuenta', () async {
    final id = (await products.create(mouse)).id!;

    expect(await cart.add(id), isTrue);
    expect(await cart.add(id), isTrue);
    expect(await cart.add(id), isFalse);
    await cart.setQuantity(id, 99);
    expect((await cart.getItems()).single.quantity, 2);

    await cart.checkout();
    expect(await cart.getItems(), isEmpty);
    expect((await products.getProducts()).single.stock, 0);
  });

  test('editar o eliminar un producto ajusta el carrito', () async {
    final product = await products.create(mouse);
    await cart.add(product.id!);
    await cart.add(product.id!);

    await products.update(product.copyWith(stock: 1));
    expect((await cart.getItems()).single.quantity, 1);

    await products.delete(product.id!);
    expect(await cart.getItems(), isEmpty);
  });

  test('crear envía POST y guarda en SQLite', () async {
    await products.create(mouse);
    expect(api.calls, ['POST']);
    expect(await products.getProducts(), hasLength(1));
  });

  test('editar y eliminar un producto de la API usan PUT y DELETE', () async {
    await products.syncFromApi();
    final laptop = (await products.getProducts()).single;

    await products.update(laptop.copyWith(price: 700));
    await products.delete(laptop.id!);

    expect(api.calls, ['PUT 78', 'DELETE 78']);
    expect(await products.getProducts(), isEmpty);
  });

  test('si la API falla, SQLite no cambia', () async {
    await products.syncFromApi();
    final laptop = (await products.getProducts()).single;
    api.offline = true;

    await expectLater(products.create(mouse), throwsA(isA<ApiException>()));
    await expectLater(
      products.update(laptop.copyWith(price: 1)),
      throwsA(isA<ApiException>()),
    );
    await expectLater(
      products.delete(laptop.id!),
      throwsA(isA<ApiException>()),
    );

    final stored = await products.getProducts();
    expect(stored, hasLength(1));
    expect(stored.single.price, 999);
  });
}
