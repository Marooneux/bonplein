import 'package:bonplein_flutter/data/services/geocoding_service.dart';
import 'package:bonplein_flutter/data/services/location_service.dart';
import 'package:bonplein_flutter/ui/map/view_models/search_view_model.dart';
import 'package:bonplein_flutter/ui/map/widgets/address_search_bar.dart';
import 'package:bonplein_flutter/ui/nearby_stations/nearby_stations_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator_platform_interface/geolocator_platform_interface.dart';

import '../../../helpers/fake_geolocator.dart';
import '../../../helpers/fake_station_repository.dart';

void main() {
  late SearchViewModel viewModel;

  setUp(
    () => viewModel = SearchViewModel(
      repository: FakeStationRepository(),
      geocoding: GeocodingService(),
      location: LocationService(),
    ),
  );
  tearDown(() => viewModel.dispose());

  Future<void> afficher(WidgetTester tester) => tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: AddressSearchBar(viewModel: viewModel, hintText: 'Adresse'),
      ),
    ),
  );

  testWidgets('« Ma position » ouvre la liste des stations proches', (
    tester,
  ) async {
    GeolocatorPlatform.instance = FakeGeolocatorPlatform(
      permissionAfterRequest: LocationPermission.whileInUse,
    );
    await afficher(tester);

    await tester.tap(find.byIcon(Icons.my_location));
    await tester.pumpAndSettle();

    expect(find.byType(NearbyStationsScreen), findsOneWidget);
    expect(find.text('Ma position'), findsOneWidget);
  });

  testWidgets('sans localisation un message propose les réglages', (
    tester,
  ) async {
    GeolocatorPlatform.instance = FakeGeolocatorPlatform(
      permissionAfterRequest: LocationPermission.whileInUse,
      serviceEnabled: false,
    );
    await afficher(tester);

    await tester.tap(find.byIcon(Icons.my_location));
    await tester.pumpAndSettle();

    expect(find.byType(NearbyStationsScreen), findsNothing);
    expect(find.textContaining('Activez la localisation'), findsOneWidget);
    expect(find.widgetWithText(SnackBarAction, 'Réglages'), findsOneWidget);
  });

  testWidgets('la loupe de la carte et la flèche retour de la liste sont '
      'au même endroit, le texte commence au même x', (tester) async {
    Future<({Offset icone, double texte})> mesurer(
      Widget? leading,
      IconData icone,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AddressSearchBar(
              viewModel: viewModel,
              hintText: 'Adresse',
              leading: leading,
            ),
          ),
        ),
      );
      return (
        icone: tester.getCenter(find.byIcon(icone)),
        texte: tester.getTopLeft(find.byType(TextField)).dx,
      );
    }

    final carte = await mesurer(null, Icons.search);
    final liste = await mesurer(
      IconButton(onPressed: () {}, icon: const Icon(Icons.arrow_back)),
      Icons.arrow_back,
    );

    expect(carte.icone.dx, closeTo(liste.icone.dx, 0.5));
    expect(carte.icone.dy, closeTo(liste.icone.dy, 0.5));
    expect(carte.texte, closeTo(liste.texte, 0.5));
  });
}
