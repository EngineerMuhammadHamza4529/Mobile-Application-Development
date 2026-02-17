import 'package:flutter/material.dart';

class TChipTheme {
  TChipTheme._();

  static ChipThemeData lightChipTheme = ChipThemeData(
    backgroundColor: Colors.grey.shade200,
    disabledColor: Colors.grey.shade300.withOpacity(0.5),
    selectedColor: Colors.blue.shade600,
    secondarySelectedColor: Colors.blue.shade400,
    labelStyle: const TextStyle(
        color: Colors.black, fontWeight: FontWeight.w500, fontSize: 14),
    secondaryLabelStyle: const TextStyle(
        color: Colors.white, fontWeight: FontWeight.w500, fontSize: 14),
    checkmarkColor: Colors.white,
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    elevation: 2,
    shadowColor: Colors.black26,
    pressElevation: 6,
  );

  static ChipThemeData darkChipTheme = ChipThemeData(
    backgroundColor: Colors.grey.shade800,
    disabledColor: Colors.grey.shade700,
    selectedColor: Colors.indigo.shade400,
    secondarySelectedColor: Colors.indigo.shade300,
    labelStyle: const TextStyle(
        color: Colors.white, fontWeight: FontWeight.w500, fontSize: 14),
    secondaryLabelStyle: const TextStyle(
        color: Colors.black, fontWeight: FontWeight.w500, fontSize: 14),
    checkmarkColor: Colors.black,
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    elevation: 2,
    shadowColor: Colors.black45,
    pressElevation: 6,
  );
}
