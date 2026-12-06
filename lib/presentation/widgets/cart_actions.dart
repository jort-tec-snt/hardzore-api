import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../domain/entities/product.dart';
import '../viewmodels/cart_view_model.dart';

/// Agrega al carrito y avisa el resultado.
Future<void> addToCart(BuildContext context, Product product) async {
  final messenger = ScaffoldMessenger.of(context);
  final added = await context.read<CartViewModel>().add(product.id!);
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        duration: const Duration(seconds: 2),
        content: Text(
          added
              ? '${product.title} agregado al carrito'
              : 'No hay más unidades disponibles',
        ),
      ),
    );
}
