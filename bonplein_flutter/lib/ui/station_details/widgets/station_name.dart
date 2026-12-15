import 'package:bonplein_flutter/domain/models/station_service.dart';
import 'package:flutter/material.dart';

/// Logo, nom et adresse de la station
class StationName extends StatelessWidget {
  const StationName({required this.station, super.key});

  final Station station;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          // Logo à gauche
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: scheme.primaryContainer,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              Icons.local_gas_station,
              size: 36,
              color: scheme.onPrimaryContainer,
            ),
          ),
          const SizedBox(width: 16),

          // Nom et adresse à droite
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(station.nom, style: textTheme.titleLarge),
                const SizedBox(height: 8),
                Text(
                  '${station.adresse}, ${station.codePostal} ${station.ville}',
                  style: textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
