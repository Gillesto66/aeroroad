import 'package:flutter_dotenv/flutter_dotenv.dart';

// Charge les clés Supabase depuis le fichier .env
// Si non trouvées, retourne des valeurs par défaut pour utiliser le fallback local
String get SUPABASE_URL {
  final url = dotenv.env['SUPABASE_URL'] ?? '';
  if (url.isEmpty) {
    print(
        '⚠ Config: SUPABASE_URL non trouvée dans .env — utilisation du fallback local uniquement.');
  }
  return url;
}

String get SUPABASE_ANON_KEY {
  final key = dotenv.env['SUPABASE_ANON_KEY'] ?? '';
  if (key.isEmpty) {
    print(
        '⚠ Config: SUPABASE_ANON_KEY non trouvée dans .env — utilisation du fallback local uniquement.');
  }
  return key;
}
