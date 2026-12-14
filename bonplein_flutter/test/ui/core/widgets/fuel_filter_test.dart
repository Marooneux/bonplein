import 'package:bonplein_flutter/domain/models/type_carburant.dart';
import 'package:bonplein_flutter/ui/core/widgets/fuel_filter.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<List<TypeCarburant?>> choisir(
    WidgetTester tester,
    List<String> boutons, {
    bool afficherTous = true,
  }) async {
    final choisis = <TypeCarburant?>[];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: FuelFilter(
            afficherTous: afficherTous,
            onFuelSelected: choisis.add,
          ),
        ),
      ),
    );
    for (final bouton in boutons) {
      // La liste défile horizontalement et ne construit que les boutons visibles
      await tester.scrollUntilVisible(
        find.text(bouton),
        100,
        scrollable: find.byType(Scrollable),
      );
      await tester.tap(find.text(bouton));
      await tester.pump();
    }
    return choisis;
  }

  testWidgets('chaque bouton donne son carburant, « Tous » donne null', (
    tester,
  ) async {
    final choisis = await choisir(tester, [
      'SP95',
      'SP95-E10',
      'SP98',
      'Gazole',
      'E85',
      'GPL-c',
      'Tous',
    ]);

    expect(choisis, [
      TypeCarburant.sp95,
      TypeCarburant.e10,
      TypeCarburant.sp98,
      TypeCarburant.gazole,
      TypeCarburant.e85,
      TypeCarburant.gplc,
      null,
    ]);
  });

  testWidgets('sans « Tous » le bouton n’est pas affiché', (tester) async {
    await choisir(tester, const [], afficherTous: false);

    expect(find.text('Tous'), findsNothing);
  });
}
