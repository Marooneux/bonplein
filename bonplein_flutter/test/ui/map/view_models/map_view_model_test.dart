import 'package:bonplein_flutter/domain/models/type_carburant.dart';
import 'package:bonplein_flutter/ui/map/view_models/map_view_model.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/fake_station_repository.dart';

const ZoneCarte _zone = (sud: 43.5, ouest: 1.3, nord: 43.7, est: 1.6);
const TypeCarburant _sp95 = TypeCarburant.sp95;

/// Laisse finir les chargements lancés sans attendre comme les médianes
Future<void> _attendre() => Future<void>.delayed(Duration.zero);

void main() {
  late FakeStationRepository repository;
  late MapViewModel viewModel;

  final dansZone = station(id: 1, prix: {_sp95: 1.95});
  final sansSp95 = station(id: 2, prix: {TypeCarburant.gazole: 2.20});
  final horsZone = station(id: 3, latitude: 48.85, prix: {_sp95: 1.90});

  setUp(() {
    repository = FakeStationRepository(
      stations: [dansZone, sansSp95, horsZone],
      medianes: {_sp95: 2.00},
    );
    viewModel = MapViewModel(repository: repository)..zoneChangee(_zone);
  });

  tearDown(() => viewModel.dispose());

  group('stations affichées', () {
    test('seulement celles de la zone qui ont le carburant choisi', () async {
      await viewModel.selectCarburants({TypeCarburant.sp95});

      expect(viewModel.stations, [dansZone]);
    });

    test(
      'plusieurs carburants : celles qui ont au moins un des deux',
      () async {
        final avecE85 = station(id: 4, prix: {TypeCarburant.e85: 0.89});
        repository.stations = [dansZone, sansSp95, avecE85];

        await viewModel.selectCarburants({_sp95, TypeCarburant.e85});

        expect(viewModel.stations, [dansZone, avecE85]);
      },
    );

    test('aucun carburant coché : celles de la zone même sans prix', () async {
      await viewModel.selectCarburants({});

      expect(viewModel.stations, [dansZone, sansSp95]);
    });

    test('toutes les stations sont téléchargées une seule fois', () async {
      await viewModel.selectCarburants({TypeCarburant.sp95});
      await viewModel.selectCarburants({TypeCarburant.gazole});
      await viewModel.selectCarburants({});

      expect(repository.appelsToutes, 1);
    });
  });

  group('couleurs', () {
    test("selon l'écart de 2 % à la médiane nationale", () async {
      await viewModel.selectCarburants({TypeCarburant.sp95});
      await _attendre();

      PriceLevel? niveau(double prix) =>
          viewModel.niveauPrix(station(id: 10, prix: {_sp95: prix}));

      expect(niveau(1.95), PriceLevel.bas);
      expect(niveau(1.97), PriceLevel.moyen);
      expect(niveau(2), PriceLevel.moyen);
      expect(niveau(2.03), PriceLevel.moyen);
      expect(niveau(2.05), PriceLevel.eleve);
    });

    test('pas de prix ni de couleur avec plusieurs carburants', () async {
      await viewModel.selectCarburants({_sp95, TypeCarburant.gazole});
      await _attendre();

      expect(viewModel.carburantUnique, isNull);
      expect(viewModel.prixDe(dansZone), isNull);
      expect(viewModel.medianeDuJour, isNull);
      expect(viewModel.niveauPrix(dansZone), isNull);
    });

    test('pas de couleur sans carburant coché', () async {
      await viewModel.selectCarburants({});
      await _attendre();

      expect(viewModel.niveauPrix(dansZone), isNull);
    });

    test('pas de couleur sans médiane', () async {
      repository.medianes = {};
      await viewModel.selectCarburants({TypeCarburant.sp95});
      await _attendre();

      expect(viewModel.niveauPrix(dansZone), isNull);
    });

    test('une bulle prend la couleur de sa station la moins chère', () async {
      await viewModel.selectCarburants({TypeCarburant.sp95});
      await _attendre();

      final groupe = [
        station(id: 10, prix: {_sp95: 2.10}),
        station(id: 11, prix: {_sp95: 1.90}),
        station(id: 12, prix: {_sp95: 2.00}),
      ];

      expect(viewModel.niveauMoinsChere(groupe), PriceLevel.bas);
    });

    test('les médianes sont demandées une seule fois par jour', () async {
      await viewModel.selectCarburants({TypeCarburant.sp95});
      await _attendre();
      await viewModel.selectCarburants({TypeCarburant.gazole});
      await viewModel.reinitialiser();
      await _attendre();

      expect(repository.appelsMedianes, 1);
    });
  });

  group('station la moins chère', () {
    final loin = station(id: 10, latitude: 43.65, prix: {_sp95: 1.90});
    final proche = station(id: 11, prix: {_sp95: 1.90});
    final chere = station(id: 12, prix: {_sp95: 2.00});

    test('la plus proche en cas de même prix', () async {
      await viewModel.selectCarburants({_sp95});
      expect(viewModel.moinsChere([chere, loin, proche]), loin);

      viewModel.positionUtilisateur = (latitude: 43.604, longitude: 1.444);
      expect(viewModel.moinsChere([chere, loin, proche]), proche);
    });

    test('aucune sans carburant coché ou avec plusieurs', () async {
      await viewModel.selectCarburants({});
      expect(viewModel.moinsChere([chere, proche]), isNull);

      await viewModel.selectCarburants({_sp95, TypeCarburant.gazole});
      expect(viewModel.moinsChere([chere, proche]), isNull);
    });
  });

  group('fiche', () {
    test('reste ouverte si la station est encore dans la zone', () async {
      await viewModel.selectCarburants({TypeCarburant.sp95});
      viewModel.selectStation(dansZone);

      await viewModel.selectCarburants({TypeCarburant.sp95});

      expect(viewModel.selectedStation, dansZone);
    });

    test('se ferme si la station sort de la zone', () async {
      await viewModel.selectCarburants({TypeCarburant.sp95});
      viewModel
        ..selectStation(dansZone)
        ..zoneChangee((sud: 48.8, ouest: 2.3, nord: 48.9, est: 2.4));

      await viewModel.selectCarburants({TypeCarburant.sp95});

      expect(viewModel.selectedStation, isNull);
    });
  });

  test("la distance vient de la position de l'utilisateur", () {
    expect(viewModel.distanceKm(dansZone), isNull);

    viewModel.positionUtilisateur = (latitude: 43.604, longitude: 1.444);

    expect(viewModel.distanceKm(dansZone), closeTo(0, 0.01));
  });
}
