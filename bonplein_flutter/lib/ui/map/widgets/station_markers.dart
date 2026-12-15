import 'package:bonplein_flutter/ui/core/themes/price_colors.dart';
import 'package:bonplein_flutter/ui/map/view_models/map_view_model.dart';
import 'package:flutter/material.dart';

/// Tons du thème pour un niveau de prix, ou gris quand il n'y a pas de prix
PriceTone tonPrix(BuildContext context, PriceLevel? niveau) {
  final prix = PriceColors.of(context);
  return switch (niveau) {
    PriceLevel.bas => prix.bas,
    PriceLevel.moyen => prix.moyen,
    PriceLevel.eleve => prix.eleve,
    null => _sansPrix(Theme.of(context).colorScheme),
  };
}

PriceTone _sansPrix(ColorScheme scheme) => PriceTone(
  color: scheme.onSurfaceVariant,
  container: scheme.outline,
  onContainer: scheme.surface,
);

/// Pastille ronde colorée selon le prix, posée sur la carte
class _Pastille extends StatelessWidget {
  const _Pastille({required this.ton, required this.child});

  final PriceTone ton;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: ton.container,
      elevation: 2,
      shape: CircleBorder(
        side: BorderSide(
          color: Theme.of(context).colorScheme.surface,
          width: 2,
        ),
      ),
      child: Center(child: child),
    );
  }
}

/// Pastille ronde avec une pompe centrée sur la station et colorée selon
/// son prix
class StationMarker extends StatelessWidget {
  const StationMarker({required this.niveau, this.tailleIcone = 20, super.key});

  final PriceLevel? niveau;
  final double tailleIcone;

  @override
  Widget build(BuildContext context) {
    final ton = tonPrix(context, niveau);
    return _Pastille(
      ton: ton,
      child: Icon(
        Icons.local_gas_station,
        color: ton.onContainer,
        size: tailleIcone,
      ),
    );
  }
}

/// Grande pastille avec un contour doré pour la station la moins chère de la
/// zone affichée
class CheapestStationMarker extends StatelessWidget {
  const CheapestStationMarker({required this.niveau, super.key});

  static const taille = 60.0;

  final PriceLevel? niveau;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: PriceColors.of(context).dore.container,
      elevation: 2,
      shape: const CircleBorder(),
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: StationMarker(niveau: niveau, tailleIcone: 28),
      ),
    );
  }
}

/// Regroupe des pastilles proches avec la couleur de la moins chère
class ClusterBubble extends StatelessWidget {
  const ClusterBubble({required this.nombre, required this.niveau, super.key});

  final int nombre;
  final PriceLevel? niveau;

  @override
  Widget build(BuildContext context) {
    final ton = tonPrix(context, niveau);
    return _Pastille(
      ton: ton,
      child: Text(
        '$nombre',
        style: Theme.of(context).textTheme.labelLarge?.copyWith(
          color: ton.onContainer,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
