import 'package:bonplein_flutter/data/api_models/station_service_api_model.dart';
import 'package:bonplein_flutter/data/services/api/station_service_api_service.dart';
import 'package:bonplein_flutter/domain/models/carburant.dart';
import 'package:bonplein_flutter/domain/models/station_service.dart';
import 'package:bonplein_flutter/domain/models/type_carburant.dart';
import 'package:dio/dio.dart';

class StationServiceRepository {
  StationServiceRepository({StationServiceApi? api})
    : _api =
          api ??
          StationServiceApi(
            Dio(
              BaseOptions(
                connectTimeout: const Duration(seconds: 10),
                receiveTimeout: const Duration(seconds: 10),
              ),
            ),
          );
  final StationServiceApi _api;

  /// Seulement les champs utiles pour une réponse 4 fois plus légère
  static const _champsStation =
      'id,latitude,longitude,cp,pop,adresse,ville,geom,'
      'gazole_prix,gazole_maj,sp95_prix,sp95_maj,sp98_prix,sp98_maj,'
      'e10_prix,e10_maj,e85_prix,e85_maj,gplc_prix,gplc_maj,services_service';

  /// Stations dans un rayon en km autour des coordonnées GPS
  ///
  /// Avec un [carburant] seules les stations qui le proposent sont renvoyées
  /// et triées par prix croissant, ou de la plus proche à la plus éloignée
  /// si [triParPrix] vaut false. Sans [rayonKm] la distance n'est pas limitée
  Future<List<Station>> getStationsProches({
    required double latitude,
    required double longitude,
    double? rayonKm = 25.0,
    TypeCarburant? carburant,
    bool triParPrix = true,
    int limit = 20,
    int offset = 0,
  }) async {
    final point = "geom'POINT($longitude $latitude)'";
    final conditions = <String>[
      if (rayonKm != null) 'within_distance(geom, $point, ${rayonKm}km)',
    ];

    if (carburant != null) {
      conditions.add('${carburant.champApi} is not null');
    }

    final orderBy = carburant != null && triParPrix
        ? '${carburant.champApi} asc'
        : "distance(geom, geom'POINT($longitude $latitude)') asc";

    final reponse = await _api.getRecords(
      where: conditions.isEmpty ? null : conditions.join(' and '),
      orderBy: orderBy,
      limit: limit,
      offset: offset,
    );

    return _mapperStations(reponse.results);
  }

  /// Prix médian de chaque carburant en France calculé par l'API
  Future<Map<TypeCarburant, double>> getMedianesNationales() async {
    final reponse = await _api.getRecords(
      select: [
        for (final t in TypeCarburant.values)
          'median(${t.champApi}) as ${t.champApi}',
      ].join(', '),
      limit: 1,
    );
    if (reponse.results.isEmpty) return {};
    // L'API renvoie les médianes dans les champs de prix
    final medianes = _carburantsDe(reponse.results.first);
    return {for (final c in medianes) c.type: c.prix};
  }

  /// Les 10 000 stations de France en une seule requête
  Future<List<Station>> getToutesLesStations() async {
    final reponse = await _api.exportRecords(select: _champsStation);
    return _mapperStations(reponse);
  }

  /// Les [limit] stations les plus proches du centre de la zone pour
  /// afficher vite quelque chose
  Future<List<Station>> getStationsDansZone({
    required double sud,
    required double ouest,
    required double nord,
    required double est,
    TypeCarburant? carburant,
    int limit = 100,
  }) async {
    final conditions = <String>[
      'in_bbox(geom, $sud, $ouest, $nord, $est)',
      if (carburant != null) '${carburant.champApi} is not null',
    ];
    final centre = "geom'POINT(${(ouest + est) / 2} ${(sud + nord) / 2})'";

    final reponse = await _api.getRecords(
      select: _champsStation,
      where: conditions.join(' and '),
      orderBy: 'distance(geom, $centre) asc',
      limit: limit,
    );

    return _mapperStations(reponse.results);
  }

  /// Convertit le modèle de l'API [StationService] vers le modèle domaine
  /// [Station], ou null s'il manque l'identifiant ou une position valide :
  /// une telle station ne pourrait ni s'afficher ni s'ouvrir.
  Station? _mapperVersStation(StationService dto) {
    final id = dto.id;
    final latitude = dto.geom?.lat ?? _parserCoordonnee(dto.latitude);
    final longitude = dto.geom?.lon ?? _parserCoordonnee(dto.longitude);
    if (id == null || latitude == null || longitude == null) return null;

    final adresse = dto.adresse?.trim() ?? '';
    final nom = adresse.isNotEmpty ? adresse : (dto.ville ?? 'Station-service');

    return Station(
      id: id,
      nom: nom,
      adresse: dto.adresse ?? '',
      ville: dto.ville ?? '',
      codePostal: dto.cp ?? '',
      latitude: latitude,
      longitude: longitude,
      surAutoroute: dto.pop == 'A',
      carburants: _carburantsDe(dto),
      services: dto.servicesService ?? const [],
    );
  }

  /// Stations valides d'une réponse, sans celles que l'on ne peut pas afficher
  List<Station> _mapperStations(Iterable<StationService> dtos) =>
      dtos.map(_mapperVersStation).nonNulls.toList();

  /// Carburants proposés, c'est-à-dire ceux qui ont un prix
  List<Carburant> _carburantsDe(StationService dto) {
    final prix = [
      (TypeCarburant.gazole, dto.gazolePrix, dto.gazoleMaj),
      (TypeCarburant.sp95, dto.sp95Prix, dto.sp95Maj),
      (TypeCarburant.sp98, dto.sp98Prix, dto.sp98Maj),
      (TypeCarburant.e10, dto.e10Prix, dto.e10Maj),
      (TypeCarburant.e85, dto.e85Prix, dto.e85Maj),
      (TypeCarburant.gplc, dto.gplcPrix, dto.gplcMaj),
    ];
    return [
      for (final (type, valeur, maj) in prix)
        if (valeur != null) Carburant(type: type, prix: valeur, maj: maj),
    ];
  }

  /// Convertit les coordonnées de secours écrites en entier comme "4818300"
  /// qui donne 48.183. Null si la valeur est absente ou illisible.
  double? _parserCoordonnee(String? valeur) {
    if (valeur == null || valeur.isEmpty) return null;
    final parsed = double.tryParse(valeur);
    if (parsed == null) return null;

    if (parsed.abs() > 180) {
      return parsed / 100000.0;
    }
    return parsed;
  }
}
