import 'dart:async';

import 'package:bonplein_flutter/data/repositories/station_service_repository.dart';
import 'package:bonplein_flutter/data/services/geocoding_service.dart';
import 'package:bonplein_flutter/data/services/location_service.dart';
import 'package:bonplein_flutter/domain/models/address_suggestion.dart';
import 'package:bonplein_flutter/domain/models/coordonnees.dart';
import 'package:bonplein_flutter/domain/models/location_problem.dart';
import 'package:bonplein_flutter/domain/models/service_station.dart';
import 'package:bonplein_flutter/domain/models/station_service.dart';
import 'package:bonplein_flutter/domain/models/type_carburant.dart';
import 'package:bonplein_flutter/utils/math_utils.dart';
import 'package:flutter/foundation.dart';

export 'package:bonplein_flutter/domain/models/address_suggestion.dart';
export 'package:bonplein_flutter/domain/models/location_problem.dart';
export 'package:bonplein_flutter/domain/models/service_station.dart';

/// Ordre de la liste des stations
enum TriStations {
  prixCroissant,
  prixDecroissant,
  distanceCroissante,
  distanceDecroissante;

  /// Vrai si on trie sur le prix, faux si on trie sur la distance
  bool get parPrix => this == prixCroissant || this == prixDecroissant;

  bool get decroissant =>
      this == prixDecroissant || this == distanceDecroissante;
}

/// Recherche d'adresse et liste des stations autour de l'adresse choisie
class SearchViewModel extends ChangeNotifier {
  SearchViewModel({
    required StationServiceRepository repository,
    required GeocodingService geocoding,
    required LocationService location,
  }) : _repository = repository,
       _geocoding = geocoding,
       _location = location;

  /// Nombre de stations affichées au minimum même si elles sont loin
  static const stationsMinimum = 5;

  static const TypeCarburant carburantParDefaut = TypeCarburant.sp95;

  final StationServiceRepository _repository;
  final GeocodingService _geocoding;
  final LocationService _location;

  Coordonnees? _position;
  String? _positionLabel;
  TypeCarburant _carburant = carburantParDefaut;
  // Stations chargées qui ont un prix, avant le filtre des services
  List<Station> _stationsChargees = [];
  // Stations chargées, filtrées par services et triées
  List<Station> _stations = [];
  bool _isLoading = false;
  String? _errorMessage;
  int _requestId = 0;
  bool _disposed = false;
  TriStations _tri = TriStations.distanceCroissante;
  Set<ServiceStation> _services = {};
  bool _isLocating = false;
  LocationProblem? _locationProblem;

  List<AddressSuggestion> _suggestions = [];
  Coordonnees? _userPosition;
  Timer? _debounce;
  int _addressRequestId = 0;

  Coordonnees? get position => _position;
  String? get positionLabel => _positionLabel;
  TypeCarburant get carburant => _carburant;
  List<Station> get stations => _stations;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get hasLocation => _position != null;
  TriStations get tri => _tri;

  /// Services que chaque station affichée doit proposer
  Set<ServiceStation> get services => Set.unmodifiable(_services);
  List<AddressSuggestion> get suggestions => _suggestions;

  /// Vrai pendant la lecture du GPS demandée avec le bouton « Ma position »
  bool get isLocating => _isLocating;

  /// Dernière raison d'échec du GPS, null quand la position a été lue
  LocationProblem? get locationProblem => _locationProblem;

  double? prixDe(Station station) => station.prixPourCarburant(_carburant);

  /// Prix le plus bas parmi les stations affichées
  double? get prixLePlusBas {
    double? min;
    for (final s in _stations) {
      final prix = prixDe(s);
      if (prix != null && (min == null || prix < min)) min = prix;
    }
    return min;
  }

  /// Écart en euros avec la station la moins chère de la liste (0 pour elle)
  double? ecartAuMoinsCher(Station station) {
    final prix = prixDe(station);
    final min = prixLePlusBas;
    if (prix == null || min == null) return null;
    return prix - min;
  }

  /// Station la plus proche de la position parmi celles affichées
  Station? get stationLaPlusProche {
    Station? proche;
    double? distanceMin;
    for (final s in _stations) {
      final km = distanceKm(s);
      if (km != null && (distanceMin == null || km < distanceMin)) {
        distanceMin = km;
        proche = s;
      }
    }
    return proche;
  }

  double? distanceKm(Station station) {
    final depart = _position;
    if (depart == null) return null;
    return calculerDistanceKm(
      lat1: depart.latitude,
      lon1: depart.longitude,
      lat2: station.latitude,
      lon2: station.longitude,
    );
  }

  int? tempsTrajetMin(Station station) {
    final km = distanceKm(station);
    if (km == null) return null;
    return calculerTempsTrajetEnMinutes(km, 40);
  }

  /// Position choisie avec la barre de recherche ou le bouton de localisation
  Future<void> selectLocation(String label, Coordonnees position) {
    _positionLabel = label;
    _position = position;
    _locationProblem = null;
    return loadStations();
  }

  /// Récupère la position GPS de l'utilisateur pour proposer en premier
  /// les adresses proches de lui, renvoie null si elle est inaccessible
  Future<Coordonnees?> loadUserPosition() async {
    final gps = await _readGps();
    if (gps != null) _userPosition = gps;
    return gps;
  }

  /// Utilise la position GPS comme point de départ de la liste (#229).
  /// Renvoie false si le GPS est inaccessible : la raison est alors dans
  /// [locationProblem].
  Future<bool> useCurrentLocation() async {
    _isLocating = true;
    _notify();

    final gps = await _readGps();
    _isLocating = false;
    if (gps == null) {
      _notify();
      return false;
    }
    _userPosition = gps;
    unawaited(selectLocation('Ma position', gps));
    return true;
  }

