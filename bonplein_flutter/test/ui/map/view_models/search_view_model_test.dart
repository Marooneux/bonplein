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
}
