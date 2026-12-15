import 'package:bonplein_flutter/ui/core/themes/app_spacing.dart';
import 'package:bonplein_flutter/ui/core/themes/price_colors.dart';
import 'package:bonplein_flutter/ui/core/themes/secondary_button_style.dart';
import 'package:bonplein_flutter/ui/map/view_models/map_view_model.dart';
import 'package:bonplein_flutter/ui/map/widgets/station_markers.dart';
import 'package:bonplein_flutter/utils/format_utils.dart';
import 'package:flutter/material.dart';

/// Ouvre la légende et laisse la mention OpenStreetMap visible
class InfoButton extends StatefulWidget {
  const InfoButton({required this.avecPrix, required this.mediane, super.key});

  final bool avecPrix;
  final double? mediane;

  @override
  State<InfoButton> createState() => _InfoButtonState();
}

class _InfoButtonState extends State<InfoButton> {
  bool _ouvert = false;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Align(
      alignment: Alignment.bottomLeft,
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (_ouvert) ...[
              _Legende(avecPrix: widget.avecPrix, mediane: widget.mediane),
              const SizedBox(height: AppSpacing.xs),
            ],
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  style: SecondaryButtonStyle.iconButton(
                    scheme,
                    elevation: SecondaryButtonStyle.elevationCarte,
                  ),
                  tooltip: _ouvert ? 'Fermer la légende' : 'Légende',
                  onPressed: () => setState(() => _ouvert = !_ouvert),
                  icon: Icon(_ouvert ? Icons.close : Icons.info_outline),
                ),
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  color: scheme.surface.withValues(alpha: 0.7),
                  child: Text(
                    '© OpenStreetMap',
                    style: Theme.of(context).textTheme.labelSmall,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Legende extends StatelessWidget {
  const _Legende({required this.avecPrix, required this.mediane});

  // false avec Tous
  final bool avecPrix;
  final double? mediane;

  static final pourcentage = '${(MapViewModel.ecartMediane * 100).round()} %';

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final style = textTheme.bodySmall;
    final note = textTheme.labelSmall?.copyWith(
      color: Theme.of(context).colorScheme.onSurfaceVariant,
    );
    final mediane = this.mediane;

    return Card(
      margin: EdgeInsets.zero,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.xs),
        constraints: const BoxConstraints(maxWidth: 230),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (avecPrix) ...[
              _LigneLegende(
                PriceLevel.bas,
                'Au moins $pourcentage moins cher',
                style,
              ),
              _LigneLegende(PriceLevel.moyen, 'Proche de la médiane', style),
              _LigneLegende(
                PriceLevel.eleve,
                'Au moins $pourcentage plus cher',
                style,
              ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: PriceColors.of(context).dore.container,
                          width: 3,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Flexible(
                      child: Text('La moins chère de la zone', style: style),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 2),
              // Rétrécit plutôt que de passer à la ligne
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  mediane == null
                      ? 'Comparé à la médiane nationale du jour'
                      : 'Médiane nationale du jour : '
                            '${formaterNombre(mediane, 3)} €/L',
                  style: note,
                  maxLines: 1,
                  softWrap: false,
                ),
              ),
            ] else
              _LigneLegende(
                null,
                'Choisissez un carburant pour comparer les prix',
                style,
              ),
          ],
        ),
      ),
    );
  }
}

class _LigneLegende extends StatelessWidget {
  const _LigneLegende(this.niveau, this.texte, this.style);

  final PriceLevel? niveau;
  final String texte;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(
              color: tonPrix(context, niveau).container,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
          Flexible(child: Text(texte, style: style)),
        ],
      ),
    );
  }
}
