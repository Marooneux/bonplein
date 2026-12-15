import 'dart:async';

import 'package:bonplein_flutter/domain/models/station_service.dart';
import 'package:bonplein_flutter/ui/map/view_models/map_view_model.dart';
import 'package:bonplein_flutter/ui/map/widgets/map_buttons.dart';
import 'package:bonplein_flutter/ui/map/widgets/map_legend.dart';
import 'package:bonplein_flutter/ui/map/widgets/station_markers.dart';
import 'package:bonplein_flutter/ui/map/widgets/station_clustering.dart';
import 'package:bonplein_flutter/ui/map/widgets/station_popup.dart';
import 'package:bonplein_flutter/ui/station_details/station_details_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_map_compass/flutter_map_compass.dart';
import 'package:flutter_map_location_marker/flutter_map_location_marker.dart';
import 'package:latlong2/latlong.dart';

const _zoomParDefaut = 13.0;
// Toulouse si pas de GPS
const _centreParDefaut = LatLng(43.604, 1.444);

class StationMap extends StatefulWidget {
  const StationMap({required this.viewModel, this.onLocateUser, super.key});

  final MapViewModel viewModel;
  // Lit le GPS quand le bouton est touché sans position connue
  final Future<void> Function()? onLocateUser;

  @override
  State<StationMap> createState() => _StationMapState();
}

class _StationMapState extends State<StationMap> {
  // Chaque valeur envoyée recentre la carte sur l'utilisateur avec ce zoom
  // ou garde le zoom actuel avec null
  // Broadcast : le calque du point bleu peut se réabonner s'il est recréé
  final _recentrerController = StreamController<double?>.broadcast();
  final _mapController = MapController();
  final _regroupement = StationClustering();
  late final StreamSubscription<void> _reinitialisationSubscription;

  MapViewModel get _viewModel => widget.viewModel;

  @override
  void initState() {
    super.initState();
    _reinitialisationSubscription = _viewModel.reinitialisation.listen(
      (_) => _reinitialiser(),
    );
  }

  @override
  void dispose() {
    unawaited(_reinitialisationSubscription.cancel());
    unawaited(_recentrerController.close());
    _mapController.dispose();
    super.dispose();
  }

  /// Remet la carte comme à l'ouverture avec le nord en haut et centrée
  /// sur l'utilisateur au zoom par défaut
  void _reinitialiser() {
    _mapController.rotate(0);
    if (_viewModel.positionUtilisateur == null) {
      _mapController.move(_centreParDefaut, _zoomParDefaut);
    } else {
      _recentrerController.add(_zoomParDefaut);
    }
  }

  /// Recentre sur l'utilisateur ou lit le GPS si sa position est inconnue
  void _recenter() {
    if (_viewModel.positionUtilisateur != null) {
      _recentrerController.add(_zoomParDefaut);
    } else {
      unawaited(widget.onLocateUser?.call());
    }
  }

  void _envoyerZone(MapCamera camera) {
    final bounds = camera.visibleBounds;
    _viewModel.zoneChangee((
      sud: bounds.south,
      ouest: bounds.west,
      nord: bounds.north,
      est: bounds.east,
    ));
  }

  Marker _marqueurStation(Station station) => Marker(
    point: LatLng(station.latitude, station.longitude),
    width: 36,
    height: 36,
    child: GestureDetector(
      onTap: () => _toucherStation(station),
      child: StationMarker(niveau: _viewModel.niveauPrix(station)),
    ),
  );

  /// Premier toucher : la fiche s'ouvre. Deuxième toucher : la page détail.
  void _toucherStation(Station station) {
    if (_viewModel.selectedStation?.id == station.id) {
      unawaited(_ouvrirDetail(station));
    } else {
      _viewModel.selectStation(station);
    }
  }

