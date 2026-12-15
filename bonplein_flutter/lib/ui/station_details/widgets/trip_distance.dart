import 'package:flutter/material.dart';

/// Distance et temps de trajet en voiture jusqu'à la station
class TripDistance extends StatelessWidget {
  const TripDistance({
    required this.distanceKm,
    required this.tempsMin,
    super.key,
  });

  final double? distanceKm;
  final int? tempsMin;

  @override
  Widget build(BuildContext context) {
    final distanceKm = this.distanceKm;

    return Card.outlined(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Expanded(
              child: _Mesure(
                valeur: distanceKm == null ? '–' : '${_virgule(distanceKm)} km',
                libelle: 'Distance',
              ),
            ),
            const SizedBox(height: 45, child: VerticalDivider()),
            Expanded(
              child: _Mesure(
                valeur: tempsMin == null ? '–' : '$tempsMin min',
                libelle: 'Trajet en voiture',
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 3.4 -> "3,4"
String _virgule(double km) => km.toStringAsFixed(1).replaceAll('.', ',');

class _Mesure extends StatelessWidget {
  const _Mesure({required this.valeur, required this.libelle});

  final String valeur;
  final String libelle;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Column(
      children: [
        Text(
          valeur,
          style: textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
            color: scheme.primary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          libelle,
          style: textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
        ),
      ],
    );
  }
}
