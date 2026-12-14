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
    this.onTap,
  });
  final String ville;
  final String adresse;
  // Null quand la station n'a pas ce prix ou que la position est inconnue
  final double? prix;
  final double? distance;
  final int? temps;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final distance = this.distance;
    final temps = this.temps;
    final prix = this.prix;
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
                      Text(
                        '${formaterNombre(distance, 1)} km · $temps min',
                        style: meta,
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
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
