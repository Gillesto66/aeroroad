import 'package:flutter/material.dart';
import '../models/distance_result.dart';
import '../widgets/distance_card.dart';

class ComparisonScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final DistanceResult? result =
        ModalRoute.of(context)!.settings.arguments as DistanceResult?;

    // Calcul du ratio de détour pour le copywriting
    double detour = 0;
    if (result != null && result.distLinearKm > 0) {
      detour = ((result.distRoadKm / result.distLinearKm) - 1) * 100;
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('Analyse du trajet',
            style: TextStyle(fontWeight: FontWeight.bold)),
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: Color(0xFF1A237E),
      ),
      body: result == null
          ? Center(child: Text('Aucun résultat'))
          : Padding(
              padding: EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: 20),
                  Text("Résultats de l'analyse",
                      style:
                          TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                  SizedBox(height: 10),
                  Text(
                      "Voici l'écart entre votre trajectoire théorique et réelle.",
                      style: TextStyle(color: Colors.grey[600])),
                  SizedBox(height: 30),

                  // Utilisation du widget DistanceCard mis à jour précédemment
                  DistanceCard(
                    title: 'Ligne directe (Air)',
                    distanceKm: result.distLinearKm,
                    icon: Icons.flight_takeoff,
                  ),
                  DistanceCard(
                    title: 'Itinéraire optimal (Route)',
                    distanceKm: result.distRoadKm,
                    icon: Icons.directions_car,
                  ),

                  SizedBox(height: 30),

                  // WIDGET DE RATIO (Nouveau)
                  Container(
                    padding: EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Color(0xFF1A237E).withOpacity(0.05),
                      borderRadius: BorderRadius.circular(20),
                      border:
                          Border.all(color: Color(0xFF1A237E).withOpacity(0.1)),
                    ),
                    child: Column(
                      children: [
                        Text("Indice de détour",
                            style: TextStyle(fontWeight: FontWeight.bold)),
                        SizedBox(height: 10),
                        Text(
                          "+${detour.toStringAsFixed(1)}%",
                          style: TextStyle(
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                              color: Colors.orange[800]),
                        ),
                        Text("de distance supplémentaire par la route",
                            textAlign: TextAlign.center),
                      ],
                    ),
                  ),

                  Spacer(),
                  ElevatedButton.icon(
                    onPressed: () => Navigator.pushNamed(context, '/share',
                        arguments: result),
                    icon: Icon(Icons.send_rounded, color: Colors.white),
                    label: Text("TRANSMETTRE CES DONNÉES",
                        style: TextStyle(
                            color: Colors.white, fontWeight: FontWeight.bold)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Color(0xFF1A237E),
                      minimumSize: Size(double.infinity, 60),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15)),
                    ),
                  ),
                  SizedBox(height: 30),
                ],
              ),
            ),
    );
  }
}
