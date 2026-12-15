import 'package:bonplein_flutter/domain/models/address_suggestion.dart';
import 'package:bonplein_flutter/domain/models/coordonnees.dart';
import 'package:dio/dio.dart';

/// Recherche d'adresses avec l'API de géocodage de l'IGN (data.geopf.fr)
class GeocodingService {
  GeocodingService({Dio? dio})
    : _dio =
          dio ??
          Dio(
            BaseOptions(
              connectTimeout: const Duration(seconds: 5),
              receiveTimeout: const Duration(seconds: 5),
            ),
          );

  final Dio _dio;

  /// Jusqu'à 5 adresses pour [query]. Avec [autour], les adresses proches
  /// passent devant à pertinence égale.
  Future<List<AddressSuggestion>> rechercher(
    String query, {
    Coordonnees? autour,
  }) async {
    final response = await _dio.get<Map<String, dynamic>>(
      'https://data.geopf.fr/geocodage/search',
      queryParameters: {
        'q': query,
        'limit': 5,
        // L'API met déjà en avant les adresses proches de cette position
        if (autour != null) ...{
          'lat': autour.latitude,
          'lon': autour.longitude,
        },
      },
    );
    final features = (response.data?['features'] as List<dynamic>?) ?? [];
    return [
      for (final f in features.cast<Map<String, dynamic>>()) _parseFeature(f),
    ];
  }

  AddressSuggestion _parseFeature(Map<String, dynamic> f) {
    final properties = f['properties'] as Map<String, dynamic>;
    final geometry = f['geometry'] as Map<String, dynamic>;
    final coordinates = geometry['coordinates'] as List<dynamic>;
    return (
      label: _formatLabel(properties),
      longitude: (coordinates[0] as num).toDouble(),
      latitude: (coordinates[1] as num).toDouble(),
    );
  }

  /// "8 Boulevard du Port, 80000, Amiens" au lieu de
  /// "8 Boulevard du Port 80000 Amiens"
  String _formatLabel(Map<String, dynamic> properties) {
    final name = properties['name'] as String?;
    final postcode = properties['postcode'] as String?;
    final city = properties['city'] as String?;
    // Un Set pour éviter "Amiens, 80000, Amiens" quand on cherche une ville
    final parts = <String?>{
      name,
      postcode,
      city,
    }.whereType<String>().where((p) => p.isNotEmpty);
    if (parts.isEmpty) return properties['label'] as String? ?? '';
    return parts.join(', ');
  }
}
