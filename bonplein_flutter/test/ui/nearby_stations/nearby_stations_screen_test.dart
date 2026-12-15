import 'package:bonplein_flutter/data/services/location_service.dart';
import 'package:bonplein_flutter/domain/models/type_carburant.dart';
import 'package:bonplein_flutter/ui/map/view_models/search_view_model.dart';
import 'package:bonplein_flutter/ui/map/widgets/address_search_bar.dart';
import 'package:bonplein_flutter/ui/nearby_stations/nearby_stations_screen.dart';
import 'package:bonplein_flutter/ui/nearby_stations/widgets/station_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_geocoding_service.dart';
import '../../helpers/fake_station_repository.dart';

const AddressSuggestion _adresse = (
  label: 'Capitole',
  latitude: 43.604,
  longitude: 1.444,
);

void main() {
  late FakeStationRepository repository;
  late SearchViewModel viewModel;

  setUp(() {
    repository = FakeStationRepository(
      stations: [
        station(
          id: 1,
          longitude: 1.46,
          prix: {TypeCarburant.sp95: 1.80, TypeCarburant.gazole: 1.70},
          services: const ['Boutique alimentaire'],
        ),
        station(
          id: 2,
          prix: {TypeCarburant.sp95: 1.87},
          services: const ['Station de lavage'],
        ),
      ],
    );
    viewModel = SearchViewModel(
      repository: repository,
      geocoding: FakeGeocodingService(
        adresses: [(label: 'Matabiau', latitude: 43.61, longitude: 1.45)],
      ),
      location: LocationService(),
    );
  });

  tearDown(() => viewModel.dispose());

  Future<void> afficher(WidgetTester tester) async {
    await viewModel.selectSuggestion(_adresse);
    await tester.pumpWidget(
      MaterialApp(home: NearbyStationsScreen(viewModel: viewModel)),
    );
  }

  testWidgets("la barre de recherche montre l'adresse, avec retour, tri et "
      'filtres', (tester) async {
    await afficher(tester);

    expect(find.byType(AppBar), findsNothing);
    expect(find.byType(AddressSearchBar), findsOneWidget);
    expect(find.widgetWithText(SearchBar, 'Capitole'), findsOneWidget);
    expect(find.byIcon(Icons.arrow_back), findsOneWidget);
    expect(find.byTooltip('Trier'), findsOneWidget);
    expect(find.byTooltip('Filtres'), findsOneWidget);
    expect(
      find.text("2 stations · SP95 · Plus proches d'abord"),
      findsOneWidget,
    );
  });

  testWidgets('les boutons Trier et Filtres sont ronds et centrés sur la '
      'barre de recherche', (tester) async {
    await afficher(tester);

    final barre = tester.getCenter(find.byType(SearchBar));
    for (final icone in [Icons.swap_vert, Icons.tune]) {
      // Le cercle visible est le Material du bouton
      final cercle = tester.getRect(
        find
            .descendant(
              of: find.widgetWithIcon(IconButton, icone),
              matching: find.byType(Material),
            )
            .first,
      );
      expect(cercle.center.dy, closeTo(barre.dy, 0.5), reason: '$icone');
      expect(cercle.width, cercle.height, reason: '$icone');
    }
  });

  testWidgets('choisir une adresse recharge la liste sur place', (
    tester,
  ) async {
    await afficher(tester);
    final appels = repository.appelsProches;

    await tester.tap(find.byType(SearchBar));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'Matabiau');
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump();
    await tester.tap(find.text('Matabiau').last);
    await tester.pumpAndSettle();

    expect(viewModel.positionLabel, 'Matabiau');
    expect(repository.appelsProches, greaterThan(appels));
    // Toujours la même page, la vue de recherche est fermée
    expect(find.byType(NearbyStationsScreen), findsOneWidget);
    expect(find.text('Ma position'), findsNothing);
    expect(find.widgetWithText(SearchBar, 'Matabiau'), findsOneWidget);
  });

  testWidgets('les cartes montrent les badges et l’écart au moins cher', (
    tester,
  ) async {
    await afficher(tester);

    expect(find.byType(StationCard), findsNWidgets(2));
    expect(find.text('Le plus proche'), findsOneWidget);
    expect(find.text('Le moins cher'), findsOneWidget);
    expect(find.text('Meilleur prix'), findsOneWidget);
    expect(find.text('+0,07 €'), findsOneWidget);
  });

  testWidgets('trier par prix décroissant depuis la feuille', (tester) async {
    await afficher(tester);

    await tester.tap(find.byTooltip('Trier'));
    await tester.pumpAndSettle();
    expect(find.text('Trier par'), findsOneWidget);

    await tester.tap(find.text('Prix décroissant'));
    await tester.pumpAndSettle();

    expect(find.text('Trier par'), findsNothing);
    expect(viewModel.tri, TriStations.prixDecroissant);
    expect(
      find.text("2 stations · SP95 · Plus chères d'abord"),
      findsOneWidget,
    );
  });

  group('feuille des filtres', () {
    Future<void> ouvrir(WidgetTester tester) async {
      await afficher(tester);
      await tester.tap(find.byTooltip('Filtres'));
      await tester.pumpAndSettle();
    }

    Finder chip(String texte) => find.widgetWithText(FilterChip, texte);
    bool coche(WidgetTester tester, String texte) =>
        tester.widget<FilterChip>(chip(texte)).selected;

    testWidgets('un seul carburant à la fois et pas de « Tous »', (
      tester,
    ) async {
      await ouvrir(tester);

      expect(chip('Tous'), findsNothing);
      expect(coche(tester, 'SP95'), isTrue);

      await tester.tap(chip('Gazole'));
      await tester.pumpAndSettle();

      expect(coche(tester, 'Gazole'), isTrue);
      expect(coche(tester, 'SP95'), isFalse);
      expect(viewModel.carburant, TypeCarburant.gazole);
    });

    testWidgets('plusieurs services, le bouton compte les stations', (
      tester,
    ) async {
      await ouvrir(tester);
      expect(find.text('Afficher 2 stations'), findsOneWidget);

      await tester.tap(chip('Boutique'));
      await tester.pumpAndSettle();
      expect(coche(tester, 'Boutique'), isTrue);
      expect(find.text('Afficher 1 station'), findsOneWidget);

      await tester.tap(chip('Lavage'));
      await tester.pumpAndSettle();
      expect(coche(tester, 'Boutique'), isTrue);
      expect(coche(tester, 'Lavage'), isTrue);
      expect(find.text('Afficher 0 station'), findsOneWidget);

      await tester.tap(find.text('Réinitialiser'));
      await tester.pumpAndSettle();
      expect(coche(tester, 'Boutique'), isFalse);
      expect(find.text('Afficher 2 stations'), findsOneWidget);
    });

    testWidgets('« Afficher N stations » ferme la feuille', (tester) async {
      await ouvrir(tester);

      await tester.tap(find.text('Afficher 2 stations'));
      await tester.pumpAndSettle();

      expect(find.text('Services'), findsNothing);
    });
  });
}
