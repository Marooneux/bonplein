import 'package:bonplein_flutter/data/services/geocoding_service.dart';
import 'package:bonplein_flutter/domain/models/address_suggestion.dart';
import 'package:bonplein_flutter/domain/models/coordonnees.dart';

/// Géocodage qui renvoie des adresses fixes sans appeler l'API
class FakeGeocodingService extends GeocodingService {
  FakeGeocodingService({this.adresses = const []});

  final List<AddressSuggestion> adresses;
  final List<String> recherches = [];

  @override
  Future<List<AddressSuggestion>> rechercher(
    String query, {
    Coordonnees? autour,
  }) async {
    recherches.add(query);
    return adresses;
  }
}
