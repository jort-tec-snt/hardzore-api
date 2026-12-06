import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:lottie/lottie.dart';
import 'package:provider/provider.dart';

import '../../core/constants.dart';
import '../../core/theme/app_theme.dart';
import '../viewmodels/cart_view_model.dart';
import '../viewmodels/catalog_view_model.dart';
import 'home_shell.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _start());
  }

  Future<void> _start() async {
    // La carga sigue en segundo plano; el catálogo muestra su propio estado.
    context.read<CatalogViewModel>().init();
    context.read<CartViewModel>().load();
    await Future<void>.delayed(const Duration(milliseconds: 2400));
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 500),
        pageBuilder: (_, _, _) => const HomeShell(),
        transitionsBuilder: (_, animation, _, child) =>
            FadeTransition(opacity: animation, child: child),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            AppAssets.splashBg,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => const DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  radius: 1,
                  colors: [Color(0xFF14203A), AppColors.background],
                ),
              ),
            ),
          ),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Lottie.asset(AppAssets.loader, width: 160, height: 160),
              const SizedBox(height: 24),
              const Text(
                    'HARDZONE',
                    style: TextStyle(
                      fontFamily: 'Orbitron',
                      fontSize: 34,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 6,
                      color: AppColors.cyan,
                    ),
                  )
                  .animate()
                  .fadeIn(duration: 600.ms)
                  .slideY(begin: 0.4)
                  .then()
                  .shimmer(duration: 900.ms, color: AppColors.magenta),
              const Text(
                'Hardware y accesorios',
                style: TextStyle(fontSize: 18, letterSpacing: 2),
              ).animate(delay: 400.ms).fadeIn(),
            ],
          ),
        ],
      ),
    );
  }
}
