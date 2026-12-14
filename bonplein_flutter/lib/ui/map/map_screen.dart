import 'dart:async';

import 'package:bonplein_flutter/data/repositories/station_service_repository.dart';
import 'package:bonplein_flutter/ui/map/view_models/map_view_model.dart';
import 'package:bonplein_flutter/ui/map/view_models/search_view_model.dart';
import 'package:bonplein_flutter/ui/map/widgets/station_map.dart';
import 'package:bonplein_flutter/ui/map/widgets/address_search_bar.dart';
import 'package:bonplein_flutter/ui/core/themes/app_spacing.dart';
import 'package:bonplein_flutter/ui/core/widgets/fuel_filter.dart';
import 'package:flutter/material.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final _repository = StationServiceRepository();
  late final _searchViewModel = SearchViewModel(repository: _repository);
  late final _mapViewModel = MapViewModel(repository: _repository);

  @override
  void initState() {
    super.initState();
    unawaited(_chargerPosition());
  }

  Future<void> _chargerPosition() async {
    final position = await _searchViewModel.loadUserPosition();
    if (mounted) _mapViewModel.positionUtilisateur = position;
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
            onFuelSelected: (bouton) {
              unawaited(_mapViewModel.selectFiltre(bouton));
              // La liste s'ouvrira avec le carburant choisi sur la carte
              if (bouton != null)
                unawaited(_searchViewModel.selectFuel(bouton));
            },
          ),
          const SizedBox(height: AppSpacing.xs),
          Expanded(child: StationMap(viewModel: _mapViewModel)),
        ],
      ),
    );
  }
}
