import 'package:flutter/material.dart';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; 


class TAppbarTheme {
  TAppbarTheme._();

  // Light AppBar Theme with animation ready
  static AppBarTheme lightAppbarTheme = AppBarTheme(
    backgroundColor: Colors.transparent,
    elevation: 0,
    foregroundColor: Colors.black,
    titleTextStyle: const TextStyle(
      color: Colors.black,
      fontSize: 28,
      fontWeight: FontWeight.bold,
    ),
    systemOverlayStyle: const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ),
    toolbarHeight: 70,
    // Flexible space can be animated using PreferredSize + AnimatedContainer
    // Use AnimatedAppBar in your Scaffold for full effect
  );

  // Dark AppBar Theme with animation ready
  static AppBarTheme darkAppbarTheme = AppBarTheme(
    backgroundColor: Colors.transparent,
    elevation: 0,
    foregroundColor: Colors.white,
    titleTextStyle: const TextStyle(
      color: Colors.white,
      fontSize: 28,
      fontWeight: FontWeight.bold,
    ),
    systemOverlayStyle: const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ),
    toolbarHeight: 70,
  );
}

/// Example usage of animated AppBar
class AnimatedAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final bool isScrolled;

  const AnimatedAppBar({super.key, required this.title, this.isScrolled = false});

  @override
  Size get preferredSize => const Size.fromHeight(70);

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
      decoration: BoxDecoration(
        color: isScrolled
            ? (isDark ? Colors.black.withOpacity(0.9) : Colors.white.withOpacity(0.9))
            : Colors.transparent,
        boxShadow: isScrolled
            ? [
                BoxShadow(
                  color: isDark ? Colors.white24 : Colors.black12,
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ]
            : [],
      ),
      child: AppBar(
        title: Text(
          title,
          style: Theme.of(context).appBarTheme.titleTextStyle,
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
    );
  }
}
