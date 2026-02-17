import '/utils/themes/custom_themes/appbar_theme.dart';
import '/utils/themes/custom_themes/text_button_theme.dart';
import 'package:flutter/material.dart';
import './custom_themes/textTheme.dart';
import './custom_themes/elevatedButtonTheme.dart';
import './custom_themes/textFieldTheme.dart';
import './custom_themes/outlineButtonTheme.dart';
import 'custom_themes/checkBoxTheme.dart';
import 'custom_themes/chipTheme.dart';

/// Small ThemeExtension that exposes common animation durations / curves
/// so the rest of the app uses a consistent motion system.
@immutable
class AppAnimations extends ThemeExtension<AppAnimations> {
  final Duration short;
  final Duration medium;
  final Duration long;
  final Curve standardCurve;
  final Curve decelerateCurve;

  const AppAnimations({
    required this.short,
    required this.medium,
    required this.long,
    required this.standardCurve,
    required this.decelerateCurve,
  });

  static const AppAnimations light = AppAnimations(
    short: Duration(milliseconds: 180),
    medium: Duration(milliseconds: 360),
    long: Duration(milliseconds: 520),
    standardCurve: Curves.easeInOut,
    decelerateCurve: Curves.decelerate,
  );

  @override
  AppAnimations copyWith({
    Duration? short,
    Duration? medium,
    Duration? long,
    Curve? standardCurve,
    Curve? decelerateCurve,
  }) {
    return AppAnimations(
      short: short ?? this.short,
      medium: medium ?? this.medium,
      long: long ?? this.long,
      standardCurve: standardCurve ?? this.standardCurve,
      decelerateCurve: decelerateCurve ?? this.decelerateCurve,
    );
  }

  @override
  AppAnimations lerp(ThemeExtension<AppAnimations>? other, double t) {
    if (other is! AppAnimations) return this;
    return AppAnimations(
      short: Duration(
          milliseconds:
              (short.inMilliseconds + (other.short.inMilliseconds - short.inMilliseconds) * t).round()),
      medium: Duration(
          milliseconds:
              (medium.inMilliseconds + (other.medium.inMilliseconds - medium.inMilliseconds) * t).round()),
      long: Duration(
          milliseconds:
              (long.inMilliseconds + (other.long.inMilliseconds - long.inMilliseconds) * t).round()),
      standardCurve: t < 0.5 ? standardCurve : other.standardCurve,
      decelerateCurve: t < 0.5 ? decelerateCurve : other.decelerateCurve,
    );
  }
}

class TTheme {
  TTheme._();

  // Centralized page transition builder that slightly fades + slides up
  static final PageTransitionsTheme _pageTransitionsTheme = PageTransitionsTheme(builders: {
    for (final platform in TargetPlatform.values)
      platform: const _FadeSlidePageTransitionsBuilder(),
  });

  static ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    visualDensity: VisualDensity.adaptivePlatformDensity,
    textTheme: TTextTheme.lightTextTheme,
    elevatedButtonTheme: TElevatedButtonTheme.lightElevatedButtonTheme,
    inputDecorationTheme: TTextInputField.lightTextFieldTheme,
    outlinedButtonTheme: TOutlineButtonTheme.lightOutlinButtonTheme,
    checkboxTheme: TCheckBoxTheme.lightCheckBoxTheme,
    chipTheme: TChipTheme.lightChipTheme,
    appBarTheme: TAppbarTheme.lightAppbarTheme,
    textButtonTheme: TTextButtonTheme.lightTextButtonTheme,
    splashFactory: InkRipple.splashFactory,
    hoverColor: Colors.black.withOpacity(0.04),
    highlightColor: Colors.black.withOpacity(0.02),
    shadowColor: Colors.black.withOpacity(0.12),
    pageTransitionsTheme: _pageTransitionsTheme,
    extensions: const <ThemeExtension<dynamic>>[
      AppAnimations.light,
    ],
  );

  static ThemeData darkTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: Colors.black,
    visualDensity: VisualDensity.adaptivePlatformDensity,
    textTheme: TTextTheme.darkTextTheme,
    elevatedButtonTheme: TElevatedButtonTheme.darkElevatedButtonTheme,
    inputDecorationTheme: TTextInputField.darkTextFieldTheme,
    outlinedButtonTheme: TOutlineButtonTheme.darkOutlinButtonTheme,
    checkboxTheme: TCheckBoxTheme.darkCheckBoxTheme,
    chipTheme: TChipTheme.darkChipTheme,
    appBarTheme: TAppbarTheme.darkAppbarTheme,
    textButtonTheme: TTextButtonTheme.darkTextButtonTheme,
    splashFactory: InkSparkle.splashFactory, // subtle sparkle in dark mode if available
    hoverColor: Colors.white.withOpacity(0.03),
    highlightColor: Colors.white.withOpacity(0.02),
    shadowColor: Colors.black.withOpacity(0.35),
    pageTransitionsTheme: _pageTransitionsTheme,
    extensions: const <ThemeExtension<dynamic>>[
      AppAnimations.light, // same durations for now (ok to tweak later)
    ],
  );
}

/// Small custom PageTransitionsBuilder that does a gentle fade + upward slide.
/// Using a single builder keeps transitions consistent across the app.
class _FadeSlidePageTransitionsBuilder extends PageTransitionsBuilder {
  const _FadeSlidePageTransitionsBuilder();

  @override
  Widget buildTransitions<T>(
      PageRoute<T> route,
      BuildContext context,
      Animation<double> animation,
      Animation<double> secondaryAnimation,
      Widget child) {
    // fade and slightly translate the page upwards when entering
    final fade = CurvedAnimation(parent: animation, curve: Curves.easeInOut);
    final offset = Tween<Offset>(begin: const Offset(0, 0.04), end: Offset.zero)
        .animate(CurvedAnimation(parent: animation, curve: Curves.easeOut));
    return FadeTransition(
      opacity: fade,
      child: SlideTransition(position: offset, child: child),
    );
  }
}
