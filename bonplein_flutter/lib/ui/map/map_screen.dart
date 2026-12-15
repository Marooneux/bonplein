import 'dart:async';

import 'package:bonplein_flutter/data/repositories/station_service_repository.dart';
import 'package:bonplein_flutter/data/services/geocoding_service.dart';
import 'package:bonplein_flutter/data/services/location_service.dart';
import 'package:bonplein_flutter/ui/map/view_models/map_view_model.dart';
import 'package:bonplein_flutter/ui/map/view_models/search_view_model.dart';
import 'package:bonplein_flutter/ui/map/widgets/station_map.dart';
import 'package:bonplein_flutter/ui/map/widgets/address_search_bar.dart';
import 'package:bonplein_flutter/ui/map/widgets/location_problem_snack_bar.dart';
import 'package:bonplein_flutter/ui/core/themes/app_spacing.dart';
import 'package:bonplein_flutter/ui/core/widgets/fuel_filter.dart';
import 'package:flutter/material.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({
    required this.stationRepository,
    required this.geocoding,
    required this.location,
    super.key,
  });

  final StationServiceRepository stationRepository;
  final GeocodingService geocoding;
  final LocationService location;

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  late final _searchViewModel = SearchViewModel(
    repository: widget.stationRepository,
    geocoding: widget.geocoding,
    location: widget.location,
  );
  late final _mapViewModel = MapViewModel(
    repository: widget.stationRepository,
  );

  @override
  void initState() {
    super.initState();
    unawaited(_chargerPosition());
  }

  /// Lit le GPS et renvoie false s'il est inaccessible
  Future<bool> _chargerPosition() async {
    final position = await _searchViewModel.loadUserPosition();
    if (!mounted || position == null) return false;
    _mapViewModel.positionUtilisateur = position;
    return true;
  }

  /// Bouton de la carte quand la position n'est pas encore connue
  Future<void> _locateUser() async {
    final trouvee = await _chargerPosition();
    if (!trouvee && mounted) showLocationProblem(context, _searchViewModel);
  }

  @override
  void dispose() {
    _searchViewModel.dispose();
    _mapViewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        children: [
          const SizedBox(height: AppSpacing.xs),
          AddressSearchBar(
            viewModel: _searchViewModel,
            hintText: 'Rechercher une adresse',
            onRetour: () => unawaited(_mapViewModel.reinitialiser()),
          ),
          FuelFilter(
            onChanged: (carburants) {
              unawaited(_mapViewModel.selectCarburants(carburants));
              // La liste n'affiche qu'un carburant : elle s'ouvrira avec
              // celui de la carte s'il est seul coché
              if (carburants.length == 1) {
                unawaited(_searchViewModel.selectFuel(carburants.first));
              }
            },
          ),
          const SizedBox(height: AppSpacing.xs),
          Expanded(
            child: StationMap(
              viewModel: _mapViewModel,
              onLocateUser: _locateUser,
            ),
          ),
        ],
      ),
    );
  }
}
