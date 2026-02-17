import 'package:flutter/material.dart';

class TElevatedButtonTheme {
  TElevatedButtonTheme._();

  static ElevatedButtonThemeData lightElevatedButtonTheme =
      ElevatedButtonThemeData(
    style: ButtonStyle(
      // background color changes smoothly based on state
      backgroundColor: MaterialStateProperty.resolveWith<Color>((states) {
        if (states.contains(MaterialState.disabled)) {
          return Colors.blue.shade200;
        }
        if (states.contains(MaterialState.pressed)) {
          return Colors.blue.shade700;
        }
        if (states.contains(MaterialState.hovered)) {
          return Colors.blue.shade600;
        }
        return Colors.blue; // default
      }),
      // text color
      foregroundColor: const MaterialStatePropertyAll<Color>(Colors.white),
      // slight elevation change for pressed/hovered states
      elevation: MaterialStateProperty.resolveWith<double>((states) {
        if (states.contains(MaterialState.disabled)) return 0;
        if (states.contains(MaterialState.pressed)) return 8;
        if (states.contains(MaterialState.hovered)) return 6;
        return 4; // default elevation
      }),
      // shadow color (subtle)
      shadowColor: MaterialStatePropertyAll<Color>(Colors.black26),
      // shape and radius
      shape: MaterialStatePropertyAll<RoundedRectangleBorder>(
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      // padding & text style
      padding: const MaterialStatePropertyAll(
        EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      ),
      textStyle: const MaterialStatePropertyAll(
        TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
      ),
      // overlay (ripple) color
      overlayColor: MaterialStateProperty.resolveWith<Color?>((states) {
        if (states.contains(MaterialState.pressed)) return Colors.white24;
        if (states.contains(MaterialState.hovered)) return Colors.white10;
        return null;
      }),
      // animation time for built-in state changes
      animationDuration: const Duration(milliseconds: 180),
      // visual feedback when focused
      side: MaterialStateProperty.resolveWith<BorderSide?>((states) {
        if (states.contains(MaterialState.focused)) {
          return BorderSide(color: Colors.blue.shade800, width: 1.2);
        }
        return null;
      }),
    ),
  );

  static ElevatedButtonThemeData darkElevatedButtonTheme =
      ElevatedButtonThemeData(
    style: ButtonStyle(
      backgroundColor: MaterialStateProperty.resolveWith<Color>((states) {
        if (states.contains(MaterialState.disabled)) {
          return Colors.blueGrey.shade700;
        }
        if (states.contains(MaterialState.pressed)) {
          return Colors.indigo.shade400;
        }
        if (states.contains(MaterialState.hovered)) {
          return Colors.indigo.shade300;
        }
        return const Color(0xFF3B82F6); // a balanced blue for dark mode
      }),
      foregroundColor: const MaterialStatePropertyAll<Color>(Colors.white),
      elevation: MaterialStateProperty.resolveWith<double>((states) {
        if (states.contains(MaterialState.disabled)) return 0;
        if (states.contains(MaterialState.pressed)) return 8;
        if (states.contains(MaterialState.hovered)) return 6;
        return 4;
      }),
      shadowColor: MaterialStatePropertyAll<Color>(Colors.black45),
      shape: MaterialStatePropertyAll<RoundedRectangleBorder>(
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      padding: const MaterialStatePropertyAll(
        EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      ),
      textStyle: const MaterialStatePropertyAll(
        TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
      ),
      overlayColor: MaterialStateProperty.resolveWith<Color?>((states) {
        if (states.contains(MaterialState.pressed)) return Colors.black26;
        if (states.contains(MaterialState.hovered)) return Colors.black12;
        return null;
      }),
      animationDuration: const Duration(milliseconds: 180),
      side: MaterialStateProperty.resolveWith<BorderSide?>((states) {
        if (states.contains(MaterialState.focused)) {
          return BorderSide(color: Colors.indigo.shade100, width: 1.0);
        }
        return null;
      }),
    ),
  );
}
