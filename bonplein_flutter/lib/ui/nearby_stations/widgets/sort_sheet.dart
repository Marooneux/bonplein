import 'dart:async';

import 'package:bonplein_flutter/ui/core/themes/app_spacing.dart';
import 'package:bonplein_flutter/ui/map/view_models/search_view_model.dart';
import 'package:flutter/material.dart';

/// Textes de chaque tri de la liste
extension LibelleTri on TriStations {
  /// Texte de l'option dans la feuille « Trier par »
  String get libelle => switch (this) {
    TriStations.prixCroissant => 'Prix croissant',
    TriStations.prixDecroissant => 'Prix décroissant',
    TriStations.distanceCroissante => 'Distance croissante',
    TriStations.distanceDecroissante => 'Distance décroissante',
  };

  /// Texte court de la ligne de résumé au-dessus de la liste
  String get resume => switch (this) {
    TriStations.prixCroissant => "Moins chères d'abord",
    TriStations.prixDecroissant => "Plus chères d'abord",
    TriStations.distanceCroissante => "Plus proches d'abord",
    TriStations.distanceDecroissante => "Plus éloignées d'abord",
  };
}

/// Ouvre la feuille « Trier par ». Choisir une option trie la liste et
/// ferme la feuille.
Future<void> showSortSheet(BuildContext context, SearchViewModel viewModel) {
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (context) => SortSheet(viewModel: viewModel),
  );
}

class SortSheet extends StatelessWidget {
  const SortSheet({required this.viewModel, super.key});

  final SearchViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.sm),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              child: Text(
                'Trier par',
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            RadioGroup<TriStations>(
              groupValue: viewModel.tri,
              onChanged: (tri) {
                if (tri == null) return;
                unawaited(viewModel.setTri(tri));
                Navigator.of(context).pop();
              },
              child: Column(
                children: [
                  for (final tri in TriStations.values)
                    RadioListTile<TriStations>(
                      value: tri,
                      title: Text(tri.libelle),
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
