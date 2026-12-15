import 'package:flutter/material.dart';

/// Boutons d'icône secondaires (tri, filtres, boussole, recentrer, légende).
///
/// Ils prennent le fond de la barre de recherche (surfaceContainerHigh dans
/// Material 3) et non la couleur principale, gardée pour les actions les
/// plus importantes.
abstract final class SecondaryButtonStyle {
  static Color fond(ColorScheme scheme) => scheme.surfaceContainerHigh;

  static Color icone(ColorScheme scheme) => scheme.onSurfaceVariant;

  /// Élévation par défaut de la SearchBar Material 3, pour les boutons
  /// placés à côté d'elle
  static const double elevationBarre = 6;

  /// Élévation des boutons posés sur la carte, pour qu'ils s'en détachent
  static const double elevationCarte = 3;

  /// Style d'un IconButton rond, avec une ombre si [elevation] > 0
  static ButtonStyle iconButton(ColorScheme scheme, {double elevation = 0}) {
    return IconButton.styleFrom(
      backgroundColor: fond(scheme),
      foregroundColor: icone(scheme),
      elevation: elevation,
      shadowColor: scheme.shadow,
      shape: const CircleBorder(),
    );
  }
}
