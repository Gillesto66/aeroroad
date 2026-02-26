import 'dart:convert';
import 'package:uuid/uuid.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../config/supabase_config.dart';
import '../models/history_entry.dart';
import '../utils/constants.dart';

// Service Supabase avec fallback local (SharedPreferences) pour l'historique.
// Remarques :
// - Remplissez `lib/config/supabase_config.dart` pour utiliser Supabase réel.
// - Les appels Supabase sont enveloppés en try/catch : si l'API installée diffère,
//   l'application continuera à fonctionner localement.
class SupabaseService {
  static final SupabaseService _instance = SupabaseService._internal();
  late SupabaseClient client;

  factory SupabaseService() => _instance;

  SupabaseService._internal(); // ne crée pas encore de client

  Future<void> init() async {
    // Initialise Supabase si les clés sont fournies. Sinon, on continue avec le fallback local.
    try {
      if (SUPABASE_URL.isNotEmpty &&
          SUPABASE_ANON_KEY.isNotEmpty &&
          !SUPABASE_URL.contains('your-project')) {
        print('Supabase: initialisation en cours...');
        await Supabase.initialize(
            url: SUPABASE_URL,
            anonKey: SUPABASE_ANON_KEY,
            authOptions: const FlutterAuthClientOptions(
              authFlowType: AuthFlowType
                  .implicit, // éviter le PKCE qui requiert asyncStorage
            ));
        client = Supabase.instance.client;
        print('Supabase: initialisé et client assigné.');
      } else {
        print(
            'Supabase: clés non configurées — utilisation du fallback local.');
        client = SupabaseClient(SUPABASE_URL, SUPABASE_ANON_KEY);
      }
    } catch (e) {
      print('Supabase: erreur d\'initialisation — fallback local activé : $e');
      client = SupabaseClient(SUPABASE_URL, SUPABASE_ANON_KEY);
    }
  }

  // Tentative d'inscription utilisateur via Supabase si possible.
  // Retourne true si l'appel a été effectué sans exception (ne garantit pas la réussite serveur).
  Future<bool> signUp(String email, String password) async {
    try {
      // Utilisation de l'API actuelle de supabase_flutter
      await client.auth.signUp(email: email, password: password);
      print('Supabase: signup réussi.');
      return true;
    } catch (e) {
      print('Supabase: signup échoué — $e');
      return false;
    }
  }

  // Tentative de connexion utilisateur. Retourne true si l'appel n'a pas levé d'exception.
  Future<bool> signIn(String email, String password) async {
    try {
      await client.auth.signInWithPassword(email: email, password: password);
      print('Supabase: connexion réussie.');
      return true;
    } catch (e) {
      print('Supabase: connexion échouée — $e');
      return false;
    }
  }

  Future<void> signOut() async {
    try {
      await client.auth.signOut();
      print('Supabase: signOut exécutée.');
    } catch (e) {
      print(
          'Supabase: signOut a échoué (ou non supportée par la version du client) — $e');
    }
  }

  /// Retourne l'ID de l'utilisateur actuellement connecté, ou null s'il n'y en a pas.
  String? get currentUserId => client.auth.currentUser?.id;

  /// Retourne l'email de l'utilisateur actuellement connecté, ou null si absent.
  String? get currentUserEmail => client.auth.currentUser?.email;

  // Sauvegarde locale de l'historique (SharedPreferences) pour assurer la compatibilité
  // même sans backend configuré. La clé est `history_<userId>`.
  Future<void> saveHistoryLocal(String userId, HistoryEntry entry) async {
    final prefs = await SharedPreferences.getInstance();
    final key = 'history_$userId';
    final raw = prefs.getStringList(key) ?? [];
    final List<String> list = List.from(raw);
    list.insert(0, jsonEncode(entry.toJson()));
    if (list.length > HISTORY_LIMIT)
      list.removeRange(HISTORY_LIMIT, list.length);
    await prefs.setStringList(key, list);
    print('Historique: entrée sauvegardée localement (user=$userId).');
  }

  Future<List<Map<String, dynamic>>> fetchHistoryLocal(String userId,
      {int limit = HISTORY_LIMIT}) async {
    final prefs = await SharedPreferences.getInstance();
    final key = 'history_$userId';
    final raw = prefs.getStringList(key) ?? [];
    final trimmed = raw.take(limit).toList();
    return trimmed
        .map((s) => Map<String, dynamic>.from(jsonDecode(s) as Map))
        .toList();
  }

