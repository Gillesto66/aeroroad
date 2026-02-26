import 'package:flutter/material.dart';
import 'dart:convert';
import '../services/supabase_service.dart';

class ReceivedSharesScreen extends StatefulWidget {
  @override
  _ReceivedSharesScreenState createState() => _ReceivedSharesScreenState();
}

class _ReceivedSharesScreenState extends State<ReceivedSharesScreen> {
  final SupabaseService _supabase = SupabaseService();
  List<Map<String, dynamic>> shares = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() async {
    // récupérer l'email du user connecté
    final userEmail = _supabase.currentUserEmail ?? 'anonymous@example.com';
    if (userEmail == 'anonymous@example.com') {
      print(
          'ReceivedSharesScreen: aucun utilisateur connecté, aucun partage récupéré.');
      setState(() {
        shares = [];
        _loading = false;
      });
      return;
    }
    final res = await _supabase.fetchReceivedShares(userEmail, limit: 50);
    setState(() {
      shares = res;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Partages reçus')),
      body: _loading
          ? Center(child: CircularProgressIndicator())
          : shares.isEmpty
              ? Center(
                  child: Text('Aucun partage reçu.',
                      style: TextStyle(fontSize: 16, color: Colors.grey)))
              : ListView.builder(
                  itemCount: shares.length,
                  padding: EdgeInsets.all(12),
                  itemBuilder: (c, i) {
                    final share = shares[i];
                    final id = share['id'] ?? '?';
                    final senderEmail = share['sender_email'] ?? 'Inconnu';
                    final createdAt = share['created_at'] ?? '';
                    final distDataJson = share['distance_data_json'] as dynamic;

                    double distLinear = 0.0;
                    double distRoad = 0.0;

                    if (distDataJson is String) {
                      try {
                        final parsed =
                            jsonDecode(distDataJson) as Map<String, dynamic>;
                        distLinear = (parsed['dist_linear'] ?? 0.0).toDouble();
                        distRoad = (parsed['dist_road'] ?? 0.0).toDouble();
                      } catch (_) {}
                    } else if (distDataJson is Map) {
                      distLinear =
                          ((distDataJson['dist_linear'] ?? 0.0) as dynamic)
                              .toDouble();
                      distRoad = ((distDataJson['dist_road'] ?? 0.0) as dynamic)
                          .toDouble();
                    }

                    return Card(
                      margin: EdgeInsets.only(bottom: 12),
                      child: Padding(
                        padding: EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('De: $senderEmail',
                                style: TextStyle(
                                    fontSize: 14, fontWeight: FontWeight.bold)),
                            SizedBox(height: 8),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('Orthodromique',
                                        style: TextStyle(
                                            fontSize: 12, color: Colors.grey)),
                                    Text('${distLinear.toStringAsFixed(2)} km',
                                        style: TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold)),
                                  ],
                                ),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('Routière',
                                        style: TextStyle(
                                            fontSize: 12, color: Colors.grey)),
                                    Text('${distRoad.toStringAsFixed(2)} km',
                                        style: TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold)),
                                  ],
                                ),
                              ],
                            ),
                            SizedBox(height: 8),
                            Text('ID: $id',
                                style: TextStyle(
                                    fontSize: 10, color: Colors.grey[500])),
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
