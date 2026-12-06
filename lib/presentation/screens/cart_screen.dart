import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';

import '../../core/constants.dart';
import '../../core/formatters.dart';
import '../../core/theme/app_theme.dart';
import '../viewmodels/cart_view_model.dart';
import '../viewmodels/catalog_view_model.dart';
import '../widgets/empty_state.dart';
import '../widgets/product_image.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  Future<void> _checkout(BuildContext context) async {
    final cart = context.read<CartViewModel>();
    final catalog = context.read<CatalogViewModel>();
    final total = formatMoney(cart.total);

    await cart.checkout();
    await catalog.load();
    if (!context.mounted) return;
    await showDialog<void>(
      context: context,
      builder: (dialog) => AlertDialog(
        icon: const Icon(
          Icons.check_circle,
          size: 64,
          color: AppColors.green,
        ).animate().scale(duration: 500.ms, curve: Curves.elasticOut),
        title: const Text('Compra registrada'),
        content: Text(
          'Total: $total\nEl stock se actualizó en la base local.',
          textAlign: TextAlign.center,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog),
            child: const Text('Aceptar'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartViewModel>();

    return Scaffold(
      appBar: AppBar(title: const Text('CARRITO')),
      body: cart.items.isEmpty
          ? const EmptyState(
              asset: AppAssets.emptyCart,
              icon: Icons.remove_shopping_cart_outlined,
              message: 'Tu carrito está vacío',
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: cart.items.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final item = cart.items[index];
                final id = item.product.id!;
                return Dismissible(
                  key: ValueKey(id),
                  direction: DismissDirection.endToStart,
                  onDismissed: (_) {
                    // Se quita de la lista antes de esperar a SQLite.
                    cart.items.removeWhere((e) => e.product.id == id);
                    cart.remove(id);
                  },
                  background: const Align(
                    alignment: Alignment.centerRight,
                    child: Padding(
                      padding: EdgeInsets.only(right: 24),
                      child: Icon(Icons.delete, color: AppColors.magenta),
                    ),
                  ),
                  child: Card(
                    child: ListTile(
                      contentPadding: const EdgeInsets.fromLTRB(12, 4, 4, 4),
                      leading: SizedBox.square(
                        dimension: 56,
                        child: ProductImage(item.product.imageUrl),
                      ),
                      title: Text(
                        item.product.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      subtitle: Text(
                        formatMoney(item.subtotal),
                        style: const TextStyle(color: AppColors.cyan),
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            tooltip: 'Quitar una unidad',
                            onPressed: () =>
                                cart.setQuantity(id, item.quantity - 1),
                            icon: const Icon(Icons.remove_circle_outline),
                          ),
                          Text(
                            '${item.quantity}',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          IconButton(
                            tooltip: 'Agregar una unidad',
                            onPressed: item.quantity >= item.product.stock
                                ? null
                                : () => cart.add(id),
                            icon: const Icon(Icons.add_circle_outline),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
      bottomNavigationBar: cart.items.isEmpty
          ? null
          : Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('TOTAL', style: TextStyle(fontSize: 18)),
                      Text(
                        formatMoney(cart.total),
                        style: const TextStyle(
                          fontFamily: 'Orbitron',
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                          color: AppColors.cyan,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: () => _checkout(context),
                    child: const Text('FINALIZAR COMPRA'),
                  ),
                ],
              ),
            ),
    );
  }
}
