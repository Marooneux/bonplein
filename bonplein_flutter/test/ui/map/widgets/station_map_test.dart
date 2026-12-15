import 'package:bonplein_flutter/domain/models/station_service.dart';
import 'package:bonplein_flutter/domain/models/type_carburant.dart';
import 'package:bonplein_flutter/ui/map/view_models/map_view_model.dart';
import 'package:bonplein_flutter/ui/map/widgets/station_markers.dart';
import 'package:bonplein_flutter/ui/map/widgets/station_popup.dart';
import 'package:bonplein_flutter/ui/map/widgets/station_map.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator_platform_interface/geolocator_platform_interface.dart';

import '../../../helpers/fake_geolocator.dart';
import '../../../helpers/fake_station_repository.dart';

const TypeCarburant _sp95 = TypeCarburant.sp95;

/// Affiche la carte puis attend la fin du chargement des stations
Future<MapViewModel> pumpMap(
  WidgetTester tester,
  List<Station> stations,
) async {
  final viewModel = MapViewModel(
    repository: FakeStationRepository(
      stations: stations,
      medianes: {_sp95: 2.25},
    ),
  );
  addTearDown(viewModel.dispose);
  await viewModel.selectCarburants({TypeCarburant.sp95});

  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(body: StationMap(viewModel: viewModel)),
    ),
  );
  // La carte attend 150 ms sans mouvement avant de charger
  await tester.pump(const Duration(milliseconds: 200));
  await tester.pump();
  return viewModel;
}

/// Stations écartées de 0,02° pour ne jamais tomber dans la même case
List<Station> _eloignees(int nombre) => [
  for (var i = 0; i < nombre; i++)
    station(id: i, longitude: 1.40 + i * 0.02, prix: {_sp95: 2.00}),
];

/// Stations au même endroit donc dans la même case
List<Station> _groupees(int nombre) => [
  for (var i = 0; i < nombre; i++) station(id: i, prix: {_sp95: 2.00}),
];

void main() {
  setUp(() {
    GeolocatorPlatform.instance = FakeGeolocatorPlatform(
      permissionAfterRequest: LocationPermission.denied,
    );
  });

  testWidgets('une pastille par station éloignée', (tester) async {
    await pumpMap(tester, _eloignees(3));

    expect(find.byType(StationMarker), findsNWidgets(3));
    expect(find.byType(CheapestStationMarker), findsOneWidget);
    expect(find.byType(ClusterBubble), findsNothing);
  });

  testWidgets('la moins chère sort de la bulle des 5 autres', (tester) async {
    await pumpMap(tester, [
      ..._groupees(5),
      station(id: 10, prix: {_sp95: 1.90}),
    ]);

    expect(find.byType(ClusterBubble), findsOneWidget);
    expect(find.text('5'), findsOneWidget);
    expect(find.byType(CheapestStationMarker), findsOneWidget);
  });

  testWidgets('pas de moins chère sans carburant coché', (tester) async {
    final viewModel = await pumpMap(tester, _eloignees(3));

    await viewModel.selectCarburants({});
    await tester.pump();

    expect(find.byType(StationMarker), findsNWidgets(3));
    expect(find.byType(CheapestStationMarker), findsNothing);
  });

  testWidgets('4 stations proches restent des pastilles', (tester) async {
    await pumpMap(tester, _groupees(4));

    expect(find.byType(StationMarker), findsNWidgets(4));
    expect(find.byType(CheapestStationMarker), findsOneWidget);
    expect(find.byType(ClusterBubble), findsNothing);
  });

  testWidgets('la pastille prend la couleur de son prix', (tester) async {
    await pumpMap(tester, [
      station(id: 1, prix: {_sp95: 2.10}),
    ]);

    final marqueur = tester.widget<StationMarker>(find.byType(StationMarker));
    expect(marqueur.niveau, PriceLevel.bas);
  });

  testWidgets('toucher une pastille ouvre sa fiche', (tester) async {
    final viewModel = await pumpMap(tester, _eloignees(2));

    // La dernière pastille dessinée est celle avec le contour
    await tester.tap(find.byType(StationMarker).first);
    await tester.pump();

    expect(viewModel.selectedStation?.id, 1);
    expect(find.byType(StationPopup), findsOneWidget);
  });

  testWidgets("la fiche s'ouvre au-dessus du contour doré", (tester) async {
    final viewModel = await pumpMap(tester, _eloignees(1));

    await tester.tap(find.byType(CheapestStationMarker));
    await tester.pump();

    expect(viewModel.selectedStation?.id, 0);
    final fiche = tester.getRect(
      find.descendant(
        of: find.byType(StationPopup),
        matching: find.byType(InkWell),
      ),
    );
    final marqueur = tester.getRect(find.byType(CheapestStationMarker));
    expect(fiche.bottom, lessThan(marqueur.top));
  });

  testWidgets('le bouton i affiche la médiane du jour', (tester) async {
    await pumpMap(tester, _eloignees(1));

    await tester.tap(find.byIcon(Icons.info_outline));
    await tester.pump();

    expect(find.text('Médiane nationale du jour : 2,250 €/L'), findsOneWidget);
  });
}
