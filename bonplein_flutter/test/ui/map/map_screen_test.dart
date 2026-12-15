import 'package:bonplein_flutter/data/services/geocoding_service.dart';
import 'package:bonplein_flutter/data/services/location_service.dart';
import 'package:bonplein_flutter/domain/models/type_carburant.dart';
import 'package:bonplein_flutter/ui/map/map_screen.dart';
import 'package:bonplein_flutter/ui/map/widgets/station_markers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator_platform_interface/geolocator_platform_interface.dart';

import '../../helpers/fake_geolocator.dart';
import '../../helpers/fake_station_repository.dart';

const TypeCarburant _sp95 = TypeCarburant.sp95;

void main() {
  setUp(() {
    GeolocatorPlatform.instance = FakeGeolocatorPlatform(
      permissionAfterRequest: LocationPermission.denied,
    );
  });

  Future<void> afficher(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: MapScreen(
            stationRepository: FakeStationRepository(
              stations: [
                station(id: 1, longitude: 1.435, prix: {_sp95: 1.95}),
                station(id: 2, prix: {_sp95: 2.05}),
                // Sans SP95 : cachée avec le filtre, visible sans carburant coché
                station(id: 3, longitude: 1.453),
              ],
              medianes: {_sp95: 2.00},
            ),
            geocoding: GeocodingService(),
            location: LocationService(),
          ),
        ),
      ),
    );
    await _attendreCarte(tester);
  }

  testWidgets('sans carburant coché toutes les stations au départ', (
    tester,
  ) async {
    await afficher(tester);

    expect(find.byType(StationMarker), findsNWidgets(3));
  });

  testWidgets('cocher puis décocher un carburant réaffiche toutes les '
      'stations', (tester) async {
    await afficher(tester);

    await tester.tap(find.widgetWithText(FilterChip, 'SP95'));
    await _attendreCarte(tester);
    expect(find.byType(StationMarker), findsNWidgets(2));

    await tester.tap(find.widgetWithText(FilterChip, 'SP95'));
    await _attendreCarte(tester);
    expect(find.byType(StationMarker), findsNWidgets(3));
  });
}

/// La carte attend 150 ms sans mouvement avant de charger
Future<void> _attendreCarte(WidgetTester tester) async {
  await tester.pump(const Duration(milliseconds: 200));
  await tester.pump();
}
