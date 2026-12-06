import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';

import '../../core/constants.dart';
import '../../core/formatters.dart';
import '../../core/theme/app_theme.dart';
import '../../domain/api_exception.dart';
import '../../domain/entities/product.dart';
import '../viewmodels/cart_view_model.dart';
import '../viewmodels/catalog_view_model.dart';
import '../widgets/cart_actions.dart';
import '../widgets/product_image.dart';
import '../widgets/stock_badge.dart';
import 'product_form_screen.dart';

class ProductDetailScreen extends StatefulWidget {
  const ProductDetailScreen({super.key, required this.product});

  final Product product;

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  late Product _product = widget.product;

  Future<void> _edit() async {
    final updated = await Navigator.of(context).push(
      MaterialPageRoute<Product>(
        builder: (_) => ProductFormScreen(product: _product),
      ),
    );
    if (updated != null && mounted) setState(() => _product = updated);
  }

  Future<void> _delete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: const Text('Eliminar producto'),
        content: Text('¿Eliminar "${_product.title}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialog, true),
            child: const Text(
              'Eliminar',
              style: TextStyle(color: AppColors.magenta),
            ),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    final catalog = context.read<CatalogViewModel>();
    final cart = context.read<CartViewModel>();
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final id = _product.id!;

    try {
      await catalog.delete(id);
    } catch (e) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            e is ApiException ? e.message : 'No se pudo eliminar el producto',
          ),
        ),
      );
      return;
    }
    await cart.load();
    navigator.pop();
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: const Text('Producto eliminado'),
          duration: const Duration(seconds: 4),
          action: SnackBarAction(
            label: 'Deshacer',
            onPressed: () => catalog.restore(id).catchError((Object e) {
              messenger.showSnackBar(
                SnackBar(
                  content: Text(
                    e is ApiException ? e.message : 'No se pudo restaurar',
                  ),
                ),
              );
            }),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('DETALLE'),
        actions: [
          IconButton(
            tooltip: 'Editar',
            onPressed: _edit,
            icon: const Icon(Icons.edit),
          ),
          IconButton(
            tooltip: 'Eliminar',
            onPressed: _delete,
            icon: const Icon(Icons.delete_outline, color: AppColors.magenta),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          SizedBox(
            height: 260,
            child: Hero(
              tag: 'product-${_product.id}',
              child: ProductImage(_product.imageUrl),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            '${_product.brand} · '
            '${categoryLabels[_product.category] ?? _product.category}',
            style: text.titleSmall?.copyWith(color: AppColors.muted),
          ),
          Text(_product.title, style: text.headlineSmall),
          const SizedBox(height: 12),
          Row(
            children: [
              Text(
                formatMoney(_product.price),
                style: const TextStyle(
                  fontFamily: 'Orbitron',
                  fontSize: 26,
                  fontWeight: FontWeight.w700,
                  color: AppColors.cyan,
                ),
              ),
              const Spacer(),
              StockBadge(_product.stock),
            ],
          ),
          if (_product.rating > 0) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.star, color: AppColors.amber),
                const SizedBox(width: 4),
                Text(_product.rating.toStringAsFixed(1)),
              ],
            ),
          ],
          const SizedBox(height: 16),
          Text(
            _product.description.isEmpty
                ? 'Sin descripción.'
                : _product.description,
            style: text.bodyLarge,
          ).animate().fadeIn(delay: 200.ms),
          const SizedBox(height: 12),
          Text(
            _product.apiId == null
                ? 'Origen: registrado en este dispositivo'
                : 'Origen: API (id ${_product.apiId})',
            style: const TextStyle(color: AppColors.muted),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: FilledButton.icon(
            onPressed: _product.stock == 0
                ? null
                : () => addToCart(context, _product),
            icon: const Icon(Icons.add_shopping_cart),
            label: const Text('AGREGAR AL CARRITO'),
          ),
        ),
      ),
    );
  }
}
