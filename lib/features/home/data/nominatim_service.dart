import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

/// A single place result returned by Nominatim.
class PlaceResult {
  final String displayName; // full name
  final String fullAddress; // Subtitle address
  final double lat;
  final double lng;

  const PlaceResult({
    required this.displayName,
    required this.fullAddress,
    required this.lat,
    required this.lng,
  });

  LatLng get latLng => LatLng(lat, lng);

  factory PlaceResult.fromJson(Map<String, dynamic> json) {
    final parts = (json['display_name'] as String).split(',');
    // First 1-2 parts → short title; rest → address
    final title = parts.take(2).join(',').trim();
    final address = parts.skip(2).join(',').trim();
    return PlaceResult(
      displayName: title,
      fullAddress: address.isNotEmpty ? address : parts.first.trim(),
      lat: double.parse(json['lat'] as String),
      lng: double.parse(json['lon'] as String),
    );
  }
}

/// Free geocoding via Nominatim (OpenStreetMap) — no API key required.
///
/// ⚠️ Production note: Nominatim's usage policy requires a valid User-Agent
/// and limits to ~1 req/sec. The debounce in the UI layer handles this.
class NominatimService {
  static const _baseUrl = 'https://nominatim.openstreetmap.org/search';
  static const _userAgent = 'NxtRide/1.0 (com.nxtride.app)';

  /// Search for places matching [query].
  /// Optionally bias results toward [userLocation] using viewbox.
  static Future<List<PlaceResult>> searchPlaces(
    String query, {
    LatLng? userLocation,
  }) async {
    if (query.trim().isEmpty) return [];

    final params = <String, String>{
      'q': query.trim(),
      'format': 'json',
      'addressdetails': '1',
      'limit': '8',
      'dedupe': '1',
    };

    // Bias results toward the user's area (optional, improves local relevance)
    if (userLocation != null) {
      final lat = userLocation.latitude;
      final lng = userLocation.longitude;
      final delta = 1.5; // ~150km viewbox
      params['viewbox'] =
          '${lng - delta},${lat + delta},${lng + delta},${lat - delta}';
      params['bounded'] = '0'; // Don't restrict, but prefer viewbox
    }

    final uri = Uri.parse(_baseUrl).replace(queryParameters: params);

    try {
      final response = await http.get(
        uri,
        headers: {
          'User-Agent': _userAgent,
          'Accept-Language': 'en',
        },
      ).timeout(const Duration(seconds: 8));

      if (response.statusCode != 200) return [];

      final data = jsonDecode(response.body) as List<dynamic>;
      return data
          .map((e) => PlaceResult.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  /// Reverse geocode a [LatLng] to a human-readable address.
  static Future<PlaceResult?> reverseGeocode(LatLng point) async {
    final uri = Uri.parse('https://nominatim.openstreetmap.org/reverse').replace(
      queryParameters: {
        'lat': point.latitude.toString(),
        'lon': point.longitude.toString(),
        'format': 'json',
      },
    );
    try {
      final response = await http.get(
        uri,
        headers: {'User-Agent': _userAgent, 'Accept-Language': 'en'},
      ).timeout(const Duration(seconds: 8));

      if (response.statusCode != 200) return null;
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      // Reverse geocode response uses same display_name structure
      return PlaceResult.fromJson({
        'display_name': data['display_name'],
        'lat': data['lat'],
        'lon': data['lon'],
      });
    } catch (_) {
      return null;
    }
  }
}
