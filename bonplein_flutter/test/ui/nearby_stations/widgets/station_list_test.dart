import 'package:bonplein_flutter/data/services/geocoding_service.dart';
import 'package:bonplein_flutter/data/services/location_service.dart';
import 'package:bonplein_flutter/domain/models/type_carburant.dart';
import 'package:bonplein_flutter/ui/map/view_models/search_view_model.dart';
import 'package:bonplein_flutter/ui/nearby_stations/widgets/station_list.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/fake_station_repository.dart';

void main() {
  testWidgets(
    "affiche une station sans prix ni position connue sans planter",
    (tester) async {
      final viewModel = SearchViewModel(
        repository: FakeStationRepository(),
        geocoding: GeocodingService(),
        location: LocationService(),
      );
      // Pas de position choisie et pas de prix pour le carburant sélectionné
      final sansPrix = station(id: 1, prix: {TypeCarburant.e85: 1.0});

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: StationList(stations: [sansPrix], viewModel: viewModel),
          ),
        ),
      );

      expect(tester.takeException(), isNull);
      expect(find.text('1 rue du Test'), findsOneWidget);
      expect(find.text('–'), findsOneWidget);
      expect(find.textContaining('km'), findsNothing);
    },
  );
}
