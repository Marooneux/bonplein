import 'dart:async';

import 'package:bonplein_flutter/ui/core/themes/app_spacing.dart';
import 'package:bonplein_flutter/ui/core/widgets/fuel_filter.dart';
import 'package:bonplein_flutter/ui/map/view_models/search_view_model.dart';
import 'package:flutter/material.dart';

/// Texte du bouton de chaque service dans les filtres
extension LibelleService on ServiceStation {
  String get libelle => switch (this) {
    ServiceStation.boutique => 'Boutique',
    ServiceStation.toilettes => 'Toilettes',
    ServiceStation.lavage => 'Lavage',
    ServiceStation.gonflage => 'Gonflage',
    ServiceStation.dab => 'DAB',
    ServiceStation.automate => 'Automate CB 24/24',
  };
}

/// Ouvre la feuille « Filtres » de la liste des stations
Future<void> showFiltersSheet(
  BuildContext context,
  SearchViewModel viewModel,
) {
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (context) => FiltersSheet(viewModel: viewModel),
  );
}

/// Choix du carburant (un seul, chaque carte n'affiche qu'un prix) et des
/// services que les stations doivent toutes proposer
class FiltersSheet extends StatelessWidget {
  const FiltersSheet({required this.viewModel, super.key});

  final SearchViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) {
        final nombre = viewModel.stations.length;
        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              0,
              AppSpacing.md,
              AppSpacing.sm,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text('Filtres', style: textTheme.titleLarge),
                    ),
                    TextButton(
                      onPressed: () =>
                          unawaited(viewModel.reinitialiserFiltres()),
                      child: const Text('Réinitialiser'),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                Text('Carburant', style: textTheme.titleSmall),
                const SizedBox(height: AppSpacing.xs),
                Wrap(
                  spacing: AppSpacing.xs,
                  runSpacing: AppSpacing.xs,
                  children: [
                    for (final carburant in LibelleCarburant.ordre)
                      FilterChip(
                        label: Text(carburant.libelle),
                        selected: viewModel.carburant == carburant,
                        onSelected: (_) =>
                            unawaited(viewModel.selectFuel(carburant)),
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                Text('Services', style: textTheme.titleSmall),
                const SizedBox(height: AppSpacing.xs),
                Wrap(
                  spacing: AppSpacing.xs,
                  runSpacing: AppSpacing.xs,
                  children: [
                    for (final service in ServiceStation.values)
                      FilterChip(
                        label: Text(service.libelle),
                        selected: viewModel.services.contains(service),
                        onSelected: (_) => viewModel.toggleService(service),
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text(
                      'Afficher $nombre ${nombre > 1 ? 'stations' : 'station'}',
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
