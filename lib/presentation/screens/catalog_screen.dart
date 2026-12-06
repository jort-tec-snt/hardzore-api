import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';

import '../../core/constants.dart';
import '../../core/theme/app_theme.dart';
import '../viewmodels/catalog_view_model.dart';
import '../widgets/cart_actions.dart';
import '../widgets/empty_state.dart';
import '../widgets/product_card.dart';
import 'product_detail_screen.dart';
import 'product_form_screen.dart';

const _gridDelegate = SliverGridDelegateWithMaxCrossAxisExtent(
  maxCrossAxisExtent: 240,
  mainAxisExtent: 270,
  mainAxisSpacing: 12,
  crossAxisSpacing: 12,
);

class CatalogScreen extends StatelessWidget {
  const CatalogScreen({super.key});

  Future<void> _sync(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final viewModel = context.read<CatalogViewModel>();
    final added = await viewModel.sync();
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            added == null
                ? viewModel.error ?? 'Sincronización en curso'
                : 'Sincronizado: $added productos nuevos',
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<CatalogViewModel>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('HARDZONE'),
        actions: [
          IconButton(
            tooltip: 'Sincronizar con la API',
            onPressed: viewModel.isSyncing ? null : () => _sync(context),
            icon: const Icon(Icons.cloud_sync),
          ),
        ],
        bottom: viewModel.isSyncing
            ? const PreferredSize(
                preferredSize: Size.fromHeight(2),
                child: LinearProgressIndicator(minHeight: 2),
              )
            : null,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const ProductFormScreen()),
        ),
        icon: const Icon(Icons.add),
        label: const Text('Nuevo'),
      ),
      body: Column(
        children: [
          const _OfflineBanner(),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: TextField(
              onChanged: viewModel.setSearch,
              onTapOutside: (_) => FocusScope.of(context).unfocus(),
              textInputAction: TextInputAction.search,
              decoration: const InputDecoration(
                hintText: 'Buscar por nombre o marca',
                prefixIcon: Icon(Icons.search),
                isDense: true,
              ),
            ),
          ),
          SizedBox(
            height: 48,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: [
                _chip(viewModel, null, 'Todos'),
                for (final entry in categoryLabels.entries)
                  _chip(viewModel, entry.key, entry.value),
              ],
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () => _sync(context),
              child: _body(context, viewModel),
            ),
          ),
        ],
      ),
    );
  }

  Widget _chip(CatalogViewModel viewModel, String? value, String label) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: ChoiceChip(
        label: Text(label),
        selected: viewModel.category == value,
        onSelected: (_) => viewModel.setCategory(value),
      ),
    );
  }

  Widget _body(BuildContext context, CatalogViewModel viewModel) {
    final isFirstLoad =
        viewModel.products.isEmpty &&
        (viewModel.isLoading || viewModel.isSyncing);
    if (isFirstLoad) return const _LoadingGrid();

    if (viewModel.products.isEmpty) {
      final filtering =
          viewModel.search.isNotEmpty || viewModel.category != null;
      return EmptyState(
        asset: AppAssets.emptySearch,
        icon: Icons.search_off,
        message: filtering
            ? 'No hay productos con ese filtro'
            : viewModel.error ?? 'El catálogo está vacío',
        actionLabel: filtering ? null : 'Reintentar',
        onAction: () => _sync(context),
      );
    }

    return CustomScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      slivers: [
        if (viewModel.search.isEmpty && viewModel.category == null)
          const SliverToBoxAdapter(child: _Banner()),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 90),
          sliver: SliverGrid.builder(
            gridDelegate: _gridDelegate,
            itemCount: viewModel.products.length,
            itemBuilder: (context, index) {
              final product = viewModel.products[index];
              return ProductCard(
                    key: ValueKey(product.id),
                    product: product,
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => ProductDetailScreen(product: product),
                      ),
                    ),
                    onAdd: () => addToCart(context, product),
                  )
                  .animate()
                  .fadeIn(delay: (40 * (index % 6)).ms, duration: 300.ms)
                  .slideY(begin: 0.12);
            },
          ),
        ),
      ],
    );
  }
}

class _Banner extends StatelessWidget {
  const _Banner();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: AspectRatio(
          aspectRatio: 21 / 9,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.asset(
                AppAssets.homeBanner,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Color(0xFF0B3A55), Color(0xFF4A1238)],
                    ),
                  ),
                ),
              ),
              const Padding(
                padding: EdgeInsets.all(16),
                child: Align(
                  alignment: Alignment.bottomLeft,
                  child: Text(
                    'ARMA TU SETUP',
                    style: TextStyle(
                      fontFamily: 'Orbitron',
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      shadows: [Shadow(blurRadius: 12)],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Aviso en vivo cuando el móvil se queda sin red.
class _OfflineBanner extends StatefulWidget {
  const _OfflineBanner();

  @override
  State<_OfflineBanner> createState() => _OfflineBannerState();
}

class _OfflineBannerState extends State<_OfflineBanner> {
  final _changes = Connectivity().onConnectivityChanged;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<ConnectivityResult>>(
      stream: _changes,
      builder: (context, snapshot) {
        final offline =
            snapshot.data?.contains(ConnectivityResult.none) ?? false;
        if (!offline) return const SizedBox.shrink();
        return Container(
          width: double.infinity,
          color: AppColors.amber,
          padding: const EdgeInsets.all(4),
          child: const Text(
            'Sin conexión: trabajando con los datos locales',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.background,
              fontWeight: FontWeight.w700,
            ),
          ),
        );
      },
    );
  }
}

class _LoadingGrid extends StatelessWidget {
  const _LoadingGrid();

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: AppColors.surface,
      highlightColor: Colors.white24,
      child: GridView.builder(
        padding: const EdgeInsets.all(16),
        gridDelegate: _gridDelegate,
        itemCount: 6,
        itemBuilder: (_, _) => const Card(color: Colors.white),
      ),
    );
  }
}
