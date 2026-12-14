import 'package:bonplein_flutter/data/api_models/station_service_api_model.dart';
import 'package:bonplein_flutter/data/repositories/station_service_repository.dart';
import 'package:bonplein_flutter/data/services/api/station_service_api_service.dart';
import 'package:bonplein_flutter/domain/models/station_service.dart';
import 'package:bonplein_flutter/domain/models/type_carburant.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

/// API qui renvoie toujours les mêmes enregistrements et retient la
/// dernière requête reçue
class _FakeApi implements StationServiceApi {
  _FakeApi([this.enregistrements = const [], this.erreur]);

  final List<StationService> enregistrements;

  /// Si non null, chaque appel échoue avec cette erreur
  final Exception? erreur;

  int appels = 0;
  String? where;
  String? orderBy;
  int? limit;
  int? offset;

  @override
  Future<ReponseStations> getRecords({
    String? select,
    String? where,
    String? orderBy,
    int? limit,
    int? offset,
    String? refine,
    String? exclude,
    String? timezone,
  }) async {
    appels++;
    this.where = where;
    this.orderBy = orderBy;
    this.limit = limit;
    this.offset = offset;
    if (erreur case final erreur?) throw erreur;
    return ReponseStations(
      totalCount: enregistrements.length,
      results: enregistrements,
    );
  }

  @override
  Future<List<StationService>> exportRecords({
    String? select,
    String? where,
  }) async {
    appels++;
    if (erreur case final erreur?) throw erreur;
    return enregistrements;
  }
}

void main() {
  const valide = StationService(
    id: 1,
    adresse: '1 rue du Test',
    ville: 'Toulouse',
    geom: PointGeo(lon: 1.44, lat: 43.6),
    gazolePrix: 1.689,
  );

  group('StationServiceRepository', () {
    test('ignore les stations sans identifiant ou sans position', () async {
      final repository = StationServiceRepository(
        api: _FakeApi(const [
          valide,
          StationService(adresse: 'Sans id', geom: PointGeo(lon: 1, lat: 43)),
          StationService(id: 2, adresse: 'Sans position'),
          StationService(id: 3, latitude: 'abc', longitude: '1.4'),
        ]),
      );

      final stations = await repository.getToutesLesStations();

      expect(stations.map((s) => s.id), [1]);
    });

    test('lit les coordonnées de secours écrites en entier', () async {
      final repository = StationServiceRepository(
        api: _FakeApi(const [
          StationService(id: 4, latitude: '4360000', longitude: '144000'),
        ]),
      );

      final station = (await repository.getToutesLesStations()).single;

      expect(station.latitude, closeTo(43.6, 1e-9));
      expect(station.longitude, closeTo(1.44, 1e-9));
    });

    test('garde seulement les carburants qui ont un prix', () async {
      final repository = StationServiceRepository(
        api: _FakeApi(const [valide]),
      );

      final station = (await repository.getToutesLesStations()).single;

      expect(station.carburants.map((c) => c.type), [TypeCarburant.gazole]);
    });

    test(
      "les médianes ne dépendent pas de l'identifiant ni de la position",
      () async {
        final repository = StationServiceRepository(
          api: _FakeApi(const [
            StationService(gazolePrix: 1.7, sp98Prix: 1.85),
          ]),
        );

        final medianes = await repository.getMedianesNationales();

        expect(medianes, {TypeCarburant.gazole: 1.7, TypeCarburant.sp98: 1.85});
      },
    );
  });

  group('getStationsProches : requête envoyée', () {
    late _FakeApi api;
    late StationServiceRepository repository;

    setUp(() {
      api = _FakeApi();
      repository = StationServiceRepository(api: api);
    });

    test('cherche dans le rayon autour des coordonnées', () async {
      await repository.getStationsProches(
        latitude: 43.6047,
        longitude: 1.4442,
        rayonKm: 10,
      );

      expect(api.where, contains('within_distance'));
      expect(api.where, contains('POINT(1.4442 43.6047)'));
      expect(api.where, contains('10.0km'));
      expect(api.appels, 1);
    });

    test("sans rayon la distance n'est pas limitée", () async {
      await repository.getStationsProches(
        latitude: 43.6,
        longitude: 1.4,
        rayonKm: null,
      );

      expect(api.where, isNull);
    });

    test('sans carburant : tri par distance, sans filtre de prix', () async {
      await repository.getStationsProches(latitude: 43.6, longitude: 1.4);

      expect(api.orderBy, startsWith('distance('));
      expect(api.where, isNot(contains('is not null')));
    });

    test('avec carburant : filtre et tri par prix', () async {
      await repository.getStationsProches(
        latitude: 43.6,
        longitude: 1.4,
        carburant: TypeCarburant.gazole,
      );

      final champ = TypeCarburant.gazole.champApi;
      expect(api.where, contains(' and $champ is not null'));
      expect(api.orderBy, '$champ asc');
    });

    test('avec carburant mais tri par distance', () async {
      await repository.getStationsProches(
        latitude: 43.6,
        longitude: 1.4,
        carburant: TypeCarburant.gazole,
        triParPrix: false,
      );

      expect(api.orderBy, startsWith('distance('));
    });

    test('transmet limit et offset', () async {
      await repository.getStationsProches(
        latitude: 43.6,
        longitude: 1.4,
        limit: 5,
        offset: 10,
      );

      expect(api.limit, 5);
      expect(api.offset, 10);
    });
  });

  group('conversion API -> Station', () {
    Future<List<Station>> convertir(List<StationService> dtos) =>
        StationServiceRepository(api: _FakeApi(dtos)).getToutesLesStations();

    const position = PointGeo(lon: 1.4, lat: 43.6);

    test('nom = adresse, sinon ville, sinon « Station-service »', () async {
      final stations = await convertir(const [
        StationService(id: 1, geom: position, adresse: ' 1 rue A ', ville: 'X'),
        StationService(id: 2, geom: position, adresse: '  ', ville: 'Albi'),
        StationService(id: 3, geom: position),
      ]);

      expect(stations.map((s) => s.nom), [
        '1 rue A',
        'Albi',
        'Station-service',
      ]);
    });

    test('pop « A » = station sur autoroute', () async {
      final stations = await convertir(const [
        StationService(id: 1, geom: position, pop: 'A'),
        StationService(id: 2, geom: position, pop: 'R'),
      ]);

      expect(stations.map((s) => s.surAutoroute), [true, false]);
    });

    test('station sans aucun prix : liste de carburants vide', () async {
      final stations = await convertir(const [
        StationService(id: 1, geom: position),
      ]);

      expect(stations.single.carburants, isEmpty);
    });
  });

  test("une erreur de l'API remonte à l'appelant", () async {
    final erreur = DioException(requestOptions: RequestOptions());
    final repository = StationServiceRepository(
      api: _FakeApi(const [], erreur),
    );

    await expectLater(
      repository.getStationsProches(latitude: 43.6, longitude: 1.4),
      throwsA(same(erreur)),
    );
  });
}
