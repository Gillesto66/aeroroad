import 'package:flutter/material.dart';
import '../services/supabase_service.dart';

class HistoryScreen extends StatefulWidget {
  @override
  _HistoryScreenState createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final SupabaseService _supabase = SupabaseService();
  List<Map<String, dynamic>> entries = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() async {
    // récupérer userId depuis le service d'auth
    String userId = _supabase.currentUserId ?? 'anonymous';
    if (userId == 'anonymous') {
      print(
          'HistoryScreen: aucun utilisateur connecté, utilisation de "anonymous"');
    }
    final res = await _supabase.fetchHistory(userId, limit: 10);
    setState(() => entries = res);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Historique des comparaisons')),
      body: entries.isEmpty
          ? Center(child: Text('Aucune comparaison dans l\'historique'))
          : ListView.builder(
              itemCount: entries.length,
              padding: EdgeInsets.all(12),
              itemBuilder: (c, i) {
                final e = entries[i];
                final latA = e['lat_a'] ?? '?';
                final lngA = e['lng_a'] ?? '?';
                final latB = e['lat_b'] ?? '?';
                final lngB = e['lng_b'] ?? '?';
                final label = e['label'] ?? 'Comparaison';
                final distLinear = (e['dist_linear'] ?? 0.0) as dynamic;
                final distRoad = (e['dist_road'] ?? 0.0) as dynamic;
                final createdAt = e['created_at'] ?? '';

                final dLinear =
                    (distLinear is num) ? distLinear.toDouble() : 0.0;
                final dRoad = (distRoad is num) ? distRoad.toDouble() : 0.0;

                return Card(
                  margin: EdgeInsets.only(bottom: 12),
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(label,
                            style: TextStyle(
                                fontSize: 18, fontWeight: FontWeight.bold)),
                        SizedBox(height: 8),
                        Text('Point A: ($latA, $lngA)',
                            style: TextStyle(fontSize: 12, color: Colors.grey)),
                        Text('Point B: ($latB, $lngB)',
                            style: TextStyle(fontSize: 12, color: Colors.grey)),
                        SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Orthodromique',
                                    style: TextStyle(
                                        fontSize: 12, color: Colors.grey)),
                                Text('${dLinear.toStringAsFixed(2)} km',
                                    style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold)),
                              ],
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Routi\u00e8re',
                                    style: TextStyle(
                                        fontSize: 12, color: Colors.grey)),
                                Text('${dRoad.toStringAsFixed(2)} km',
                                    style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold)),
                              ],
                            ),
                          ],
                        ),
                        SizedBox(height: 8),
                        Text('$createdAt',
                            style: TextStyle(
                                fontSize: 10, color: Colors.grey[500])),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
