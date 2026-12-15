import 'package:bonplein_flutter/domain/models/type_carburant.dart';
import 'package:flutter/material.dart';

/// Texte du bouton de chaque carburant
extension LibelleCarburant on TypeCarburant {
  /// Ordre des boutons de carburant dans l'application
  static const List<TypeCarburant> ordre = [
    TypeCarburant.sp95,
    TypeCarburant.e10,
    TypeCarburant.sp98,
    TypeCarburant.gazole,
    TypeCarburant.e85,
    TypeCarburant.gplc,
  ];

  String get libelle => switch (this) {
    TypeCarburant.sp95 => 'SP95',
    TypeCarburant.e10 => 'SP95-E10',
    TypeCarburant.sp98 => 'SP98',
    TypeCarburant.gazole => 'Gazole',
    TypeCarburant.e85 => 'E85',
    TypeCarburant.gplc => 'GPL-c',
  };
}

/// Boutons de choix des carburants de la carte, plusieurs à la fois.
/// Aucun bouton coché veut dire tous les carburants.
class FuelFilter extends StatefulWidget {
  const FuelFilter({
    this.onChanged,
    this.selectionInitiale = const {},
    super.key,
  });

  /// Appelée avec les carburants cochés, vide pour tous
  final ValueChanged<Set<TypeCarburant>>? onChanged;
  final Set<TypeCarburant> selectionInitiale;

  @override
  State<FuelFilter> createState() => _FuelFilterState();
}

class _FuelFilterState extends State<FuelFilter> {
  late final Set<TypeCarburant> _selection = {...widget.selectionInitiale};

  void _toggle(TypeCarburant carburant, {required bool coche}) {
    setState(() {
      if (coche) {
        _selection.add(carburant);
      } else {
        _selection.remove(carburant);
      }
    });
    widget.onChanged?.call(Set.unmodifiable(_selection));
  }

  @override
  Widget build(BuildContext context) {
    const carburants = LibelleCarburant.ordre;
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

          return FilterChip(
            label: Text(carburant.libelle),
            selected: _selection.contains(carburant),
            onSelected: (coche) => _toggle(carburant, coche: coche),
          );
        },
      ),
    );
  }
}
