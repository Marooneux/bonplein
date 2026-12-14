import 'package:bonplein_flutter/domain/models/type_carburant.dart';
import 'package:flutter/material.dart';

/// Texte du bouton de chaque carburant
extension LibelleCarburant on TypeCarburant {
  String get libelle => switch (this) {
    TypeCarburant.sp95 => 'SP95',
    TypeCarburant.e10 => 'SP95-E10',
    TypeCarburant.sp98 => 'SP98',
    TypeCarburant.gazole => 'Gazole',
    TypeCarburant.e85 => 'E85',
    TypeCarburant.gplc => 'GPL-c',
  };
}

/// Boutons de choix du carburant, avec « Tous » (null) si [afficherTous]
class FuelFilter extends StatefulWidget {
  const FuelFilter({
    this.onFuelSelected,
    this.carburantInitial,
    this.afficherTous = true,
    super.key,
  });

  /// Appelée avec le carburant choisi, ou null pour « Tous »
  final ValueChanged<TypeCarburant?>? onFuelSelected;
  final TypeCarburant? carburantInitial;
  final bool afficherTous;

  @override
  State<FuelFilter> createState() => _FuelFilterState();
}

class _FuelFilterState extends State<FuelFilter> {
  /// Dans l'ordre des boutons ; null = « Tous »
  late final List<TypeCarburant?> carburants = [
    if (widget.afficherTous) null,
    TypeCarburant.sp95,
    TypeCarburant.e10,
    TypeCarburant.sp98,
    TypeCarburant.gazole,
    TypeCarburant.e85,
    TypeCarburant.gplc,
  ];

  late TypeCarburant? carburantSelectionne = widget.carburantInitial;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: carburants.length + 1,
        separatorBuilder: (context, index) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          if (index == carburants.length) {
            return IconButton.filledTonal(
              tooltip: 'Filtres',
              visualDensity: VisualDensity.compact,
              onPressed: () {
                // TODO : ouvrir les filtres avancés
              },
              icon: const Icon(Icons.tune),
            );
          }
          final carburant = carburants[index];

          return ChoiceChip(
            label: Text(carburant?.libelle ?? 'Tous'),
            selected: carburant == carburantSelectionne,
            showCheckmark: false,
            onSelected: (_) {
              setState(() {
                carburantSelectionne = carburant;
              });

              widget.onFuelSelected?.call(carburant);
            },
          );
        },
      ),
    );
  }
}