  // Méthodes publiques exposées: essayent d'utiliser Supabase si possible,
  // sinon basculent sur le stockage local.
  Future<void> saveHistory(String userId, HistoryEntry entry) async {
    // Tenter Supabase, sinon sauvegarde locale
    try {
      if (SUPABASE_URL.isNotEmpty && !SUPABASE_URL.contains('your-project')) {
        // ESSAYE d'insérer dans Supabase — enveloppé pour éviter crash si la version diffère
        try {
          await (client.from('history') as dynamic).insert(entry.toJson());
          print('Historique: entrée sauvegardée sur Supabase.');
          return;
        } catch (e) {
          print('Historique Supabase: insertion échouée — $e');
        }
      }
    } catch (e) {
      print('Historique: erreur Supabase non fatale — $e');
    }
    await saveHistoryLocal(userId, entry);
  }

  Future<List<Map<String, dynamic>>> fetchHistory(String userId,
      {int limit = HISTORY_LIMIT}) async {
    try {
      if (SUPABASE_URL.isNotEmpty && !SUPABASE_URL.contains('your-project')) {
        try {
          // Tentative d'appel Supabase (dynamic pour compatibilité)
          // Utiliser le paramètre `ascending` (nommé) plutôt que `options` —
          // certaines versions du client Postgrest attendent `ascending`.
          final res = await (client.from('history') as dynamic)
              .select()
              .eq('user_id', userId)
              .order('created_at', ascending: false)
              .limit(limit);
          // Si la réponse ressemble à une liste
          if (res != null) {
            try {
              return List<Map<String, dynamic>>.from(res as List);
            } catch (_) {}
          }
        } catch (e) {
          print('Historique Supabase: lecture échouée — $e');
        }
      }
    } catch (e) {
      print('Historique: erreur lors de la lecture Supabase — $e');
    }
    return await fetchHistoryLocal(userId, limit: limit);
  }

  // Partage : crée une entrée dans la table 'shares' avec un ID unique
  Future<String?> shareComparison(String userId, String receiverEmail,
      double distLinearKm, double distRoadKm) async {
    final shareId = const Uuid().v4(); // Générer ID unique
    final data = {
      'id': shareId,
      'sender_id': userId,
      'receiver_email': receiverEmail,
      'distance_data_json': jsonEncode({
        'dist_linear': distLinearKm,
        'dist_road': distRoadKm,
      }),
      'created_at': DateTime.now().toIso8601String(),
    };

    try {
      if (SUPABASE_URL.isNotEmpty && !SUPABASE_URL.contains('your-project')) {
        try {
          await (client.from('shares') as dynamic).insert(data);
          print('Partage Supabase: partage créé avec ID=$shareId.');
          return shareId;
        } catch (e) {
          print('Partage Supabase: insertion échouée — $e');
        }
      }
    } catch (e) {
      print('Partage: erreur Supabase non fatale — $e');
    }
    // Fallback local
    await _saveShareLocal(userId, shareId, data);
    return shareId;
  }

  Future<void> _saveShareLocal(
      String userId, String shareId, Map<String, dynamic> data) async {
    final prefs = await SharedPreferences.getInstance();
    final key = 'shares_sent_$userId';
    final raw = prefs.getStringList(key) ?? [];
    raw.insert(0, jsonEncode(data));
    if (raw.length > 50) raw.removeRange(50, raw.length); // Limite 50
    await prefs.setStringList(key, raw);
    print('Partage local: partage sauvegardé localement.');
  }

  // Récupérer les partages reçus pour cet utilisateur (par email)
  Future<List<Map<String, dynamic>>> fetchReceivedShares(String userEmail,
      {int limit = 50}) async {
    try {
      if (SUPABASE_URL.isNotEmpty && !SUPABASE_URL.contains('your-project')) {
        try {
          final res = await (client.from('shares') as dynamic)
              .select()
              .eq('receiver_email', userEmail)
              .order('created_at', ascending: false)
              .limit(limit);
          if (res != null) {
            try {
              return List<Map<String, dynamic>>.from(res as List);
            } catch (_) {}
          }
        } catch (e) {
          print('Partages reçus Supabase: lecture échouée — $e');
        }
      }
    } catch (e) {
      print('Partages: erreur Supabase non fatale — $e');
    }
    // Fallback : récupérer l'email depuis SharedPreferences s'il a été stocké
    // Pour MVP, c'est optionnel
    return [];
  }
}
