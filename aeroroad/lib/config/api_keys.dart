import 'package:flutter_dotenv/flutter_dotenv.dart';

// Charge la clé OpenRouteService depuis le fichier .env
// Si non trouvée, retourne une valeur par défaut (vide)
String get OPEN_ROUTE_SERVICE_API_KEY {
  final key = dotenv.env['OPEN_ROUTE_SERVICE_API_KEY'] ?? '';
  if (key.isEmpty) {
    print(
        '⚠ Config: OPEN_ROUTE_SERVICE_API_KEY non trouvée dans .env — l\'application fonctionnera sans API routing.');
  }
  return key;
}
