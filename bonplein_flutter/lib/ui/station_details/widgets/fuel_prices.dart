import 'package:bonplein_flutter/domain/models/carburant.dart';
import 'package:bonplein_flutter/domain/models/type_carburant.dart';
import 'package:flutter/material.dart';

/// Affiche les prix et la disponibilité des carburants d'une station.
class FuelPrices extends StatelessWidget {
  const FuelPrices({required this.disponibles, super.key});

  final List<Carburant> disponibles;

  // Renvoie le prix formaté du carburant, ou null s'il est indisponible.
  String? _prixDe(TypeCarburant type) {
    for (final c in disponibles) {
      if (c.type == type) {
        return '${c.prix.toStringAsFixed(3).replaceAll('.', ',')} €/L';
      }
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    // Un prix à null signifie que le carburant est indisponible.
    final carburants = [
      ('SP95', _prixDe(TypeCarburant.sp95)),
      ('SP95-E10', _prixDe(TypeCarburant.e10)),
      ('SP98', _prixDe(TypeCarburant.sp98)),
      ('Gazole', _prixDe(TypeCarburant.gazole)),
      ('E85', _prixDe(TypeCarburant.e85)),
      ('GPL-c', _prixDe(TypeCarburant.gplc)),
    ];

    return Card.outlined(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Prix des carburants', style: textTheme.titleMedium),
            const SizedBox(height: 12),
            const Divider(),
            const SizedBox(height: 8),

            // Affiche chaque carburant avec son prix ou son statut.
            for (final (nom, prix) in carburants)
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      nom,
                      style: textTheme.bodyLarge?.copyWith(
                        color: prix != null
                            ? scheme.onSurface
                            : scheme.onSurfaceVariant,
                      ),
                    ),
                    Text(
                      prix ?? 'Indisponible',
                      style: textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                        fontFeatures: const [FontFeature.tabularFigures()],
                        color: prix != null
                            ? scheme.onSurface
                            : scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