  Future<void> _ouvrirDetail(Station station) {
    return Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => StationDetailsScreen(
          station: station,
          distanceKm: _viewModel.distanceKm(station),
          tempsMin: _viewModel.tempsTrajetMin(station),
        ),
      ),
    );
  }

  Marker _marqueurMoinsChere(Station station) => Marker(
    point: LatLng(station.latitude, station.longitude),
    width: CheapestStationMarker.taille,
    height: CheapestStationMarker.taille,
    child: GestureDetector(
      onTap: () => _toucherStation(station),
      child: CheapestStationMarker(niveau: _viewModel.niveauPrix(station)),
    ),
  );

  Marker _marqueurBulle(List<Station> groupe) {
    final points = [for (final s in groupe) LatLng(s.latitude, s.longitude)];
    final centre = LatLng(
      points.map((p) => p.latitude).reduce((a, b) => a + b) / points.length,
      points.map((p) => p.longitude).reduce((a, b) => a + b) / points.length,
    );
    return Marker(
      point: centre,
      width: 40,
      height: 40,
      child: GestureDetector(
        // Zoome sur les stations de la bulle
        onTap: () => _mapController.fitCamera(
          CameraFit.coordinates(
            coordinates: points,
            padding: const EdgeInsets.all(48),
          ),
        ),
        child: ClusterBubble(
          nombre: groupe.length,
          niveau: _viewModel.niveauMoinsChere(groupe),
        ),
      ),
    );
  }

  Widget _coucheStations() {
    final moinsChere = _viewModel.moinsChere(_viewModel.stations);
    // La moins chère est affichée à part pour ne pas être cachée par une bulle
    final autres = moinsChere == null
        ? _viewModel.stations
        : _viewModel.stations.where((s) => s != moinsChere).toList();
    // Reconstruit quand la carte bouge
    return Builder(
      builder: (context) {
        final groupes = _regroupement.grouper(autres, MapCamera.of(context));
        return MarkerLayer(
          // Restent droites quand la carte tourne
          rotate: true,
          markers: [
            for (final groupe in groupes)
              if (groupe.length >= StationClustering.stationsMinParBulle)
                _marqueurBulle(groupe)
              else
                for (final station in groupe) _marqueurStation(station),
            // En dernier pour passer au-dessus des autres
            if (moinsChere != null) _marqueurMoinsChere(moinsChere),
          ],
        );
      },
    );
  }

  Widget _coucheFiche() {
    final selected = _viewModel.selectedStation;
    // Moitié du marqueur plus un petit écart
    final ecart =
        selected != null &&
            selected == _viewModel.moinsChere(_viewModel.stations)
        ? CheapestStationMarker.taille / 2 + 2
        : 20.0;
    return MarkerLayer(
      rotate: true,
      markers: [
        if (selected != null)
          Marker(
            point: LatLng(selected.latitude, selected.longitude),
            width: StationPopup.largeur,
            height: StationPopup.hauteur + ecart,
            // La pointe de la fiche juste au-dessus du marqueur
            alignment: Alignment.topCenter,
            child: StationPopup(
              station: selected,
              viewModel: _viewModel,
              ecart: ecart,
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 500,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: FlutterMap(
          mapController: _mapController,
          options: MapOptions(
            initialCenter: _centreParDefaut,
            initialZoom: _zoomParDefaut,
            // Toucher la carte à côté d'une pastille ferme la fiche
            onTap: (_, _) => _viewModel.selectStation(null),
            onMapReady: () => _envoyerZone(_mapController.camera),
            onPositionChanged: (camera, _) => _envoyerZone(camera),
          ),
          children: [
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'com.bonplein.bonplein_flutter',
            ),
            ListenableBuilder(
              listenable: _viewModel,
              builder: (context, _) => _coucheStations(),
            ),
            // Affichée seulement une fois la position lue par LocationService :
            // sinon les deux demandent l'autorisation en même temps, Geolocator
            // refuse la seconde et le point bleu ne s'affiche jamais
            ListenableBuilder(
              listenable: _viewModel,
              builder: (context, _) => _viewModel.positionUtilisateur == null
                  ? const SizedBox.shrink()
                  : CurrentLocationLayer(
                      alignPositionStream: _recentrerController.stream,
                      alignPositionOnUpdate: AlignOnUpdate.once,
                    ),
            ),
            // La fiche passe au-dessus des pastilles et du point bleu
            ListenableBuilder(
              listenable: _viewModel,
              builder: (context, _) => _coucheFiche(),
            ),
            // En dernier pour rester au-dessus des marqueurs
            ListenableBuilder(
              listenable: _viewModel,
              builder: (context, _) => InfoButton(
                avecPrix: _viewModel.carburantUnique != null,
                mediane: _viewModel.medianeDuJour,
              ),
            ),
            const MapCompass(icon: CompassIcon()),
            RecenterButton(onPressed: _recenter),
          ],
        ),
      ),
    );
  }
}