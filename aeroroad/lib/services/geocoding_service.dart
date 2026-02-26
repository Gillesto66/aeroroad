import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/location_point.dart';

class GeocodingService {
  // Recherche d'adresse via Nominatim (OpenStreetMap)
  Future<List<LocationPoint>> search(String query, {int limit = 5}) async {
    final uri = Uri.parse('https://nominatim.openstreetmap.org/search')
        .replace(queryParameters: {
      'q': query,
      'format': 'json',
      'limit': '$limit',
    });
    final resp = await http.get(uri, headers: {'User-Agent': 'AeroRoad-App/1.0'});
    if (resp.statusCode == 200) {
      final data = jsonDecode(resp.body) as List;
      return data.map((e) => LocationPoint(lat: double.parse(e['lat']), lng: double.parse(e['lon']), label: e['display_name'])).toList();
    }
    return [];
  }
}
