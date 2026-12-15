import 'package:bonplein_flutter/domain/models/station_service.dart';

/// Services qu'on peut exiger dans les filtres de la liste des stations.
///
/// Les noms de services de l'API sont des textes libres : on les reconnaît
/// avec des mots-clés, comme pour les icônes de la fiche station.
enum ServiceStation {
  boutique(['boutique']),
  toilettes(['toilette']),
  lavage(['lavage']),
  gonflage(['gonflage']),
  dab(['dab', 'distributeur']),
  automate(['automate']);

  const ServiceStation(this.motsCles);

  /// Mots-clés cherchés, en minuscules, dans les services de la station
  final List<String> motsCles;

  /// Vrai si un des services de la station contient un des mots-clés
  bool estProposePar(Station station) {
    for (final service in station.services) {
      final s = service.toLowerCase();
      if (motsCles.any(s.contains)) return true;
    }
    return false;
  }
}
