import 'dart:ui';
import 'package:book_store/admin/admin.dart';
import 'package:book_store/bottom_navigation.dart';
import 'package:book_store/feature/shop/controller/customer_provider.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';
import './utils/themes/theme.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (context) => CustomerDetsProvider())
      ],
      child: GetMaterialApp(
        scrollBehavior: const MaterialScrollBehavior().copyWith(
          dragDevices: {PointerDeviceKind.mouse},
        ),
        debugShowCheckedModeBanner: false,
        title: 'Flutter Demo',
        themeMode: ThemeMode.dark, // keep as it was
        theme: TTheme.lightTheme,
        darkTheme: TTheme.darkTheme,
        // Use a custom page transition for navigation (subtle fade + translate)
        builder: (context, child) {
          return child!;
        },
        // Start with an animated splash; it will navigate to ProductTabPage when ready
        home: const _AnimatedSplashHost(),
        // Optional: you can still define routes if you want to use named navigation elsewhere
      ),
    );
  }
}

/// Small helper: custom page route that fades + slides in
class _FadeSlidePageRoute<T> extends PageRouteBuilder<T> {
  final Widget page;
  _FadeSlidePageRoute({required this.page})
      : super(
          pageBuilder: (context, animation, secondaryAnimation) => page,
          transitionDuration: const Duration(milliseconds: 420),
          reverseTransitionDuration: const Duration(milliseconds: 300),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            // fade & slight upward slide
            final fade = CurvedAnimation(parent: animation, curve: Curves.easeInOut);
            final offset = Tween<Offset>(begin: const Offset(0, 0.04), end: Offset.zero)
                .animate(CurvedAnimation(parent: animation, curve: Curves.easeOut));
            return FadeTransition(
              opacity: fade,
              child: SlideTransition(position: offset, child: child),
            );
          },
        );
}

/// A small host that shows an animated splash then replaces itself with ProductTabPage.
/// Kept self-contained so it doesn't require changing anything elsewhere.
class _AnimatedSplashHost extends StatefulWidget {
  const _AnimatedSplashHost({Key? key}) : super(key: key);

  @override
  State<_AnimatedSplashHost> createState() => _AnimatedSplashHostState();
}

class _AnimatedSplashHostState extends State<_AnimatedSplashHost> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scale;
  late final Animation<double> _fade;
  bool _navigated = false;

  @override
  void initState() {
    super.initState();

    // controller for image/icon animation
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 900));

    _scale = Tween<double>(begin: 0.86, end: 1.0).animate(CurvedAnimation(parent: _controller, curve: Curves.elasticOut));
    _fade = CurvedAnimation(parent: _controller, curve: Curves.easeIn);

    // start animation then navigate
    Future.delayed(const Duration(milliseconds: 80), () => _controller.forward());
    // Move to next screen after a short delay (so animation finishes)
    Future.delayed(const Duration(milliseconds: 1300), _goNextSafely);
  }

  void _goNextSafely() {
    if (_navigated || !mounted) return;
    _navigated = true;
    Navigator.of(context).pushReplacement(_FadeSlidePageRoute(page: const ProductTabPage()));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // Small decorative background: gradient + subtle blurred circles for "sexy" look
  Widget _buildDecorativeBackground(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return Stack(children: [
      Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: Theme.of(context).brightness == Brightness.dark
                ? [Colors.grey.shade900, Colors.black]
                : [Colors.blue.shade50, Colors.white],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
      ),
      // soft glowing circle top-left
      Positioned(
        left: -size.width * 0.15,
        top: -size.width * 0.15,
        child: Container(
          width: size.width * 0.55,
          height: size.width * 0.55,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Theme.of(context).colorScheme.primary.withOpacity(0.10),
          ),
        ),
      ),
      // soft glowing circle bottom-right
      Positioned(
        right: -size.width * 0.2,
        bottom: -size.width * 0.2,
        child: Container(
          width: size.width * 0.65,
          height: size.width * 0.65,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Theme.of(context).colorScheme.secondary.withOpacity(0.08),
          ),
        ),
      ),
      // subtle frosted blur overlay in center for focus
      Positioned.fill(
        child: BackdropFilter(filter: ImageFilter.blur(sigmaX: 0.8, sigmaY: 0.8), child: Container(color: Colors.transparent)),
      ),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final logoSize = MediaQuery.of(context).size.width * 0.36;

    return Scaffold(
      body: Stack(
        children: [
          _buildDecorativeBackground(context),
          // Center content
          Center(
            child: FadeTransition(
              opacity: _fade,
              child: ScaleTransition(
                scale: _scale,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // App icon / logo circle
                    Container(
                      width: logoSize,
                      height: logoSize,
                      decoration: BoxDecoration(
                        boxShadow: [
                          BoxShadow(
                            color: theme.colorScheme.primary.withOpacity(0.18),
                            blurRadius: 26,
                            offset: const Offset(0, 10),
                          )
                        ],
                        gradient: LinearGradient(
                          colors: [theme.colorScheme.primary, theme.colorScheme.secondary],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text(
                          'BS',
                          style: theme.textTheme.headlineMedium?.copyWith(color: Colors.white, fontWeight: FontWeight.w700, letterSpacing: 1.2),
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    // App name + tagline
                    Column(
                      children: [
                        Text('Book Store', style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
                        const SizedBox(height: 6),
                        Opacity(
                          opacity: 0.9,
                          child: Text('Discover — Read — Repeat', style: theme.textTheme.bodyMedium),
                        )
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Small skip option if user wants to jump quickly (non-intrusive)
          Positioned(
            right: 18,
            top: MediaQuery.of(context).padding.top + 12,
            child: SafeArea(
              child: TextButton(
                onPressed: _goNextSafely,
                child: const Text('Skip'),
                style: TextButton.styleFrom(foregroundColor: theme.colorScheme.onBackground.withOpacity(0.9)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
