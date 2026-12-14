import 'package:flutter/material.dart';

/// Choix du tri de la liste : par distance ou par prix
class StationSortBar extends StatelessWidget {
  const StationSortBar({
    required this.triParPrix,
    required this.onTriChanged,
    super.key,
  });

  final bool triParPrix; // false = distance, true = prix
  final ValueChanged<bool> onTriChanged;

  @override
  Widget build(BuildContext context) {
    return SegmentedButton<bool>(
      showSelectedIcon: false,
      segments: const [
        ButtonSegment<bool>(
          value: false,
          icon: Icon(Icons.near_me_outlined),
          label: Text('Distance'),
        ),
        ButtonSegment<bool>(
          value: true,
          icon: Icon(Icons.euro),
          label: Text('Prix'),
        ),
      ],
      selected: {triParPrix},
      onSelectionChanged: (s) => onTriChanged(s.first),
    );
  }
}
