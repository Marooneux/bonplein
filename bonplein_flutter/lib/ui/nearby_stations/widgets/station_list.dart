import 'package:bonplein_flutter/domain/models/station_service.dart';
import 'package:bonplein_flutter/ui/core/themes/app_spacing.dart';
import 'package:bonplein_flutter/ui/map/view_models/search_view_model.dart';
import 'package:bonplein_flutter/ui/nearby_stations/widgets/station_card.dart';
import 'package:bonplein_flutter/ui/station_details/station_details_screen.dart';
import 'package:flutter/material.dart';

class StationList extends StatelessWidget {
  const StationList({
    required this.stations,
    required this.viewModel,
    super.key,
    this.emptyMessage = 'Essayez une autre adresse.',
  });
  final List<Station> stations;
  final SearchViewModel viewModel;
  final String emptyMessage;

  @override
  Widget build(BuildContext context) {
    if (stations.isEmpty) {
      final scheme = Theme.of(context).colorScheme;
      final textTheme = Theme.of(context).textTheme;
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.local_gas_station, size: 48, color: scheme.outline),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Aucune station disponible',
                style: textTheme.headlineSmall,
              ),
              const SizedBox(height: 4),
              Text(
                emptyMessage,
                textAlign: TextAlign.center,
                style: textTheme.bodyLarge?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      );
    }
    final plusProche = viewModel.stationLaPlusProche;
    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      itemCount: stations.length,
      itemBuilder: (context, index) {
        final s = stations[index];
        final ecart = viewModel.ecartAuMoinsCher(s);
        return StationCard(
          ville: s.ville,
          adresse: s.adresse,
          prix: viewModel.prixDe(s),
          ecartAuMoinsCher: ecart,
          // Plusieurs stations peuvent avoir le même prix le plus bas
          moinsChere: ecart != null && ecart.abs() < StationCard.epsilon,
          plusProche: identical(s, plusProche),
          distance: viewModel.distanceKm(s),
          temps: viewModel.tempsTrajetMin(s),
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute<void>(
              builder: (_) => StationDetailsScreen(
                station: s,
                distanceKm: viewModel.distanceKm(s),
                tempsMin: viewModel.tempsTrajetMin(s),
              ),
            ),
          ),
        );
      },
    );
  }
}
