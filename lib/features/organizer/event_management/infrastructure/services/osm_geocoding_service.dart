import 'package:dio/dio.dart';
import 'package:latlong2/latlong.dart';

/// A place found on, or picked from, the map.
class PickedLocation {
  const PickedLocation({
    required this.address,
    required this.latitude,
    required this.longitude,
  });

  final String address;
  final double latitude;
  final double longitude;

  LatLng get latLng => LatLng(latitude, longitude);
}

/// Search and reverse-geocoding on OpenStreetMap's free Nominatim service.
///
/// Nominatim's usage policy asks for an identifying User-Agent and at most one
/// request per second, so callers should debounce.
class OsmGeocodingService {
  OsmGeocodingService()
      : _dio = Dio(
          BaseOptions(
            baseUrl: 'https://nominatim.openstreetmap.org',
            connectTimeout: const Duration(seconds: 10),
            receiveTimeout: const Duration(seconds: 10),
            headers: const {
              'User-Agent': 'EthioEvents/1.0 (event organizer app)',
              'Accept-Language': 'en',
            },
          ),
        );

  final Dio _dio;

  /// Places matching [query], most relevant first. Biased to Ethiopia.
  Future<List<PickedLocation>> search(String query) async {
    final text = query.trim();
    if (text.length < 3) return const [];
    final response = await _dio.get<List<dynamic>>(
      '/search',
      queryParameters: {
        'q': text,
        'format': 'jsonv2',
        'limit': 6,
        'countrycodes': 'et',
      },
    );
    return (response.data ?? const [])
        .whereType<Map<String, dynamic>>()
        .map((item) {
      final lat = double.tryParse('${item['lat']}');
      final lon = double.tryParse('${item['lon']}');
      if (lat == null || lon == null) return null;
      return PickedLocation(
        address: '${item['display_name'] ?? text}',
        latitude: lat,
        longitude: lon,
      );
    }).whereType<PickedLocation>().toList();
  }

  /// A readable address for [point], or null when none is found.
  Future<String?> reverse(LatLng point) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/reverse',
      queryParameters: {
        'lat': point.latitude,
        'lon': point.longitude,
        'format': 'jsonv2',
        'zoom': 18,
      },
    );
    final name = response.data?['display_name'];
    return name is String && name.isNotEmpty ? name : null;
  }
}
