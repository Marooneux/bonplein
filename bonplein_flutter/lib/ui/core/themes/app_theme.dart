import 'package:bonplein_flutter/ui/core/themes/price_colors.dart';
import 'package:flutter/material.dart';

/// Thème Material 3 de l'application, généré à partir d'une seule couleur.
///
/// Les écrans lisent leurs couleurs dans `Theme.of(context).colorScheme` et
/// leurs styles de texte dans `Theme.of(context).textTheme`.
abstract final class AppTheme {
  static const seed = Color(0xFF22C55E);

  static final ThemeData light = _build(Brightness.light);
  static final ThemeData dark = _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    return ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: seed,
        brightness: brightness,
        // Garde le vert de la marque (primaryContainer = seed)
        dynamicSchemeVariant: DynamicSchemeVariant.fidelity,
      ),
      extensions: [PriceColors.fromBrightness(brightness)],
    );
  }
}
