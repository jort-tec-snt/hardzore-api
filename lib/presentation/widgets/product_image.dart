import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

import '../../core/constants.dart';
import '../../core/theme/app_theme.dart';

/// Imagen de red con caché en disco: una vez vista, funciona sin Internet.
class ProductImage extends StatelessWidget {
  const ProductImage(this.url, {super.key});

  final String url;

  @override
  Widget build(BuildContext context) {
    if (url.isEmpty) return const _Placeholder();
    return CachedNetworkImage(
      imageUrl: url,
      fit: BoxFit.contain,
      placeholder: (_, _) => Shimmer.fromColors(
        baseColor: AppColors.surface,
        highlightColor: Colors.white24,
        child: const ColoredBox(color: Colors.white),
      ),
      errorWidget: (_, _, _) => const _Placeholder(),
    );
  }
}

class _Placeholder extends StatelessWidget {
  const _Placeholder();

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      AppAssets.placeholder,
      fit: BoxFit.contain,
      errorBuilder: (_, _, _) => const Center(
        child: Icon(Icons.memory, size: 48, color: AppColors.muted),
      ),
    );
  }
}
