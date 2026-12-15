import 'package:bonplein_flutter/domain/models/carburant.dart';
import 'package:flutter/material.dart';

/// Affiche la date et l'heure de la dernière mise à jour des prix.
/// L'API donne une date par carburant : on garde la plus récente.
class LastUpdate extends StatelessWidget {
  const LastUpdate({required this.carburants, super.key});

  final List<Carburant> carburants;

  String get _texte {
    DateTime? derniere;
    for (final c in carburants) {
      final maj = c.maj;
      if (maj != null && (derniere == null || maj.isAfter(derniere))) {
        derniere = maj;
      }
    }
    if (derniere == null) return 'Date de mise à jour inconnue';

    String deuxChiffres(int n) => n.toString().padLeft(2, '0');
    final d = derniere.toLocal();
    return 'Mis à jour le ${deuxChiffres(d.day)}/${deuxChiffres(d.month)}/${d.year}'
        ' à ${deuxChiffres(d.hour)}h${deuxChiffres(d.minute)}';
  }

  @override
  Widget build(BuildContext context) {
    final couleur = Theme.of(context).colorScheme.onSurfaceVariant;

    return Row(
      children: [
        Icon(Icons.update, size: 18, color: couleur),
        const SizedBox(width: 8),
        Text(
          _texte,
          style: Theme.of(
            context,
          ).textTheme.bodyMedium?.copyWith(color: couleur),
        ),
      ],
    );
  }
}
