import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/distance_result.dart';
import '../services/supabase_service.dart';

class ShareScreen extends StatefulWidget {
  @override
  _ShareScreenState createState() => _ShareScreenState();
}

class _ShareScreenState extends State<ShareScreen> {
  final SupabaseService _supabase = SupabaseService();
  final TextEditingController _emailCtrl = TextEditingController();
  String? _shareId;
  bool _loading = false;

  void _share(DistanceResult result) async {
    if (_emailCtrl.text.isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Veuillez entrer un email.')));
      return;
    }
    setState(() => _loading = true);
    final userId = _supabase.currentUserId ?? 'anonymous';
    if (userId == 'anonymous') {
      print(
          'ShareScreen: aucun utilisateur connecté, utilisation de "anonymous"');
    }
    final id = await _supabase.shareComparison(
        userId, _emailCtrl.text, result.distLinearKm, result.distRoadKm);
    setState(() {
      _shareId = id;
      _loading = false;
    });
    print('Partage: compar aison partagée avec ID=$id');
  }

  @override
  Widget build(BuildContext context) {
    final DistanceResult? result =
        ModalRoute.of(context)!.settings.arguments as DistanceResult?;
    if (result == null) {
      return Scaffold(
        appBar: AppBar(title: Text('Partager')),
        body: Center(child: Text('Aucun résultat à partager.')),
      );
    }

    // Dans le build de _ShareScreenState...
    return Scaffold(
      appBar: AppBar(title: Text('Partager l\'analyse')),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(24),
        child: Column(
          children: [
            // APPARENCE "TICKET" POUR LE RÉSULTAT
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 15)],
              ),
              child: Column(
                children: [
                  Padding(
                    padding: EdgeInsets.all(20),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _buildMiniInfo("AIR",
                            "${result.distLinearKm.toStringAsFixed(1)} km"),
                        Icon(Icons.compare_arrows, color: Colors.grey),
                        _buildMiniInfo("ROAD",
                            "${result.distRoadKm.toStringAsFixed(1)} km"),
                      ],
                    ),
                  ),
                  // Petite ligne de séparation style ticket
                  Row(
                      children: List.generate(
                          20,
                          (i) => Expanded(
                              child: Container(
                                  color: i % 2 == 0
                                      ? Colors.transparent
                                      : Colors.grey[300],
                                  height: 1)))),
                  Padding(
                    padding: EdgeInsets.all(15),
                    child: Text("ID: Aero-${DateTime.now().millisecond}",
                        style: TextStyle(
                            fontFamily: 'monospace', color: Colors.grey)),
                  )
                ],
              ),
            ),

            SizedBox(height: 40),

            if (_shareId == null) ...[
              // CHAMP EMAIL RE-STYLISÉ
              TextField(
                controller: _emailCtrl,
                decoration: InputDecoration(
                  hintText: "Email du collaborateur",
                  prefixIcon: Icon(Icons.alternate_email),
                  filled: true,
                  fillColor: Colors.grey[100],
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                      borderSide: BorderSide.none),
                ),
              ),
              SizedBox(height: 20),
              _buildShareButton(result),
            ] else ...[
              _buildSuccessSection(),
            ]
          ],
        ),
      ),
    );
  }

  // helper pour mini tickets (utilisé dans build)
  Widget _buildMiniInfo(String label, String value) {
    return Column(
      children: [
        Text(label,
            style: TextStyle(
                fontSize: 10, color: Colors.grey, fontWeight: FontWeight.bold)),
        Text(value,
            style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1A237E))),
      ],
    );
  }

  Widget _buildShareButton(DistanceResult result) {
    return ElevatedButton.icon(
      onPressed: _loading ? null : () => _share(result),
      icon: Icon(Icons.send),
      label: Text(_loading ? 'Envoi...' : 'Envoyer'),
      style: ElevatedButton.styleFrom(minimumSize: Size(double.infinity, 48)),
    );
  }

  Widget _buildSuccessSection() {
    return Column(
      children: [
        Text('Partage réussi !',
            style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.green)),
        SizedBox(height: 12),
        if (_shareId != null) ...[
          SelectableText('ID: $_shareId',
              style: TextStyle(fontFamily: 'monospace')),
          SizedBox(height: 8),
          ElevatedButton.icon(
            onPressed: () {
              Clipboard.setData(ClipboardData(text: _shareId ?? ''));
              ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('ID copié au presse-papiers')));
            },
            icon: Icon(Icons.copy),
            label: Text('Copier ID'),
          )
        ]
      ],
    );
  }

  @override
  void dispose() {
    _emailCtrl.dispose();
    super.dispose();
  }
}
