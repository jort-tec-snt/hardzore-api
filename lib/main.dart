import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/theme/app_theme.dart';
import 'data/local/app_database.dart';
import 'data/local/cart_local_datasource.dart';
import 'data/local/product_local_datasource.dart';
import 'data/remote/product_api_service.dart';
import 'data/repositories/cart_repository_impl.dart';
import 'data/repositories/product_repository_impl.dart';
import 'domain/repositories/cart_repository.dart';
import 'domain/repositories/product_repository.dart';
import 'presentation/screens/splash_screen.dart';
import 'presentation/viewmodels/cart_view_model.dart';
import 'presentation/viewmodels/catalog_view_model.dart';

void main() {
  // Aquí se arman las dependencias: es el único lugar que conoce las
  // implementaciones concretas.
  final database = AppDatabase();
  final ProductRepository products = ProductRepositoryImpl(
    ProductLocalDataSource(database),
    ProductApiService(),
  );
  final CartRepository cart = CartRepositoryImpl(CartLocalDataSource(database));

  runApp(HardZoneApp(products: products, cart: cart));
}

class HardZoneApp extends StatelessWidget {
  const HardZoneApp({super.key, required this.products, required this.cart});

  final ProductRepository products;
  final CartRepository cart;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => CatalogViewModel(products)),
        ChangeNotifierProvider(create: (_) => CartViewModel(cart)),
      ],
      child: MaterialApp(
        title: 'HardZone API',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.dark,
        home: const SplashScreen(),
      ),
    );
  }
}
