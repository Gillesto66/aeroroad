import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../widgets/map_widget.dart';
import '../widgets/search_bar_widget.dart';
import '../models/location_point.dart';
import '../models/distance_result.dart';
import '../services/haversine_service.dart';
import '../services/routing_service.dart';
import '../services/geolocation_service.dart';
import '../services/supabase_service.dart';

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

enum SelectionMode { setA, setB }

class _HomeScreenState extends State<HomeScreen> {
  LocationPoint? a;
  LocationPoint? b;
  LocationPoint? userLocation;
  DistanceResult? lastResult;
  final RoutingService _routing = RoutingService();
  final SupabaseService _supabase = SupabaseService();
  final GeolocationService _geo = GeolocationService();
  final GlobalKey _mapKey = GlobalKey();
  SelectionMode _selectionMode = SelectionMode.setA;

  @override
  void initState() {
    super.initState();
    _initLocation();
  }

  void _initLocation() async {
    bool granted = await _geo.requestPermission();
    if (!granted) {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Permission de localisation refusée.')));
      return;
    }
    final pos = await _geo.getCurrentPosition();
    if (pos != null) {
      setState(() {
        userLocation =
            LocationPoint(lat: pos.latitude, lng: pos.longitude, label: 'Vous');
        print(
            'GEO: position utilisateur récupérée: ${pos.latitude}, ${pos.longitude}');
      });
    } else {
      print(
          'GEO: impossible d\'obtenir la position (service désactivé ou permission manquante)');
    }
  }

  void _onCompute() async {
    if (a == null || b == null) {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Veuillez sélectionner deux points.')));
      return;
    }
    print(
        'Calcul: distance orthodromique et routière de ${a!.label} vers ${b!.label}');
    double linear = HaversineService.distanceKm(a!.lat, a!.lng, b!.lat, b!.lng);
    print('Calcul: distance orthodromique = ${linear.toStringAsFixed(2)} km');
    double? road = await _routing.getRouteDistanceKm(a!.lat, a!.lng, b!.lat,
      b!.lng, context: context);
    if (road != null) {
      print('Calcul: distance routière = ${road.toStringAsFixed(2)} km');
    } else {
      print(
          'Calcul: distance routière non disponible (vérifier la clé API ou CORS pour le web)');
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(kIsWeb
              ? 'Distance routière indisponible sur web (CORS). Utilisez l\'app mobile ou configurez un proxy.'
              : 'Distance routière indisponible. Vérifiez la clé API et la connexion.')));
    }
    setState(() {
      lastResult = DistanceResult(distLinearKm: linear, distRoadKm: road ?? 0);
    });
    Navigator.pushNamed(context, '/compare', arguments: lastResult);
  }

  void _onLogout() async {
    print('Auth: déconnexion de l\'utilisateur');
    await _supabase.signOut();
    Navigator.pushReplacementNamed(context, '/auth');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true, // Pour que la carte passe sous l'AppBar
      appBar: AppBar(
        backgroundColor: Colors.white.withOpacity(0.9),
        elevation: 0,
        title: Text('AeroRoad',
            style: TextStyle(
                color: Color(0xFF1A237E), fontWeight: FontWeight.bold)),
        iconTheme: IconThemeData(color: Color(0xFF1A237E)),
        actions: [
          PopupMenuButton(
            onSelected: (value) {
              if (value == 'history') {
                Navigator.pushNamed(context, '/history');
              } else if (value == 'received-shares') {
                Navigator.pushNamed(context, '/received-shares');
              } else if (value == 'logout') {
                _onLogout();
              }
            },
            itemBuilder: (BuildContext context) => [
              PopupMenuItem(value: 'history', child: Text('Historique')),
              PopupMenuItem(
                  value: 'received-shares', child: Text('Mes partages')),
              PopupMenuItem(value: 'logout', child: Text('Déconnexion')),
            ],
          )
        ],
      ),
      body: Stack(
        children: [
          // 1. LA CARTE (Fond de plan)
          MapWidget(
            key: _mapKey,
            pointA: a,
            pointB: b,
            userLocation: userLocation,
            onTap: (lp) => setState(() {
              if (_selectionMode == SelectionMode.setA) {
                a = lp;
                print('Sélection: Point A épinglé sur la carte');
              } else {
                b = lp;
                print('Sélection: Point B épinglé sur la carte');
              }
            }),
          ),

          // 2. INTERFACE DE COMMANDE (Overlays)
          SafeArea(
            child: Column(
              children: [
                // Barre de recherche "Flottante"
                Container(
                  margin: EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(15),
                    boxShadow: [
                      BoxShadow(color: Colors.black12, blurRadius: 10)
                    ],
                  ),
                  child: SearchBarWidget(onSelected: (lp) {
                    setState(() {
                      if (_selectionMode == SelectionMode.setA) {
                        a = lp;
                        print('Sélection: Point A = ${a!.label}');
                      } else {
                        b = lp;
                        print('Sélection: Point B = ${b!.label}');
                      }
                    });
                  }),
                ),

                // Sélecteurs de points A/B (Style Pill/Chip)
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      _buildSelectionChip(
                        label: a?.label ?? "Point A",
                        isSelected: _selectionMode == SelectionMode.setA,
                        onTap: () =>
                            setState(() => _selectionMode = SelectionMode.setA),
                        color: Colors.blue,
                      ),
                      SizedBox(width: 8),
                      _buildSelectionChip(
                        label: b?.label ?? "Point B",
                        isSelected: _selectionMode == SelectionMode.setB,
                        onTap: () =>
                            setState(() => _selectionMode = SelectionMode.setB),
                        color: Colors.red,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // 3. BOUTON DE RECENTRAGE
          Positioned(
            right: 16,
            bottom: 100,
            child: FloatingActionButton.small(
              // assign a unique heroTag to avoid duplicate Hero tags
              heroTag: 'recenter_fab',
              backgroundColor: Colors.white,
              onPressed: () {/* Ta logique de recentrage */},
              child: Icon(Icons.my_location, color: Colors.teal),
            ),
          ),
        ],
      ),

      // 4. BOUTON D'ACTION PRINCIPAL
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: (a != null && b != null)
          ? FloatingActionButton.extended(
            // assign a unique heroTag to avoid duplicate Hero tags
            heroTag: 'compare_fab',
              backgroundColor: Color(0xFF1A237E),
              onPressed: _onCompute,
              label: Text("COMPARER LES DISTANCES",
                  style: TextStyle(
                      color: Colors.white, fontWeight: FontWeight.bold)),
              icon: Icon(Icons.analytics, color: Colors.white),
            )
          : null,
    );
  }

  Widget _buildSelectionChip(
      {required String label,
      required bool isSelected,
      required VoidCallback onTap,
      required Color color}) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: Duration(milliseconds: 200),
          padding: EdgeInsets.symmetric(vertical: 12, horizontal: 8),
          decoration: BoxDecoration(
            color: isSelected ? color : Colors.white.withOpacity(0.9),
            borderRadius: BorderRadius.circular(12),
            border:
                Border.all(color: isSelected ? color : Colors.grey.shade300),
            boxShadow: isSelected
                ? [BoxShadow(color: color.withOpacity(0.3), blurRadius: 8)]
                : [],
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: isSelected ? Colors.white : Colors.black87,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ),
      ),
    );
  }
}
