import 'package:flutter/material.dart';

class FuelFilter extends StatefulWidget {
  final ValueChanged<String?>? onFuelSelected;
  final String carburantInitial;
  final bool afficherTous;

  const FuelFilter({
    super.key,
    this.onFuelSelected,
    this.carburantInitial = 'Tous',
    this.afficherTous = true,
  });

  @override
  State<FuelFilter> createState() => _FuelFilterState();
}

class _FuelFilterState extends State<FuelFilter> {
  late final List<String> carburants = [
    if (widget.afficherTous) 'Tous',
    'SP95',
    'SP95-E10',
    'SP98',
    'Gazole',
    'E85',
    'GPL-c',
  ];

  late String carburantSelectionne = widget.carburantInitial;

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
            label: Text(carburant),
            selected: carburant == carburantSelectionne,
            showCheckmark: false,
            onSelected: (_) {
              setState(() {
                carburantSelectionne = carburant;
              });

              widget.onFuelSelected?.call(
                carburant == 'Tous' ? null : carburant,
              );
            },
          );
        },
      ),
    );
  }
}
