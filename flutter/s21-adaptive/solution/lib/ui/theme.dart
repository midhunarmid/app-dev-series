import 'package:flutter/material.dart';

/// Brand tokens Material doesn't have a role for (session 21, "ThemeExtension").
@immutable
class BrandColors extends ThemeExtension<BrandColors> {
  const BrandColors({required this.favourite, required this.success});
  final Color favourite;
  final Color success;

  @override
  BrandColors copyWith({Color? favourite, Color? success}) =>
      BrandColors(favourite: favourite ?? this.favourite, success: success ?? this.success);

  @override
  BrandColors lerp(BrandColors? other, double t) => BrandColors(
        favourite: Color.lerp(favourite, other?.favourite, t)!,
        success: Color.lerp(success, other?.success, t)!,
      );
}

/// One seed colour gives an accessible light and dark scheme.
ThemeData buildTheme(Brightness brightness) {
  final scheme = ColorScheme.fromSeed(seedColor: const Color(0xFFFF5A1F), brightness: brightness);
  return ThemeData(
    colorScheme: scheme,
    extensions: [
      brightness == Brightness.light
          ? const BrandColors(favourite: Color(0xFFD81B60), success: Color(0xFF1F8A70))
          : const BrandColors(favourite: Color(0xFFF48FB1), success: Color(0xFF6FD3B5)),
    ],
  );
}
