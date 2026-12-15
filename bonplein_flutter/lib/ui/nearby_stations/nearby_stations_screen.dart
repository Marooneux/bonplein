import 'package:bonplein_flutter/ui/core/themes/app_spacing.dart';
import 'package:bonplein_flutter/ui/core/themes/secondary_button_style.dart';
import 'package:bonplein_flutter/ui/core/widgets/fuel_filter.dart';
import 'package:bonplein_flutter/ui/map/view_models/search_view_model.dart';
import 'package:bonplein_flutter/ui/map/widgets/address_search_bar.dart';
import 'package:bonplein_flutter/ui/nearby_stations/widgets/filters_sheet.dart';
import 'package:bonplein_flutter/ui/nearby_stations/widgets/sort_sheet.dart';
import 'package:bonplein_flutter/ui/nearby_stations/widgets/station_list.dart';
import 'package:flutter/material.dart';

/// Liste des stations les plus proches de l'adresse choisie dans la barre de
/// recherche. Les stations sont chargées par [SearchViewModel.selectSuggestion].
///
/// En haut, une ligne fixe : la même barre de recherche que sur la carte
/// (une nouvelle adresse recharge la liste sur place), le tri et les filtres.
class NearbyStationsScreen extends StatelessWidget {
  const NearbyStationsScreen({required this.viewModel, super.key});

  final SearchViewModel viewModel;

  /// Hauteur de la barre de recherche Material 3, pour centrer les boutons
  static const _hauteurBarre = 56.0;

  @override
  Widget build(BuildContext context) {
    final styleBouton = SecondaryButtonStyle.iconButton(
      Theme.of(context).colorScheme,
    );
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.sm,
                AppSpacing.xs,
                AppSpacing.xs,
                AppSpacing.xs,
              ),
              child: Row(
                // Les suggestions s'ouvrent sous la barre, les boutons
                // restent à sa hauteur
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: AddressSearchBar(
                      viewModel: viewModel,
                      hintText: 'Rechercher une adresse',
                      texteInitial: viewModel.positionLabel,
                      ouvreLaListe: false,
                      padding: EdgeInsets.zero,
                      leading: IconButton(
                        tooltip: 'Retour',
                        icon: const Icon(Icons.arrow_back),
                        onPressed: () => Navigator.of(context).maybePop(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                  // Center garde les boutons ronds à la hauteur de la barre
                  SizedBox(
                    height: _hauteurBarre,
                    child: Center(
                      child: IconButton(
                        style: styleBouton,
                        tooltip: 'Trier',
                        icon: const Icon(Icons.swap_vert),
                        onPressed: () => showSortSheet(context, viewModel),
                      ),
                    ),
                  ),
                  SizedBox(
                    height: _hauteurBarre,
                    child: Center(
                      child: IconButton(
                        style: styleBouton,
                        tooltip: 'Filtres',
                        icon: const Icon(Icons.tune),
                        onPressed: () => showFiltersSheet(context, viewModel),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListenableBuilder(
                listenable: viewModel,
                builder: (context, _) => Column(
                  children: [
                    _resume(context),
                    Expanded(child: _buildBody()),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// « 12 stations · SP95 · Moins chères d'abord »
  Widget _resume(BuildContext context) {
    if (viewModel.isLoading || viewModel.errorMessage != null) {
      return const SizedBox.shrink();
    }
    final nombre = viewModel.stations.length;
    final stations = nombre > 1 ? 'stations' : 'station';
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          '$nombre $stations · ${viewModel.carburant.libelle} · '
          '${viewModel.tri.resume}',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }

  Widget _buildBody() {
    if (viewModel.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    final erreur = viewModel.errorMessage;
    if (erreur != null) {
      return Center(child: Text(erreur));
    }
    return StationList(
      stations: viewModel.stations,
      viewModel: viewModel,
      emptyMessage: viewModel.services.isEmpty
          ? 'Essayez une autre adresse.'
          : 'Essayez avec moins de services.',
    );
  }
}
