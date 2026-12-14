import 'package:bonplein_flutter/data/api_models/station_service_api_model.dart';
import 'package:bonplein_flutter/data/repositories/station_service_repository.dart';
import 'package:bonplein_flutter/data/services/api/station_service_api_service.dart';
import 'package:bonplein_flutter/domain/models/type_carburant.dart';
import 'package:flutter_test/flutter_test.dart';

/// API qui renvoie toujours les mêmes enregistrements
class _FakeApi implements StationServiceApi {
  _FakeApi(this.enregistrements);

  final List<StationService> enregistrements;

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
  }) async => ReponseStations(
    totalCount: enregistrements.length,
    results: enregistrements,
  );

  @override
  Future<List<StationService>> exportRecords({
    String? select,
    String? where,
  }) async => enregistrements;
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
      'les médianes ne dépendent pas de l\'identifiant ni de la position',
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
}
