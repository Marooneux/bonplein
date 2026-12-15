import 'package:bonplein_flutter/ui/core/themes/app_spacing.dart';
import 'package:bonplein_flutter/utils/format_utils.dart';
import 'package:flutter/material.dart';

class StationCard extends StatelessWidget {
  const StationCard({
    required this.ville,
    required this.adresse,
    required this.prix,
    required this.distance,
    required this.temps,
    super.key,
    this.ecartAuMoinsCher,
    this.moinsChere = false,
    this.plusProche = false,
    this.onTap,
  });

  /// En dessous de cet écart en euros deux prix sont égaux
  static const epsilon = 0.0005;

  final String ville;
  final String adresse;
  // Null quand la station n'a pas ce prix ou que la position est inconnue
  final double? prix;
  final double? distance;
  final int? temps;

  /// Écart en euros avec la station la moins chère de la liste
  final double? ecartAuMoinsCher;
  final bool moinsChere;
  final bool plusProche;
  final VoidCallback? onTap;

  /// « Meilleur prix » pour la moins chère, sinon « +0,07 € »
  static String texteEcart(double ecart) {
    if (ecart.abs() < epsilon) return 'Meilleur prix';
    // Deux décimales suffisent sauf pour un écart de moins d'un centime
    final decimales = ecart < 0.005 ? 3 : 2;
    return '+${formaterNombre(ecart, decimales)} €';
  }

  @override
  Widget build(BuildContext context) {
    final distance = this.distance;
    final temps = this.temps;
    final prix = this.prix;
    final ecart = ecartAuMoinsCher;
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final secondaire = textTheme.bodyMedium?.copyWith(
      color: scheme.onSurfaceVariant,
    );
    final meta = textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant);

    return Card(
      clipBehavior: Clip.antiAlias,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.sm),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (moinsChere || plusProche) ...[
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        children: [
                          if (moinsChere) const _Badge('Le moins cher'),
                          if (plusProche) const _Badge('Le plus proche'),
                        ],
                      ),
                      const SizedBox(height: 6),
                    ],
                    Text(
                      adresse,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.titleMedium,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      ville,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: secondaire,
                    ),
                    if (distance != null && temps != null) ...[
                      const SizedBox(height: AppSpacing.xs),
                      Row(
                        children: [
                          Icon(
                            Icons.near_me_outlined,
                            size: 14,
                            color: scheme.onSurfaceVariant,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${formaterNombre(distance, 1)} km',
                            style: meta,
                          ),
                          const SizedBox(width: 12),
                          Icon(
                            Icons.schedule,
                            size: 14,
                            color: scheme.onSurfaceVariant,
                          ),
                          const SizedBox(width: 4),
                          Text('$temps min', style: meta),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    prix == null ? '–' : formaterNombre(prix, 3),
                    style: textTheme.titleLarge?.copyWith(
                      color: scheme.primary,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  Text('€/L', style: meta),
                  if (prix != null && ecart != null) ...[
                    const SizedBox(height: 2),
                    Text(texteEcart(ecart), style: meta),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Petite étiquette sobre en haut de la carte
class _Badge extends StatelessWidget {
  const _Badge(this.texte);

  final String texte;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        border: Border.all(color: scheme.outlineVariant),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        texte,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: scheme.onSurfaceVariant,
        ),
      ),
    );
  }
}