  /// Ouvre les réglages du téléphone pour corriger le problème de GPS (#230)
  Future<void> openLocationSettings() async {
    final probleme = _locationProblem;
    if (probleme != null) await _location.ouvrirReglages(probleme);
  }

  /// Lit la position GPS, ou renvoie null en notant la raison
  Future<Coordonnees?> _readGps() async {
    switch (await _location.positionActuelle()) {
      case LocationFound(:final position):
        _locationProblem = null;
        return position;
      case LocationUnavailable(:final problem):
        _locationProblem = problem;
        return null;
    }
  }

  /// Appelée à chaque lettre tapée dans la barre de recherche
  void searchAddress(String text) {
    _debounce?.cancel();
    final query = text.trim();
    if (query.length < 3) {
      _addressRequestId++;
      _suggestions = [];
      _notify();
      return;
    }
    // On attend 400 ms sans frappe avant d'appeler l'API
    _debounce = Timer(const Duration(milliseconds: 400), () async {
      final requestId = ++_addressRequestId;
      try {
        final result = await _geocoding.rechercher(
          query,
          autour: _userPosition,
        );
        if (requestId != _addressRequestId) return;
        _suggestions = result;
      } on Exception {
        if (requestId != _addressRequestId) return;
        _suggestions = [];
      }
      _notify();
    });
  }

  /// L'utilisateur choisit une adresse dans la liste
  Future<void> selectSuggestion(AddressSuggestion s) {
    _suggestions = [];
    return selectLocation(
      s.label,
      (latitude: s.latitude, longitude: s.longitude),
    );
  }

  /// Au retour sur l'accueil la liste est vidée jusqu'à la prochaine recherche
  void reinitialiserPosition() {
    _requestId++;
    _position = null;
    _positionLabel = null;
    _stationsChargees = [];
    _stations = [];
    _isLoading = false;
    _errorMessage = null;
    _notify();
  }

  /// Change l'ordre de la liste. L'API choisit les stations selon le prix ou
  /// la distance : on ne recharge que si ce critère change, le sens est
  /// appliqué ici.
  Future<void> setTri(TriStations tri) async {
    if (_tri == tri) return;
    final rechargement = _tri.parPrix != tri.parPrix;
    _tri = tri;
    if (rechargement) {
      await loadStations();
    } else {
      _appliquerFiltres();
      _notify();
    }
  }

  /// Ajoute ou retire un service exigé dans les filtres
  void toggleService(ServiceStation service) {
    if (!_services.remove(service)) _services.add(service);
    _appliquerFiltres();
    _notify();
  }

  /// Bouton « Réinitialiser » des filtres
  Future<void> reinitialiserFiltres() async {
    _services = {};
    if (_carburant != carburantParDefaut) {
      await selectFuel(carburantParDefaut);
    } else {
      _appliquerFiltres();
      _notify();
    }
  }

  /// Boutons de carburant de la page de liste
  Future<void> selectFuel(TypeCarburant carburant) async {
    _carburant = carburant;
    await loadStations();
  }

  /// Cherche les stations autour de la position pour le carburant choisi
  Future<void> loadStations() async {
    final position = _position;
    if (position == null) {
      _notify();
      return;
    }

    // Si on change vite de choix seule la dernière réponse compte
    final requestId = ++_requestId;
    _isLoading = true;
    _errorMessage = null;
    _notify();

    try {
      var result = await _repository.getStationsProches(
        latitude: position.latitude,
        longitude: position.longitude,
        carburant: _carburant,
        triParPrix: _tri.parPrix,
      );
      // Peu de stations autour donc on prend les plus proches même loin
      if (result.length < stationsMinimum) {
        try {
          result = await _stationsLesPlusProches(position);
        } on Object {
          // On garde les quelques stations déjà trouvées
          if (result.isEmpty) rethrow;
        }
      }
      if (requestId != _requestId) return;
      _stationsChargees = result.where((s) => prixDe(s) != null).toList();
      _appliquerFiltres();
    } on Object {
      // Object et pas Exception car une réponse mal formée lève une
      // TypeError et le chargement ne s'arrêterait jamais
      if (requestId != _requestId) return;
      _stationsChargees = [];
      _stations = [];
      _errorMessage = 'Impossible de charger les stations.';
    }

    _isLoading = false;
    _notify();
  }

  /// Les [stationsMinimum] stations les plus proches sans limite de distance
  Future<List<Station>> _stationsLesPlusProches(Coordonnees position) {
    return _repository.getStationsProches(
      latitude: position.latitude,
      longitude: position.longitude,
      rayonKm: null,
      carburant: _carburant,
      triParPrix: false,
      limit: stationsMinimum,
    );
  }

  /// Garde les stations qui ont tous les services choisis puis les trie
  void _appliquerFiltres() {
    final filtrees = [
      for (final s in _stationsChargees)
        if (_services.every((service) => service.estProposePar(s))) s,
    ];
    double cle(Station s) =>
        (_tri.parPrix ? prixDe(s) : distanceKm(s)) ?? double.infinity;
    // Tri stable : à égalité on garde l'ordre de l'API
    final indices = {for (final (i, s) in filtrees.indexed) s: i};
    filtrees.sort((a, b) {
      final ordre = _tri.decroissant
          ? cle(b).compareTo(cle(a))
          : cle(a).compareTo(cle(b));
      return ordre != 0 ? ordre : indices[a]!.compareTo(indices[b]!);
    });
    _stations = filtrees;
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _debounce?.cancel();
    super.dispose();
  }
}
