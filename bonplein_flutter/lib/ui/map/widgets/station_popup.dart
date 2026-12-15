import 'package:bonplein_flutter/domain/models/station_service.dart';
import 'package:bonplein_flutter/ui/core/themes/app_spacing.dart';
import 'package:bonplein_flutter/ui/map/view_models/map_view_model.dart';
import 'package:bonplein_flutter/ui/map/widgets/station_markers.dart';
import 'package:bonplein_flutter/ui/station_details/station_details_screen.dart';
import 'package:bonplein_flutter/utils/format_utils.dart';
import 'package:flutter/material.dart';

/// Petite fiche en bulle au-dessus de la pastille touchée qui ouvre la page
/// de la station
class StationPopup extends StatelessWidget {
  const StationPopup({
    required this.station,
    required this.viewModel,
    required this.ecart,
    super.key,
  });

  static const largeur = 240.0;
  static const hauteur = 120.0;

  final Station station;
  final MapViewModel viewModel;

  /// Espace laissé sous la fiche pour voir le marqueur
  final double ecart;

  @override
  Widget build(BuildContext context) {
    final prix = viewModel.prixDe(station);
    final distance = viewModel.distanceKm(station);
    final temps = viewModel.tempsTrajetMin(station);
    final nom = station.nom.isNotEmpty ? station.nom : station.adresse;
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final secondaire = textTheme.bodyMedium?.copyWith(
      color: scheme.onSurfaceVariant,
    );
    final meta = textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant);

    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Material(
          color: scheme.surfaceContainer,
          elevation: 3,
          borderRadius: BorderRadius.circular(12),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute<void>(
                builder: (_) => StationDetailsScreen(
                  station: station,
                  distanceKm: distance,
                  tempsMin: temps,
                ),
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.sm),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          nom,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.titleMedium,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          station.ville,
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
                  if (prix != null) ...[
                    const SizedBox(width: AppSpacing.xs),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          formaterNombre(prix, 3),
                          style: textTheme.titleLarge?.copyWith(
                            color: tonPrix(
                              context,
                              viewModel.niveauPrix(station),
                            ).color,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                        Text('€/L', style: meta),
                      ],
                    ),
                  ],
                  const SizedBox(width: 4),
                  Icon(
                    Icons.chevron_right,
                    size: 20,
                    color: scheme.onSurfaceVariant,
                  ),
                ],
              ),
            ),
          ),
        ),
        CustomPaint(
          size: const Size(16, 8),
          painter: _PopupArrowPainter(couleur: scheme.surfaceContainer),
        ),
        SizedBox(height: ecart),
      ],
    );
  }
}

/// Petit triangle sous la fiche qui pointe vers la pastille
class _PopupArrowPainter extends CustomPainter {
  const _PopupArrowPainter({required this.couleur});

  final Color couleur;

  @override
  void paint(Canvas canvas, Size size) {
    final pointe = Path()
      ..lineTo(size.width, 0)
      ..lineTo(size.width / 2, size.height)
      ..close();
    canvas.drawPath(pointe, Paint()..color = couleur);
  }

  @override
  bool shouldRepaint(_PopupArrowPainter oldDelegate) =>
      couleur != oldDelegate.couleur;
}
