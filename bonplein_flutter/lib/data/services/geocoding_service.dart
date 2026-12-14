import 'dart:math' show ln10, log;

import 'package:bonplein_flutter/domain/models/address_suggestion.dart';
import 'package:bonplein_flutter/domain/models/coordonnees.dart';
import 'package:bonplein_flutter/utils/math_utils.dart';
import 'package:dio/dio.dart';

/// Recherche d'adresses avec l'API de géocodage de l'IGN (data.geopf.fr)
class GeocodingService {
  GeocodingService({Dio? dio})
    : _dio =
          dio ??
          Dio(
            BaseOptions(
              connectTimeout: const Duration(seconds: 10),
              receiveTimeout: const Duration(seconds: 10),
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
        // On en demande plus pour pouvoir retrier selon la distance
        'limit': autour == null ? 5 : 20,
        if (autour != null) ...{
          'lat': autour.latitude,
          'lon': autour.longitude,
        },
      },
    );
    final features = (response.data?['features'] as List<dynamic>?) ?? [];
    final results = [
      for (final f in features.cast<Map<String, dynamic>>()) _parseFeature(f),
    ];
    if (autour == null) return [for (final r in results) r.suggestion];

    // L'API trie surtout sur le texte donc on enlève un peu de score aux
    // adresses lointaines sans que la distance écrase la pertinence
    double rang(({AddressSuggestion suggestion, double score}) r) {
      final km = calculerDistanceKm(
        lat1: autour.latitude,
        lon1: autour.longitude,
        lat2: r.suggestion.latitude,
        lon2: r.suggestion.longitude,
      );
      return r.score - 0.05 * log(1 + km) / ln10;
    }

    results.sort((a, b) => rang(b).compareTo(rang(a)));
    return [for (final r in results.take(5)) r.suggestion];
  }

  ({AddressSuggestion suggestion, double score}) _parseFeature(
    Map<String, dynamic> f,
  ) {
    final properties = f['properties'] as Map<String, dynamic>;
    final geometry = f['geometry'] as Map<String, dynamic>;
    final coordinates = geometry['coordinates'] as List<dynamic>;
    return (
      suggestion: (
        label: _formatLabel(properties),
        longitude: (coordinates[0] as num).toDouble(),
        latitude: (coordinates[1] as num).toDouble(),
      ),
      score: (properties['score'] as num?)?.toDouble() ?? 0,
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
