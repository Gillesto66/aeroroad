import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../config/api_keys.dart';

class RoutingService {
  // Appelle OpenRouteService pour obtenir la distance routière (en km) entre deux points
  // Nécessite la clé OPEN_ROUTE_SERVICE_API_KEY configurée dans config/api_keys.dart
  // NOTE: Sur web, les requêtes CORS sont bloquées par OpenRouteService.
  // Voir README pour configurer un proxy ou utiliser la version mobile.
    Future<double?> getRouteDistanceKm(
      double lat1, double lon1, double lat2, double lon2,
      {BuildContext? context}) async {
    // Sur web, OpenRouteService ne supporte pas CORS directement
    if (kIsWeb) {
      print(
          'RoutingService: CORS limitée sur web → distance routière indisponible.');
      print(
          'RoutingService: utilisez l\'app mobile ou configurez un proxy côté serveur (voir README).');
      return null;
    }

    final url =
        Uri.parse('https://api.openrouteservice.org/v2/directions/driving-car');
    final body = jsonEncode({
      'coordinates': [
        [lon1, lat1],
        [lon2, lat2]
      ]
    });
    try {
      final resp = await http.post(url,
          headers: {
            'Authorization': OPEN_ROUTE_SERVICE_API_KEY,
            'Content-Type': 'application/json'
          },
          body: body);
      if (resp.statusCode == 200) {
        final data = jsonDecode(resp.body);
        // Parcours standard de la réponse pour extraire la distance en mètres
        final summary = data['features']?[0]?['properties']?['summary'];
        if (summary != null && summary['distance'] != null) {
          double meters = (summary['distance'] as num).toDouble();
          return meters / 1000.0;
        }
      } else {
        print('RoutingService: erreur ${resp.statusCode} ${resp.body}');
        // Cas fréquent : clé API refusée / restreinte
        if (resp.statusCode == 401 || resp.statusCode == 403) {
          if (context != null) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                content: Text(
                    'Erreur routing: clé API invalide ou restreinte (HTTP ${resp.statusCode}). Vérifiez OPEN_ROUTE_SERVICE_API_KEY.')));
          }
        } else {
          if (context != null) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                content: Text(
                    'Erreur routing: HTTP ${resp.statusCode}. Consultez les logs.')));
          }
        }
      }
    } catch (e) {
      // Erreur réseau (proxy, pas de connexion, timeout, etc.)
      print('RoutingService: exception lors de la requête ORS -> $e');
      if (context != null) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text(
                'Erreur réseau lors du calcul d\'itinéraire: ${e.toString()}')));
      }
    }
    return null;
  }
}
