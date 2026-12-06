import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

class StockBadge extends StatelessWidget {
  const StockBadge(this.stock, {super.key});

  final int stock;

  @override
  Widget build(BuildContext context) {
    final (color, label) = switch (stock) {
      0 => (AppColors.magenta, 'Agotado'),
      < 10 => (AppColors.amber, 'Quedan $stock'),
      _ => (AppColors.green, 'Stock $stock'),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: AppColors.background.withValues(alpha: 0.8),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color),
      ),
      child: Text(
        label,
        style: TextStyle(color: color, fontWeight: FontWeight.w700),
      ),
    );
  }
}
