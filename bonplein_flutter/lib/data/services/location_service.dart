import 'package:bonplein_flutter/domain/models/coordonnees.dart';
import 'package:bonplein_flutter/domain/models/location_problem.dart';
import 'package:geolocator/geolocator.dart';

/// Résultat d'une lecture du GPS
sealed class LocationResult {
  const LocationResult();
}

final class LocationFound extends LocationResult {
  const LocationFound(this.position);
  final Coordonnees position;
}

final class LocationUnavailable extends LocationResult {
  const LocationUnavailable(this.problem);
  final LocationProblem problem;
}

/// Accès au GPS du téléphone : autorisation, position et réglages
class LocationService {
  /// Lit la position, en demandant l'autorisation si besoin
  Future<LocationResult> positionActuelle() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        return const LocationUnavailable(LocationProblem.servicesDisabled);
      }
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied) {
        return const LocationUnavailable(LocationProblem.denied);
      }
      if (permission == LocationPermission.deniedForever) {
        return const LocationUnavailable(LocationProblem.deniedForever);
      }
      final p = await Geolocator.getCurrentPosition().timeout(
        const Duration(seconds: 15),
      );
      return LocationFound((latitude: p.latitude, longitude: p.longitude));
    } on Exception {
      return const LocationUnavailable(LocationProblem.unavailable);
    }
  }

  /// Ouvre l'écran du téléphone qui corrige [probleme] : les réglages de
  /// localisation si elle est coupée, sinon les réglages de l'app
  Future<void> ouvrirReglages(LocationProblem probleme) async {
    if (probleme == LocationProblem.servicesDisabled) {
      await Geolocator.openLocationSettings();
    } else {
      await Geolocator.openAppSettings();
    }
  }
}
