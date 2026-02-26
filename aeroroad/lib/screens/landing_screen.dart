import 'package:flutter/material.dart';

class LandingScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        // Dégradé pour donner de la profondeur
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF1A237E), Color(0xFF000000)],
          ),
        ),
        child: Stack(
          children: [
            Center(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 30),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // LOGO - Animation de flottement suggérée en CSS/Flutter plus tard
                    Image.asset(
                      'assets/images/logo.png',
                      height: 120,
                    ),
                    SizedBox(height: 24),
                    Text(
                      'AeroRoad',
                      style: TextStyle(
                        fontSize: 42,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        letterSpacing: 1.2,
                      ),
                    ),
                    SizedBox(height: 10),
                    // Copywriting percutant
                    Text(
                      'Le chemin le plus court n\'est pas toujours celui que vous croyez.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.white70,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                    SizedBox(height: 30),
                    // Argumentaire flash
                    _buildFeatureRow(Icons.straighten, "Vol d'oiseau vs Route"),
                    SizedBox(height: 40),

                    // Bouton Principal (Connecter)
                    ElevatedButton(
                      onPressed: () => Navigator.pushNamed(context, '/auth'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blueAccent,
                        foregroundColor: Colors.white,
                        minimumSize: Size(double.infinity, 55),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15)),
                        elevation: 5,
                      ),
                      child: Text('DÉMARRER L\'ANALYSE',
                          style: TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 16)),
                    ),
                    SizedBox(height: 15),

                    // Bouton Secondaire (S'inscrire)
                    TextButton(
                      onPressed: () => Navigator.pushNamed(context, '/auth',
                          arguments: {'mode': 'signup'}),
                      child: Text('Pas encore de compte ? S\'inscrire',
                          style:
                              TextStyle(color: Colors.white54, fontSize: 14)),
                    ),
                  ],
                ),
              ),
            ),
            // Support Link redesigné en "Badge"
            SafeArea(
              child: Align(
                alignment: Alignment.topRight,
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: TextButton.icon(
                    onPressed: () {},
                    icon:
                        Icon(Icons.favorite, color: Colors.redAccent, size: 18),
                    label:
                        Text('Soutenir', style: TextStyle(color: Colors.white)),
                    style: TextButton.styleFrom(
                      backgroundColor: Colors.white.withOpacity(0.1),
                      shape: StadiumBorder(),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFeatureRow(IconData icon, String text) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icon, color: Colors.blueAccent, size: 20),
        SizedBox(width: 10),
        Text(text,
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w500)),
      ],
    );
  }
}
