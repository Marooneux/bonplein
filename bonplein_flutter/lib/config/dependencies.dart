import 'package:bonplein_flutter/data/repositories/auth_repository.dart';
import 'package:bonplein_flutter/data/repositories/http_auth_repository.dart';
import 'package:bonplein_flutter/data/repositories/station_service_repository.dart';
import 'package:bonplein_flutter/data/services/geocoding_service.dart';
import 'package:bonplein_flutter/data/services/location_service.dart';

/// Repositories et services de l'application, créés une seule fois au
/// démarrage puis passés aux écrans par le routeur.
///
/// Les tests passent leurs propres faux à la place.
class AppDependencies {
  AppDependencies({
    StationServiceRepository? stationRepository,
    AuthRepository? authRepository,
    GeocodingService? geocoding,
    LocationService? location,
  }) : stationRepository = stationRepository ?? StationServiceRepository(),
       authRepository = authRepository ?? HttpAuthRepository(),
       geocoding = geocoding ?? GeocodingService(),
       location = location ?? LocationService();

  final StationServiceRepository stationRepository;
  final AuthRepository authRepository;
  final GeocodingService geocoding;
  final LocationService location;
}
