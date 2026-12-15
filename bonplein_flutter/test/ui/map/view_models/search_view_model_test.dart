import 'package:bonplein_flutter/data/services/geocoding_service.dart';
import 'package:bonplein_flutter/data/services/location_service.dart';
import 'package:bonplein_flutter/domain/models/type_carburant.dart';
import 'package:bonplein_flutter/ui/map/view_models/search_view_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator_platform_interface/geolocator_platform_interface.dart';

import '../../../helpers/fake_geolocator.dart';
import '../../../helpers/fake_station_repository.dart';

const AddressSuggestion _adresse = (
  label: 'Capitole',
  latitude: 43.604,
  longitude: 1.444,
);

void main() {
  late FakeStationRepository repository;
  late SearchViewModel viewModel;

  final avecSp95 = station(id: 1, prix: {TypeCarburant.sp95: 1.95});
  final sansSp95 = station(id: 2, prix: {TypeCarburant.gazole: 2.20});

  setUp(() {
    repository = FakeStationRepository(stations: [avecSp95, sansSp95]);
    viewModel = SearchViewModel(
      repository: repository,
      geocoding: GeocodingService(),
      location: LocationService(),
    );
  });

  tearDown(() => viewModel.dispose());

  group('géolocalisation', () {
    test('acceptée la position est récupérée', () async {
      final fake = FakeGeolocatorPlatform(
        permissionAfterRequest: LocationPermission.whileInUse,
      );
      GeolocatorPlatform.instance = fake;

      final position = await viewModel.loadUserPosition();

      expect(fake.requestPermissionCalls, 1);
      expect(fake.getCurrentPositionCalls, 1);
      expect(position, (latitude: 43.6, longitude: 1.44));
    });

    test('refusée aucune position récupérée', () async {
      final fake = FakeGeolocatorPlatform(
        permissionAfterRequest: LocationPermission.denied,
      );
      GeolocatorPlatform.instance = fake;

      final position = await viewModel.loadUserPosition();

      expect(fake.requestPermissionCalls, 1);
      expect(fake.getCurrentPositionCalls, 0);
      expect(position, isNull);
      expect(viewModel.locationProblem, LocationProblem.denied);
    });
  });

  group('ma position (#229, #230)', () {
    test('acceptée la liste est chargée autour de la position GPS', () async {
      GeolocatorPlatform.instance = FakeGeolocatorPlatform(
        permissionAfterRequest: LocationPermission.whileInUse,
      );

      final trouvee = await viewModel.useCurrentLocation();
      await pumpEventQueue();

      expect(trouvee, isTrue);
      expect(viewModel.isLocating, isFalse);
      expect(viewModel.positionLabel, 'Ma position');
      expect(viewModel.position, (latitude: 43.6, longitude: 1.44));
      expect(viewModel.stations, [avecSp95]);
      expect(viewModel.locationProblem, isNull);
    });

    test('localisation coupée : rien ne charge et les réglages de '
        'localisation sont proposés', () async {
      final fake = FakeGeolocatorPlatform(
        permissionAfterRequest: LocationPermission.whileInUse,
        serviceEnabled: false,
      );
      GeolocatorPlatform.instance = fake;

      final trouvee = await viewModel.useCurrentLocation();
      await viewModel.openLocationSettings();

      expect(trouvee, isFalse);
      expect(viewModel.locationProblem, LocationProblem.servicesDisabled);
      expect(viewModel.position, isNull);
      expect(repository.appelsProches, 0);
      expect(fake.openLocationSettingsCalls, 1);
      expect(fake.openAppSettingsCalls, 0);
    });

    test('refus définitif : ce sont les réglages de l\'app qui '
        "s'ouvrent", () async {
      final fake = FakeGeolocatorPlatform(
        permissionAfterRequest: LocationPermission.deniedForever,
      );
      GeolocatorPlatform.instance = fake;

      final trouvee = await viewModel.useCurrentLocation();
      await viewModel.openLocationSettings();

      expect(trouvee, isFalse);
      expect(viewModel.locationProblem, LocationProblem.deniedForever);
      expect(fake.openAppSettingsCalls, 1);
      expect(fake.openLocationSettingsCalls, 0);
    });
  });

  group('liste', () {
    test('une adresse choisie charge les stations avec un prix', () async {
      await viewModel.selectSuggestion(_adresse);

      expect(viewModel.positionLabel, 'Capitole');
      expect(viewModel.stations, [avecSp95]);
      expect(viewModel.isLoading, isFalse);
    });

    test("le retour sur l'accueil vide la liste", () async {
      await viewModel.selectSuggestion(_adresse);

      viewModel.reinitialiserPosition();

      expect(viewModel.position, isNull);
      expect(viewModel.stations, isEmpty);
    });
  });

  group('carburant', () {
    test('choisi sans adresse il est gardé sans rien charger', () async {
      await viewModel.selectFuel(TypeCarburant.gplc);

      expect(viewModel.carburant, TypeCarburant.gplc);
      expect(repository.appelsProches, 0);
    });
  });

  group('tri', () {
    // Du plus proche au plus loin de l'adresse, prix dans le désordre
    final proche = station(id: 10, prix: {TypeCarburant.sp95: 1.90});
    final moyen = station(
      id: 11,
      longitude: 1.46,
      prix: {TypeCarburant.sp95: 1.80},
    );
    final loin = station(
      id: 12,
      longitude: 1.50,
      prix: {TypeCarburant.sp95: 2.00},
    );

    setUp(() => repository.stations = [moyen, loin, proche]);

    List<int> ids() => [for (final s in viewModel.stations) s.id];

    test('par défaut de la plus proche à la plus éloignée', () async {
      await viewModel.selectSuggestion(_adresse);

      expect(viewModel.tri, TriStations.distanceCroissante);
      expect(repository.trisParPrix, everyElement(isFalse));
      expect(ids(), [10, 11, 12]);
    });

    test('distance décroissante sans recharger', () async {
      await viewModel.selectSuggestion(_adresse);
      final appels = repository.appelsProches;

      await viewModel.setTri(TriStations.distanceDecroissante);

      expect(repository.appelsProches, appels);
      expect(ids(), [12, 11, 10]);
    });

    test("prix croissant : demandé par prix à l'API", () async {
      await viewModel.selectSuggestion(_adresse);
      repository.trisParPrix.clear();

      await viewModel.setTri(TriStations.prixCroissant);

      // Le premier appel, celui du rayon, demande le tri par prix
      expect(repository.trisParPrix.first, isTrue);
      expect(ids(), [11, 10, 12]);
    });

    test('prix décroissant', () async {
      await viewModel.selectSuggestion(_adresse);
      await viewModel.setTri(TriStations.prixCroissant);
      final appels = repository.appelsProches;

      await viewModel.setTri(TriStations.prixDecroissant);

      expect(repository.appelsProches, appels);
      expect(ids(), [12, 10, 11]);
    });

    test('écart au moins cher et station la plus proche', () async {
      await viewModel.selectSuggestion(_adresse);

      expect(viewModel.prixLePlusBas, 1.80);
      expect(viewModel.ecartAuMoinsCher(moyen), 0);
      expect(viewModel.ecartAuMoinsCher(loin), closeTo(0.20, 1e-9));
      expect(viewModel.stationLaPlusProche, proche);
    });
  });

  group('services', () {
    final complete = station(
      id: 20,
      prix: {TypeCarburant.sp95: 1.90},
      services: const ['Boutique alimentaire', 'Toilettes publiques'],
    );
    final boutique = station(
      id: 21,
      prix: {TypeCarburant.sp95: 1.85},
      services: const ['BOUTIQUE non alimentaire', 'Distributeur de billets'],
    );
    final aucun = station(id: 22, prix: {TypeCarburant.sp95: 1.80});

    setUp(() => repository.stations = [complete, boutique, aucun]);

    test('les mots-clés sont cherchés sans tenir compte de la casse', () {
      expect(ServiceStation.boutique.estProposePar(boutique), isTrue);
      expect(ServiceStation.dab.estProposePar(boutique), isTrue);
      expect(ServiceStation.toilettes.estProposePar(boutique), isFalse);
      expect(ServiceStation.lavage.estProposePar(aucun), isFalse);
    });

    test('une station doit proposer tous les services choisis', () async {
      await viewModel.selectSuggestion(_adresse);
      final appels = repository.appelsProches;

      viewModel.toggleService(ServiceStation.boutique);
      expect(viewModel.stations, [complete, boutique]);

      viewModel.toggleService(ServiceStation.toilettes);
      expect(viewModel.stations, [complete]);
      expect(repository.appelsProches, appels);
    });

    test('décocher un service le retire', () async {
      await viewModel.selectSuggestion(_adresse);

      viewModel
        ..toggleService(ServiceStation.lavage)
        ..toggleService(ServiceStation.lavage);

      expect(viewModel.services, isEmpty);
      expect(viewModel.stations, hasLength(3));
    });

    test('le moins cher est cherché parmi les stations filtrées', () async {
      await viewModel.selectSuggestion(_adresse);

      viewModel.toggleService(ServiceStation.boutique);

      expect(viewModel.prixLePlusBas, 1.85);
    });

    test('réinitialiser retire les services et remet le SP95', () async {
      await viewModel.selectFuel(TypeCarburant.gazole);
      viewModel.toggleService(ServiceStation.boutique);

      await viewModel.reinitialiserFiltres();

      expect(viewModel.services, isEmpty);
      expect(viewModel.carburant, TypeCarburant.sp95);
    });
  });
}
