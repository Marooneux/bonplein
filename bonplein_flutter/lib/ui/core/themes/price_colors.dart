import 'package:bonplein_flutter/ui/core/themes/app_theme.dart';
import 'package:flutter/material.dart';

/// Tons Material 3 d'un niveau de prix.
@immutable
class PriceTone {
  const PriceTone({
    required this.color,
    required this.container,
    required this.onContainer,
  });

  /// Tons générés à partir de [seed], comme le thème de l'application.
  factory PriceTone.fromSeed(Color seed, Brightness brightness) {
    final scheme = ColorScheme.fromSeed(
      seedColor: seed,
      brightness: brightness,
      dynamicSchemeVariant: DynamicSchemeVariant.fidelity,
    );
    return PriceTone(
      color: scheme.primary,
      container: scheme.primaryContainer,
      onContainer: scheme.onPrimaryContainer,
    );
  }

  /// Texte ou icône posé sur une surface (prix d'une fiche)
  final Color color;

  /// Fond d'une pastille de la carte
  final Color container;

  /// Texte ou icône posé sur [container]
  final Color onContainer;
}

/// Couleurs des prix bas, moyens et élevés.
///
/// Material 3 n'a pas de rôle « orange » : ce sont des couleurs
/// personnalisées, générées en tons M3 pour suivre le mode clair ou sombre.
@immutable
class PriceColors extends ThemeExtension<PriceColors> {
  const PriceColors({
    required this.bas,
    required this.moyen,
    required this.eleve,
    required this.dore,
  });

  factory PriceColors.fromBrightness(Brightness brightness) => PriceColors(
    bas: PriceTone.fromSeed(AppTheme.seed, brightness),
    moyen: PriceTone.fromSeed(const Color(0xFFF97316), brightness),
    eleve: PriceTone.fromSeed(const Color(0xFFEF4444), brightness),
    dore: PriceTone.fromSeed(const Color(0xFFFACC15), brightness),
  );

  final PriceTone bas;
  final PriceTone moyen;
  final PriceTone eleve;

  /// Contour de la station la moins chère
  final PriceTone dore;

  /// Couleurs du thème courant ; générées à la volée si le thème n'en a pas
  /// (par exemple un MaterialApp de test sans [AppTheme]).
  static PriceColors of(BuildContext context) {
    final theme = Theme.of(context);
    return theme.extension<PriceColors>() ??
        PriceColors.fromBrightness(theme.brightness);
  }

  @override
  PriceColors copyWith({
    PriceTone? bas,
    PriceTone? moyen,
    PriceTone? eleve,
    PriceTone? dore,
  }) {
    return PriceColors(
      bas: bas ?? this.bas,
      moyen: moyen ?? this.moyen,
      eleve: eleve ?? this.eleve,
      dore: dore ?? this.dore,
    );
  }

  @override
  PriceColors lerp(covariant PriceColors? other, double t) {
    if (other == null) return this;
    return t < 0.5 ? this : other;
  }
}
