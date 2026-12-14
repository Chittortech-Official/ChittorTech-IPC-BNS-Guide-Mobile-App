import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_constants.dart';
import '../../data/local/database_helper.dart';
import '../../data/providers/app_providers.dart';

/// Non-blocking branded startup screen.
/// Renders immediately on frame 1 while SQLite databases and saved preferences initialize.
/// Respects reduced-motion accessibility preferences.
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fadeAnimation;
  late final Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 380),
    );
    _fadeAnimation = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
    _scaleAnimation = Tween<double>(begin: 0.95, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
    );

    WidgetsBinding.instance.addPostFrameCallback((_) => _bootstrap());
  }

  Future<void> _bootstrap() async {
    if (!mounted) return;
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    if (disableAnimations) {
      _controller.value = 1.0;
    } else {
      _controller.forward();
    }

    final minSplash = Future<void>.delayed(
      Duration(milliseconds: disableAnimations ? 80 : 520),
    );
    final initFuture = _initializeStorage();

    await Future.wait([minSplash, initFuture]);
    if (mounted) {
      context.go('/');
    }
  }

  Future<void> _initializeStorage() async {
    await DatabaseHelper.instance.initialize();
    await loadPersistedPreferences(ref);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: const Color(0xFF061A40),
        body: Center(
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: ScaleTransition(
              scale: _scaleAnimation,
              child: Image.asset(
                AppConstants.officialLogoAsset,
                width: 176,
                height: 176,
                semanticLabel: AppConstants.appName,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
