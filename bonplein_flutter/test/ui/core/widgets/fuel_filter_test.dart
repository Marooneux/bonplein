import 'package:bonplein_flutter/domain/models/type_carburant.dart';
import 'package:bonplein_flutter/ui/core/widgets/fuel_filter.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late List<Set<TypeCarburant>> choix;

  Future<void> afficher(WidgetTester tester) async {
    choix = [];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: FuelFilter(onChanged: choix.add)),
      ),
    );
  }

  Future<void> toucher(WidgetTester tester, String bouton) async {
    // La liste défile horizontalement et ne construit que les boutons visibles
    await tester.scrollUntilVisible(
      find.text(bouton),
      100,
      scrollable: find.byType(Scrollable),
    );
    await tester.tap(find.text(bouton));
    await tester.pump();
  }

  testWidgets('des FilterChip, sans bouton « Tous », aucun coché au départ', (
    tester,
  ) async {
    await afficher(tester);

    expect(find.text('Tous'), findsNothing);
    final chips = tester.widgetList<FilterChip>(find.byType(FilterChip));
    expect(chips, isNotEmpty);
    expect(chips.every((c) => !c.selected), isTrue);
  });

  testWidgets('plusieurs carburants peuvent être cochés', (tester) async {
    await afficher(tester);

    await toucher(tester, 'SP95');
    await toucher(tester, 'Gazole');
    await toucher(tester, 'GPL-c');

    expect(choix.last, {
      TypeCarburant.sp95,
      TypeCarburant.gazole,
      TypeCarburant.gplc,
    });
  });

  testWidgets('décocher le dernier carburant revient à tous les carburants', (
    tester,
  ) async {
    await afficher(tester);

    await toucher(tester, 'SP98');
    await toucher(tester, 'SP98');

    expect(choix, [
      {TypeCarburant.sp98},
      <TypeCarburant>{},
    ]);
  });

  testWidgets('chaque bouton donne son carburant', (tester) async {
    await afficher(tester);

    for (final carburant in LibelleCarburant.ordre) {
      await toucher(tester, carburant.libelle);
    }

    expect(choix.last, TypeCarburant.values.toSet());
  });
}
